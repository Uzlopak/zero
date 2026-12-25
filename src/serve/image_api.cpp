#include "serve/image_api.hpp"
#include "qwen-image/pipeline.hpp"
#include "serve/json.hpp"
#include "serve/request.hpp"
#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
std::string base64(std::span<const uint8_t> bytes) {
  constexpr std::string_view digits="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  std::string out;
  out.reserve((bytes.size()+2)/3*4);
  for (size_t i=0;i<bytes.size();i+=3) {
    const size_t left=bytes.size()-i;
    const uint32_t group=uint32_t(bytes[i])<<16|(left>1?uint32_t(bytes[i+1])<<8:0)|(left>2?bytes[i+2]:0);
    out+=digits[group>>18];
    out+=digits[group>>12&63];
    out+=left>1?digits[group>>6&63]:'=';
    out+=left>2?digits[group&63]:'=';
  }
  return out;
}

std::string error_body(std::string_view message) { return R"({"error":{"message":)"+json_quote(message)+"}}"; }

struct Parsed { ImageRequest request; bool stream=false; };

[[nodiscard]] Result<Parsed> parse(std::string_view body, std::span<const ImageModel> models, bool edits, bool need_picture) {
  simdjson::dom::parser parser;
  simdjson::dom::object object;
  if (parser.parse(body.data(),body.size()).get_object().get(object)) return failure("the body is not a JSON object");
  Parsed parsed;
  std::string_view text;
  if (object["prompt"].get_string().get(text) || text.empty()) return failure("prompt is required");
  parsed.request.prompt=text;
  if (auto field=object["model"];!field.error()) {
    if (field.get_string().get(text)) return failure("model is a string");
    const auto found=std::ranges::find(models,text,&ImageModel::name);
    if (found==models.end()) return failure("unknown model '"+std::string(text)+"'; GET /v1/models lists them");
    parsed.request.model=static_cast<size_t>(found-models.begin());
  }
  const ImageModel& model=models[parsed.request.model];
  parsed.request.steps=model.steps;
  uint64_t n=0;
  if (auto field=object["steps"];!field.error()) {
    if (field.get_uint64().get(n) || !n || n>100) return failure("steps are 1 to 100");
    if (model.fixed_steps && n!=model.steps) return failure(model.name+" always takes "+std::to_string(model.steps)+" steps");
    parsed.request.steps=static_cast<uint32_t>(n);
  }
  if (auto field=object["cfg_scale"];!field.error()) {
    double scale=0;
    if (field.get_double().get(scale) || !(scale>=1.0 && scale<=100.0)) return failure("cfg_scale is a number from 1 (off) to 100");
    parsed.request.cfg_scale=static_cast<float>(scale);
  }
  if (auto field=object["negative_prompt"];!field.error()) {
    if (field.get_string().get(text)) return failure("negative_prompt is a string");
    if (parsed.request.cfg_scale==1.0f && !text.empty()) return failure("negative_prompt needs a cfg_scale above 1");
    parsed.request.negative_prompt=text;
  }
  if (auto field=object["image"];!field.error()) {
    constexpr std::string_view shape="image is a data URL such as data:image/png;base64,..., or a list of them";
    std::vector<std::string_view> urls;
    simdjson::dom::array list;
    if (!field.get_string().get(text)) urls.push_back(text);
    else if (field.get_array().get(list)) return failure(std::string(shape));
    else for (const auto item:list) {
      if (item.get_string().get(text)) return failure(std::string(shape));
      urls.push_back(text);
    }
    if (urls.empty()) return failure(std::string(shape));
    if (urls.size()>qwen_image::max_pictures) return failure("at most 3 pictures can be edited at once");
    if (!edits) return failure("this server was started without --mmproj, so it cannot change pictures");
    for (const auto url:urls) {
      ZERO_ASSIGN(picture,image_data_url(url));
      parsed.request.pictures.push_back(std::move(picture));
    }
  } else if (need_picture) return failure("image is required");
  if (auto field=object["n"];!field.error() && (field.get_uint64().get(n) || n!=1)) return failure("only n=1 is supported");
  if (auto field=object["seed"];!field.error() && field.get_uint64().get(parsed.request.seed))
    return failure("seed is a non-negative integer");
  if (auto field=object["stream"];!field.error() && field.get_bool().get(parsed.stream)) return failure("stream is a boolean");
  if (auto field=object["size"];!field.error()) {
    if (field.get_string().get(text)) return failure("size is a string such as 1024x1024");
    const size_t x=text.find('x');
    if (x==text.npos) return failure("size is WIDTHxHEIGHT");
    ZERO_ASSIGN(width,parse_number<uint32_t>(text.substr(0,x),"width"));
    ZERO_ASSIGN(height,parse_number<uint32_t>(text.substr(x+1),"height"));
    parsed.request.width=width;
    parsed.request.height=height;
  }
  for (const uint32_t side:{parsed.request.width,parsed.request.height})
    if (!side || side%32 || side>2048) return failure("width and height are multiples of 32 up to 2048");
  return parsed;
}

// The server listens on the loopback only; another name in Host means a page reached it through DNS.
bool local_host(std::string_view host) {
  const size_t port=host.starts_with('[')?host.find(']')+1:host.find(':');
  const auto name=host.substr(0,port);
  return name=="127.0.0.1" || name=="localhost" || name=="[::1]";
}
}

void ImageApi::handle(const HttpCall& call, Responder& out) {
  constexpr std::string_view json="application/json";
  if (local_only_ && !local_host(call.host)) { out.send(403,json,error_body("only local requests are served")); return; }
  if (call.method=="GET" && (call.path=="/image" || (!beside_chat_ && (call.path=="/" || call.path=="/index.html"))))
    out.send(200,"text/html; charset=utf-8",page_);
  else if (call.method=="GET" && call.path=="/health") out.send(200,json,R"({"status":"ok"})");
  else if (call.method=="GET" && (call.path=="/v1/images/models" || call.path=="/v1/models")) {
    std::string list=R"({"object":"list","data":[)";
    for (const auto& model:models_)
      list+=std::string(&model==&models_.front()?"":",")+R"({"id":)"+json_quote(model.name)+R"(,"object":"model","steps":)"+
            std::to_string(model.steps)+",\"fixed_steps\":"+(model.fixed_steps?"true":"false")+"}";
    out.send(200,json,list+"],\"edits\":"+(edits_?"true":"false")+",\"chat\":"+(beside_chat_?"true":"false")+"}");
  }
  else if (call.method=="POST" && (call.path=="/v1/images/generations" || call.path=="/v1/images/edits")) generations(call,out);
  else out.send(404,json,error_body("not found"));
}

void ImageApi::generations(const HttpCall& call, Responder& out) {
  constexpr std::string_view json="application/json";
  const auto parsed=parse(call.body,models_,edits_,call.path=="/v1/images/edits");
  if (!parsed) { out.send(400,json,error_body(parsed.error().message)); return; }
  const bool stream=parsed->stream;
  if (stream && !out.begin_stream()) return;
  const std::lock_guard lock(gpu_);
  if (!out.alive()) return;  // left while waiting its turn
  const auto png=generate_(parsed->request,[&](std::string_view stage,uint32_t step,uint32_t steps) {
    if (!stream) return out.alive();
    return out.event(R"({"type":"progress","stage":)"+json_quote(stage)+",\"step\":"+std::to_string(step)+
                     ",\"steps\":"+std::to_string(steps)+"}");
  });
  if (!stream) {
    if (png) out.send(200,json,R"({"created":0,"data":[{"b64_json":")"+base64(*png)+"\"}]}");
    else out.send(500,json,error_body(png.error().message));
    return;
  }
  if (png) out.event(R"({"type":"image","b64_json":")"+base64(*png)+"\"}");
  else out.event(R"({"type":"error","message":)"+json_quote(png.error().message)+"}");
  out.end_stream();
}
}

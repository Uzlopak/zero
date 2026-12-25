#include "serve/image_api.hpp"
#include "core/test_support.hpp"

using namespace zero;
using namespace zero::serve;

namespace {
struct Reply : Responder {
  int status=0;
  std::string type, body;
  std::vector<std::string> events;
  bool ended=false, here=true;
  bool send(int code,std::string_view content,std::string_view text) override { status=code; type=content; body=text; return true; }
  bool begin_stream() override { status=200; return true; }
  bool event(std::string_view data) override { events.emplace_back(data); return here; }
  void end_stream() override { ended=true; }
  bool alive() override { return here; }
};
HttpCall post(std::string body,std::string host="127.0.0.1:8080") {
  return {"POST","/v1/images/generations","","application/json",std::move(host),std::move(body)};
}
}

int main() {
  ImageRequest seen;
  bool refuse=false;
  const std::vector<ImageModel> models{{"Turbo-Q4_K",8,true},{"qwen-image-2.1-Q8_0",40,false}};
  ImageApi api("<html>page</html>",models,[&](const ImageRequest& r,const ImageApi::Progress& progress)->Result<std::vector<uint8_t>> {
    seen=r;
    if (refuse) return failure("no \"memory\"");
    if (!progress("denoising",1,8)) return failure("cancelled");
    return std::vector<uint8_t>{'M','a','n','M'};
  },true);
  const auto call=[&](HttpCall request) { Reply reply; api.handle(request,reply); return reply; };

  const auto page=call({"GET","/","","","localhost:8080",""});
  test_require(page.status==200 && page.type.starts_with("text/html") && page.body=="<html>page</html>","the page");
  test_require(call({"GET","/nothing","","","localhost",""}).status==404,"unknown path");
  test_require(call({"GET","/health","","","localhost",""}).status==200,"health");
  test_require(call(post(R"({"prompt":"x"})","evil.example")).status==403,"a foreign host name");

  const auto image=call(post(R"({"prompt":"a cat","size":"512x768","seed":7})"));
  test_require(image.status==200 && image.body.find("\"b64_json\":\"TWFuTQ==\"")!=std::string::npos,"base64 image");
  test_require(seen.prompt=="a cat" && seen.width==512 && seen.height==768 && seen.seed==7,"request fields");
  test_require(call(post(R"({"prompt":"a cat"})")).status==200 && seen.width==1024 && seen.height==1024,"default size");

  for (const auto* bad:{"nonsense",R"({})",R"({"prompt":""})",R"({"prompt":"x","size":"500x500"})",
                        R"({"prompt":"x","size":"512"})",R"({"prompt":"x","seed":-1})",R"({"prompt":"x","n":2})"})
    test_require(call(post(bad)).status==400,bad);

  test_require(call(post(R"({"prompt":"x"})")).status==200 && seen.model==0 && seen.steps==8,"the first model is the default");
  test_require(call(post(R"({"prompt":"x","model":"qwen-image-2.1-Q8_0"})")).status==200 && seen.model==1 && seen.steps==40,
               "a model by name, with its steps");
  test_require(call(post(R"({"prompt":"x","model":"qwen-image-2.1-Q8_0","steps":20})")).status==200 && seen.steps==20,"steps");
  test_require(call(post(R"({"prompt":"x","steps":8})")).status==200,"Turbo's own steps");
  for (const auto* bad:{R"({"prompt":"x","model":"other"})",R"({"prompt":"x","steps":20})",
                        R"({"prompt":"x","model":"qwen-image-2.1-Q8_0","steps":0})",R"({"prompt":"x","model":"qwen-image-2.1-Q8_0","steps":101})"})
    test_require(call(post(bad)).status==400,bad);
  test_require(call(post(R"({"prompt":"a cat"})")).status==200 && seen.cfg_scale==1.0f && seen.negative_prompt.empty(),"no guidance");
  test_require(call(post(R"({"prompt":"a cat","cfg_scale":2.5,"negative_prompt":"blurry"})")).status==200 &&
               seen.cfg_scale==2.5f && seen.negative_prompt=="blurry","guidance");
  test_require(call(post(R"({"prompt":"a cat","cfg_scale":3})")).status==200 && seen.cfg_scale==3.0f,"a whole number as the scale");
  for (const auto* bad:{R"({"prompt":"x","cfg_scale":0.5})",R"({"prompt":"x","cfg_scale":"3"})",R"({"prompt":"x","cfg_scale":101})",
                        R"({"prompt":"x","negative_prompt":"blurry"})",R"({"prompt":"x","cfg_scale":3,"negative_prompt":7})"})
    test_require(call(post(bad)).status==400,bad);
  test_require(call(post(R"({"prompt":"x","size":"2752x1536"})")).status==200 && seen.width==2752 && seen.height==1536,
               "a native size of the model");
  for (const auto* bad:{R"({"prompt":"x","size":"2784x512"})",R"({"prompt":"x","size":"2752x1600"})"})
    test_require(call(post(bad)).status==400,bad);
  const auto listed=call({"GET","/v1/models","","","localhost",""});
  test_require(listed.status==200 && listed.body==R"({"object":"list","data":[{"id":"Turbo-Q4_K","object":"model","steps":8,"fixed_steps":true},)"
      R"({"id":"qwen-image-2.1-Q8_0","object":"model","steps":40,"fixed_steps":false}],"edits":true,"chat":false})","the models");

  const std::string picture=R"({"prompt":"make it red","image":"data:image/png;base64,iVBORw0KGgo="})";
  const std::vector<uint8_t> png{0x89,'P','N','G','\r','\n',0x1a,'\n'};
  test_require(call(post(picture)).status==200 && seen.pictures.size()==1 && seen.pictures[0]==png,"a picture to edit");
  test_require(call(post(R"({"prompt":"a cat"})")).status==200 && seen.pictures.empty(),"and none without it");
  const std::string first=R"("data:image/png;base64,iVBORw0KGgo=")", second=R"("data:image/png;base64,iVBORw0KGgoAAAA=")";
  const auto several=[](const std::string& list) { return R"({"prompt":"x","image":[)"+list+"]}"; };
  test_require(call(post(several(first+","+second))).status==200 && seen.pictures.size()==2 && seen.pictures[0]==png &&
               seen.pictures[1].size()==11,"several pictures, in order");
  test_require(call(post(several(first+","+first+","+first))).status==200 && seen.pictures.size()==3,"up to three");
  for (const auto& list:{std::string(),std::string("7"),first+R"(,"")",first+","+first+","+first+","+first})
    test_require(call(post(several(list))).status==400,"refused pictures: "+list.substr(0,8));
  const auto edit=[&](std::string body) { auto request=post(std::move(body)); request.path="/v1/images/edits"; return call(request).status; };
  test_require(edit(picture)==200 && edit(R"({"prompt":"x"})")==400,"edits need a picture");
  for (const auto* bad:{R"({"prompt":"x","image":7})",R"({"prompt":"x","image":""})",R"({"prompt":"x","image":"http://example.org/a.png"})"})
    test_require(call(post(bad)).status==400,bad);
  ImageApi blind("",models,[](const ImageRequest&,const ImageApi::Progress&)->Result<std::vector<uint8_t>> { return failure("unused"); });
  Reply refused;
  blind.handle(post(picture),refused);
  test_require(refused.status==400 && refused.body.find("--mmproj")!=std::string::npos,"without a projector");

  test_require(call({"GET","/v1/images/models","","","localhost",""}).body==listed.body && call({"GET","/image","","","localhost",""}).status==200,
               "the names used beside a chat server");
  ImageApi beside("page",models,[](const ImageRequest&,const ImageApi::Progress&)->Result<std::vector<uint8_t>> { return failure("unused"); });
  beside.beside_chat(false);
  Reply other;
  beside.handle({"GET","/v1/images/models","","","my-computer",""},other);
  test_require(other.status==200 && other.body.contains("\"chat\":true"),"the chat server decides who may call");
  for (const auto* path:{"/image","/v1/images/models","/v1/images/edits"}) test_require(beside.takes(path),path);
  for (const auto* path:{"/","/v1/models","/images","/v1/chat/completions"}) test_require(!beside.takes(path),path);

  const auto stream=call(post(R"({"prompt":"a cat","stream":true})"));
  test_require(stream.ended && stream.events.size()==2 &&
      stream.events[0].find("\"stage\":\"denoising\",\"step\":1,\"steps\":8")!=std::string::npos &&
      stream.events[1].find("\"b64_json\":\"TWFuTQ==\"")!=std::string::npos,"progress, then the image");

  refuse=true;
  const auto failed=call(post(R"({"prompt":"a cat"})"));
  test_require(failed.status==500 && failed.body.find(R"(no \"memory\")")!=std::string::npos,"a failure is reported");
  const auto failed_stream=call(post(R"({"prompt":"a cat","stream":true})"));
  test_require(failed_stream.ended && failed_stream.events.back().find("\"type\":\"error\"")!=std::string::npos,"in a stream");
}

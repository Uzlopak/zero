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
  ImageApi api("<html>page</html>",[&](const ImageRequest& r,const ImageApi::Progress& progress)->Result<std::vector<uint8_t>> {
    seen=r;
    if (refuse) return failure("no \"memory\"");
    if (!progress("denoising",1,8)) return failure("cancelled");
    return std::vector<uint8_t>{'M','a','n','M'};
  });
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

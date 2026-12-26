#include "serve/slot_control.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "model/state_file.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>
#include <semaphore>
#include <sys/stat.h>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;
namespace fs=std::filesystem;
struct Scratch {
  std::string path;
  Scratch() {
    char folder[]="/tmp/zero-slot-XXXXXX";
    test_require(mkdtemp(folder)!=nullptr,"temporary slot directory");
    path=folder;
  }
  ~Scratch() { std::error_code ec;fs::remove_all(path,ec); }
};

struct MemoryModel final : ServeModel {
  std::vector<uint32_t> state;
  uint32_t loads=0, automatic=0;
  bool block=false;
  std::binary_semaphore entered{0},resume{0};
  Status configure(const SamplingParams&) override { return {}; }
  Status feed(std::span<const uint32_t> input,size_t) override {
    state.insert(state.end(),input.begin(),input.end());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> input) override {
    if (block) { entered.release();resume.acquire(); }
    ZERO_CHECK(feed(input,0));
    return 256;
  }
  Status rewind(uint32_t n) override {
    if (n>state.size()) return failure("bad rewind");
    state.resize(n);
    return {};
  }
  std::optional<size_t> local_checkpoint(std::span<const uint32_t>) const override { return 0; }
  Result<size_t> restore_checkpoint(std::span<const uint32_t>,size_t) override { ++automatic;return 0; }
  Status save_state(const std::string& path) override {
    ZERO_ASSIGN(writer,Qwen4StateWriter::create(path,123,state,2));
    std::vector<uint32_t> fields{0,1,uint32_t(state.size())};
    fields.insert(fields.end(),state.begin(),state.end());
    ZERO_CHECK(writer.begin("c0",fields.size()*4));
    ZERO_CHECK(writer.append({reinterpret_cast<const uint8_t*>(fields.data()),fields.size()*4}));
    ZERO_CHECK(writer.begin("checksum",8));
    ZERO_CHECK(writer.append({reinterpret_cast<const uint8_t*>(fields.data()),8}));
    return writer.finish();
  }
  Result<size_t> load_state(const std::string& path,std::span<const uint32_t> prompt) override {
    ++loads;
    ZERO_ASSIGN(file,Qwen4StateReader::open(path,123));
    if (!file || file->tokens().size()>=prompt.size() || !std::ranges::equal(file->tokens(),prompt.first(file->tokens().size())))
      return 0;
    state=file->tokens();
    return state.size();
  }
};

ApiTestResponse post(ServeApi& api,std::string path,std::string body="{}",std::string key="Bearer key") {
  ApiTestResponse response;
  api.handle({"POST",std::move(path),std::move(key),"application/json","localhost",std::move(body)},response);
  return response;
}
constexpr auto save="/slots/0?action=save",restore="/slots/0?action=restore",erase="/slots/0?action=erase";
constexpr auto filename=R"({"filename":"first.bin"})";
ApiTestResponse prompt(ServeApi& api,const std::string& text) {
  return post(api,"/v1/completions",R"({"prompt":")"+text+R"(","max_tokens":1})");
}

// A killed server leaves its staging files, with saved prompts in them; the next one removes them.
void staging_leftovers() {
  Scratch root;
  const auto dir=root.path+"/private";
  test_require(!mkdir(dir.c_str(),0700),"private slot directory");
  const std::array left{".slot-Ab12Cd",".slot-Ab12Cd.tmp.Ef34Gh"};
  const std::array kept{"saved.bin",".slot-notours",".slot-Ab12Cd.other"};
  for (const auto* name:left) std::ofstream(dir+"/"+name)<<"a private prompt";
  for (const auto* name:kept) std::ofstream(dir+"/"+name)<<"keep";
  const auto directory=test_value(SlotDirectory::create(dir));
  for (const auto* name:left) test_require(!fs::exists(dir+"/"+name),"a leftover staging file was kept");
  for (const auto* name:kept) test_require(fs::exists(dir+"/"+name),"another file was removed");
}
void controls() {
  Scratch root;
  const auto dir=root.path+"/private";
  auto engine=fake_engine(512);
  auto model=std::make_unique<MemoryModel>();
  auto& memory=*model;
  engine.model=std::move(model);
  engine.encode_text=engine.tokenize;
  ApiOptions options;
  options.api_key="key";
  options.slot_directory=test_value(SlotDirectory::create(dir));
  ServeApi api(std::move(engine),options);
  test_require(post(api,save,filename,"").status==401 && post(api,erase,"{}","Bearer wrong").status==401,"authenticated");
  test_require(post(api,"/slots/99?action=erase").status==404,"unknown slot");
  test_require(post(api,save,filename).status==409,"empty slot");
  for (auto path:{"/slots/-1?action=erase","/slots/0?action=erase&action=save","/slots/0","/slots/0?action=zz"})
    test_require(post(api,path).status==400,"invalid slot query");
  for (auto body:{"{}","[]","{",R"({"filename":5})",R"({"filename":"x","filename":"x"})",
                 R"({"filename":"a","other":1})",R"({"filename":"../outside"})",R"({"filename":"a/b"})",
                 R"({"filename":"..\u002fother"})",R"({"filename":"a\u0000b"})",R"({"filename":"/tmp/abs"})"})
    test_require(post(api,save,body).status==400,"unsafe filename or malformed body");
  test_require(post(api,erase,filename).status==400,"erase cannot delete files");
  test_require(post(api,restore,filename).status==404,"missing state");
  test_require(prompt(api,"abc").status==200,"nonempty slot");
  const auto saved=post(api,save,filename);
  test_require(saved.status==200 && saved.body.contains(R"("n_saved":3)") && fs::is_regular_file(dir+"/first.bin"),
               "saved state and token count");
  test_require(post(api,save,filename).status==409,"never overwrite");
  fs::create_symlink("first.bin",dir+"/link");
  for (auto route:{save,restore}) test_require(post(api,route,R"({"filename":"link"})").status>=400,"symlink refused");
  const auto erased=post(api,erase);
  test_require(erased.status==200 && erased.body.contains(R"("n_erased":3)") && memory.state.empty(),"active state erased");
  const auto armed=post(api,restore,filename);
  test_require(armed.status==200 && armed.body.contains(R"("pending":true)") && !memory.loads,"restore deferred");
  fs::rename(dir+"/first.bin",dir+"/moved.bin");
  std::ofstream(dir+"/first.bin")<<"corrupt replacement";
  const auto calls=memory.automatic;
  test_require(prompt(api,"other").status==200 && !memory.loads && memory.automatic==calls,"unrelated prompt starts cold");
  const auto hit=prompt(api,"abc-more");
  test_require(hit.status==200 && memory.loads==1 && hit.body.contains(R"("cached_tokens":3)"),"matching prompt restores pinned file");
  test_require(post(api,restore,filename).status>=400,"invalid state rejected");
  test_require(post(api,restore,R"({"filename":"moved.bin"})").status==200 && post(api,erase).status==200 &&
               prompt(api,"abc-more").status==200 && memory.loads==1,"erase disarms pending restore");
  memory.block=true;
  std::thread request([&] { test_require(prompt(api,"occupied").status==200,"active generation"); });
  memory.entered.acquire();
  test_require(post(api,save,filename).status==409 && post(api,erase).status==409 &&
               post(api,restore,filename).status==409,"busy slot rejected immediately");
  memory.resume.release();
  request.join();
  auto parallel=fake_engine(512,2);
  parallel.encode_text=parallel.tokenize;
  parallel.model=std::make_unique<MemoryModel>();
  auto other=std::make_unique<MemoryModel>();
  auto& second=*other;
  parallel.sequences[0]=std::move(other);
  options.routing=ResumePolicy::longest_usable;
  ServeApi siblings(std::move(parallel),options);
  test_require(prompt(siblings,"abc-more").status==200 &&
               post(siblings,"/slots/1?action=restore",R"({"filename":"moved.bin"})").status==200 &&
               prompt(siblings,"abc-more-more").status==200 && second.loads==1,"explicit restore wins over a longer idle live prefix");
  options.slot_directory.reset();
  ServeApi disabled(fake_engine(512),options);
  test_require(post(disabled,erase).status==404,"controls require opt-in");
}
}

int main() {
  Scratch root;
  fs::create_directory(root.path+"/public");
  chmod((root.path+"/public").c_str(),0755);
  fs::create_directory_symlink(root.path,root.path+"/redirect");
  test_require(!SlotDirectory::create(root.path+"/public") && !SlotDirectory::create(root.path+"/redirect"),"private root");
  controls();
  staging_leftovers();
}

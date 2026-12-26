// Runs the probe kernels and prints which instruction forms the GPU computes as expected.
// usage: ze_opcodes [--kernels DIR] [--show] [FAMILY...]    (DIR: build/studio/_opcodes, filled by scripts/studio_build.sh)
#include "image.hpp"
#include "probe.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <filesystem>
#include <iostream>
#include <map>

namespace zero::opcodes {
namespace {
namespace fs=std::filesystem;

void dump(const char* what, uint32_t thread, const std::vector<uint32_t>& words) {
  std::printf("    t%u %s",thread,what);
  for (size_t i=0;i<words.size();++i) std::printf("%s%08x",i && i%8==0?"\n           ":" ",words[i]);
  std::printf("\n");
}

// One encoding's verdict per probe: "ok", or the first dword that differs. `show` prints every dword of those.
Result<std::vector<std::string>> run(ZeContext& ze, const Family& family, const std::string& directory, bool show) {
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(ze,directory,("opcodes_"+family.name).c_str()));
  const size_t output=size_t(family.thread_bytes)*family.threads;
  // Device buffers, filled and read back by copies, as the studio does: the copy sees what the kernel stored.
  ZERO_ASSIGN(a,ZeBuffer::create(ze,family.inputs.a.size()*4,ZeMemory::device));
  ZERO_ASSIGN(b,ZeBuffer::create(ze,family.inputs.b.size()*4,ZeMemory::device));
  ZERO_ASSIGN(c,ZeBuffer::create(ze,output,ZeMemory::device));
  ZERO_ASSIGN(back,ZeBuffer::create(ze,output));
  const std::vector<uint8_t> unwritten(output,0xcd);
  ZERO_CHECK(ze.copy(a.mapped(),family.inputs.a.data(),a.size()));
  ZERO_CHECK(ze.copy(b.mapped(),family.inputs.b.data(),b.size()));
  ZERO_CHECK(ze.copy(c.mapped(),unwritten.data(),output));
  if (family.image) {
    ZERO_CHECK(run_with_image(ze,kernel.kernel,family.threads*8,a,b,c,family.image,family.inputs.a.data()));
  } else {
    ZERO_ASSIGN(batch,ZeBatch::create(ze,1));
    ZERO_CHECK(batch.add(family.name,kernel.kernel,{1,1,1},{family.threads*8,1,1},{a,b,c}));
    ZERO_CHECK(batch.prepare());
    ZERO_CHECK(batch.run());
  }
  ZERO_CHECK(ze.copy(back.mapped(),c.mapped(),output));
  std::vector<std::string> verdicts;
  for (const auto& probe:family.probes) {
    std::string verdict="ok";
    for (uint32_t thread=0;thread<family.threads && (verdict=="ok" || show);++thread) {
      std::vector<uint32_t> want(probe.words), got(probe.words);
      probe.expect(family.inputs,thread,want.data());
      std::memcpy(got.data(),back.data<char>()+size_t(thread)*family.thread_bytes+size_t(probe.slot)*32,size_t(probe.words)*4);
      if (matches(probe,got,want)) continue;
      const auto at=size_t(std::mismatch(got.begin(),got.end(),want.begin()).first-got.begin());
      char text[64];
      std::snprintf(text,sizeof text,"WRONG t%u [%zu] %08x, not %08x",thread,at,got[at],want[at]);
      if (verdict=="ok") verdict=text;
      if (show) { std::printf("  %s:\n",probe.name.c_str()); dump("got ",thread,got); dump("want",thread,want); }
    }
    verdicts.push_back(std::move(verdict));
  }
  return verdicts;
}

// The base encoding first, then the variants by name.
Status report(ZeContext& ze, const Family& family, const fs::path& root, bool show) {
  std::vector<std::string> names;
  std::error_code error;
  for (fs::directory_iterator it(root/family.name,error),end;!error && it!=end;it.increment(error))
    if (it->is_directory(error)) names.push_back(it->path().filename().string());
  if (error || names.empty())
    return failure("nothing built in "+(root/family.name).string()+"; run scripts/studio_build.sh",ErrorCode::io);
  std::sort(names.begin(),names.end(),[](const auto& x, const auto& y) { return (x=="base" && y!="base") || (y!="base" && x<y); });
  for (const auto& name:names) {
    ZERO_ASSIGN(verdicts,run(ze,family,(root/family.name/name).string(),show));
    const auto right=std::count(verdicts.begin(),verdicts.end(),"ok");
    std::cout<<"\n"<<family.name<<'/'<<name<<": "<<right<<" of "<<verdicts.size()<<" as expected\n";
    for (size_t i=0;i<verdicts.size();++i) std::printf("  %-14s %s\n",family.probes[i].name.c_str(),verdicts[i].c_str());
    std::fflush(stdout);
  }
  return {};
}

Status opcodes(int argc, char** argv) {
  fs::path root="build/studio/_opcodes";
  std::vector<std::string_view> wanted;
  bool show=false;
  for (int i=1;i<argc;++i) {
    if (std::string_view(argv[i])=="--show") show=true;
    else if (std::string_view(argv[i])=="--kernels") {
      if (++i==argc) return failure("missing value of --kernels");
      root=argv[i];
    } else wanted.push_back(argv[i]);
  }
  std::vector<Family> families{dpas_family(),dpasw_family(),types_family(),mad_family(),rounding_family(),bits_family(),
                               multiword_family(),math_family(),alu_family(),xe2_divide_family(),forced_dpas_family()};
  for (auto* some:{depth_families,macro_families,cross_families,alu_suspects,int64_families,spliced_families,message_families,flow_families,region_families})
    for (auto& family:some()) families.push_back(std::move(family));
  for (const auto name:wanted)
    if (std::none_of(families.begin(),families.end(),[&](const Family& f) { return f.name==name; }))
      return failure("no family "+std::string(name));
  ZERO_ASSIGN(ze,ZeContext::create());
  // A family that hangs the GPU loses the context: the run stops there, with the families before it printed.
  for (const auto& family:families)
    if (wanted.empty()?!family.on_request:std::find(wanted.begin(),wanted.end(),family.name)!=wanted.end())
      ZERO_CHECK(report(*ze,family,root,show));
  return {};
}
}
}

int main(int argc, char** argv) {
  const auto status=zero::opcodes::opcodes(argc,argv);
  if (status) return 0;
  std::cerr<<"ze_opcodes: "<<status.error().message<<'\n';
  return 1;
}

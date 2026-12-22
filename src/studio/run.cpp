#include "studio/run.hpp"
#include "studio/reference.hpp"
#include "core/file_read.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <random>
#include <set>

namespace zero {
namespace {
using Buffers=std::map<std::string,ZeBuffer>;
constexpr size_t kChunk=size_t(64)<<20;

struct Choice {
  size_t stage=0;
  std::string variant="shipped";
  StudioLaunch launch;
  Qwen4ZeKernel kernel;
  std::optional<StudioCode> code;
};

// No NaN, infinity or denormal inputs: their bits are not defined alike on both sides.
constexpr float kEdges[]={0.f,-0.f,1.f,-1.f,3e38f,-3e38f,1e-20f,16777216.f};
Status fill(ZeContext& ze, const StudioCase& spec, Buffers& buffers) {
  ZERO_ASSIGN(staging,ZeBuffer::create(ze,kChunk));
  std::mt19937 rng(7);
  std::uniform_real_distribution<float> value(-4.f,4.f);
  for (const auto& b:spec.buffers) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(ze,b.bytes,ZeMemory::device));
    if (b.noise)
      for (size_t at=0;at<b.bytes;at+=kChunk) {
        const size_t bytes=std::min(kChunk,b.bytes-at);
        for (size_t i=0;i<bytes/4;++i)
          staging.data<float>()[i]=b.edges && rng()%7==0 ? kEdges[rng()%std::size(kEdges)] : value(rng);
        ZERO_CHECK(ze.copy(buffer.data<char>()+at,staging.mapped(),bytes));
      }
    buffers.emplace(b.name,std::move(buffer));
  }
  return {};
}

Result<ZeArg> argument(const Buffers& buffers, const std::string& text) {
  if (const auto it=buffers.find(text);it!=buffers.end()) return ZeArg(it->second);
  ZERO_ASSIGN(word,parse_number<uint32_t>(text,"argument"));
  return ZeArg::u32(word);
}

// The chain with `choices[i]` as stage i.
Result<ZeBatch> record(ZeContext& ze, const StudioCase& spec, const Buffers& buffers,
                       const std::vector<const Choice*>& choices) {
  ZERO_ASSIGN(batch,ZeBatch::create(ze,uint32_t(spec.stages.size())));
  for (size_t s=0;s<spec.stages.size();++s) {
    const auto& stage=spec.stages[s];
    std::vector<ZeArg> a;
    for (const auto& text:stage.args) { ZERO_ASSIGN(arg,argument(buffers,text)); a.push_back(arg); }
    const Choice& c=*choices[s];
    const auto add=[&](std::initializer_list<ZeArg> list) {
      return batch.add(stage.kernel,c.kernel.kernel,c.launch.grid,c.launch.group,list);
    };
    // ZeBatch takes a braced list, so the argument counts are spelled out.
    if (a.size()==3) ZERO_CHECK(add({a[0],a[1],a[2]}));
    else if (a.size()==4) ZERO_CHECK(add({a[0],a[1],a[2],a[3]}));
    else return failure("studio: "+stage.kernel+" has an unsupported argument count");
  }
  ZERO_CHECK(batch.prepare());
  return batch;
}

// Every written buffer starts at zero, so a kernel that skips work cannot pass on another's output.
Result<std::vector<char>> outputs(ZeContext& ze, const StudioCase& spec, const Buffers& buffers, ZeBatch& batch) {
  for (const auto& b:spec.buffers)
    if (!b.noise) ZERO_CHECK(ze.fill_zero(buffers.at(b.name).mapped(),b.bytes));
  ZERO_CHECK(batch.run());
  ZERO_ASSIGN(staging,ZeBuffer::create(ze,kChunk));
  std::vector<char> out;
  for (const auto& id:spec.outputs) {
    const ZeBuffer& buffer=buffers.at(id);
    for (size_t at=0;at<buffer.size();at+=kChunk) {
      const size_t bytes=std::min(kChunk,buffer.size()-at);
      ZERO_CHECK(ze.copy(staging.mapped(),buffer.data<char>()+at,bytes));
      out.insert(out.end(),staging.data<char>(),staging.data<char>()+bytes);
    }
  }
  return out;
}

Result<std::vector<char>> read_back(ZeContext& ze, const ZeBuffer& buffer) {
  ZERO_ASSIGN(staging,ZeBuffer::create(ze,kChunk));
  std::vector<char> out;
  out.reserve(buffer.size());
  for (size_t at=0;at<buffer.size();at+=kChunk) {
    const size_t bytes=std::min(kChunk,buffer.size()-at);
    ZERO_CHECK(ze.copy(staging.mapped(),buffer.data<char>()+at,bytes));
    out.insert(out.end(),staging.data<char>(),staging.data<char>()+bytes);
  }
  return out;
}

// The .asm the binary was assembled from, where the build leaves it.
Result<std::optional<StudioCode>> count(const std::filesystem::path& path) {
  std::ifstream file(path);
  if (!file) return std::optional<StudioCode>{};
  ZERO_ASSIGN(text,read_text(file,path.string()));
  return std::optional<StudioCode>{count_studio_code(text)};
}

Result<std::vector<Choice>> load(ZeContext& ze, const StudioCase& spec, const StudioOptions& options) {
  namespace fs=std::filesystem;
  std::vector<Choice> choices;
  for (size_t s=0;s<spec.stages.size();++s) {
    const auto& stage=spec.stages[s];
    ZERO_ASSIGN(shipped,Qwen4ZeKernel::load(ze,options.kernels,stage.kernel.c_str()));
    ZERO_ASSIGN(code,count(fs::path(options.kernels)/stage.kernel/(".text."+stage.kernel+".asm")));
    choices.push_back({s,"shipped",stage.launch,std::move(shipped),code});
  }
  for (size_t s=0;s<spec.stages.size();++s) {
    const auto& stage=spec.stages[s];
    const fs::path root=fs::path(options.variants)/stage.kernel;
    std::error_code error;
    std::set<std::string> names;
    for (fs::directory_iterator it(root,error),end;!error && it!=end;it.increment(error))
      if (it->is_directory(error)) names.insert(it->path().filename().string());
    if (error && error!=std::errc::no_such_file_or_directory) return failure("studio: cannot list "+root.string(),ErrorCode::io);
    for (const auto& name:names) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(ze,(root/name).string(),stage.kernel.c_str()));
      const auto other=stage.variants.find(name);
      ZERO_ASSIGN(code,count(root/name/"work"/(".text."+stage.kernel+".asm")));
      choices.push_back({s,name,other==stage.variants.end()?stage.launch:other->second,std::move(kernel),code});
    }
    for (const auto& [name,launch]:stage.variants)
      if (!names.contains(name)) return failure("studio: "+stage.kernel+"/"+name+" is not built; run scripts/studio_build.sh");
  }
  return choices;
}
}

Result<std::vector<StudioResult>> run_studio_case(const StudioCase& spec, const StudioOptions& options) {
  ZERO_ASSIGN(ze,ZeContext::create());
  Buffers buffers;  // destroyed before the context
  ZERO_CHECK(fill(*ze,spec,buffers));
  ZERO_ASSIGN(choices,load(*ze,spec,options));
  std::vector<ZeBatch> batches;
  std::vector<StudioResult> results;
  std::vector<char> expected;
  if (!spec.reference.empty()) {
    StudioBytes inputs;
    for (const auto& b:spec.buffers)
      if (b.noise) { ZERO_ASSIGN(bytes,read_back(*ze,buffers.at(b.name))); inputs.emplace(b.name,std::move(bytes)); }
    ZERO_ASSIGN(want,studio_reference(spec,inputs));
    expected=std::move(want);
  }
  for (size_t i=0;i<choices.size();++i) {
    const Choice& c=choices[i];
    std::vector<const Choice*> chain;
    for (size_t s=0;s<spec.stages.size();++s) chain.push_back(c.variant!="shipped" && c.stage==s?&c:&choices[s]);
    // The shipped stages share one chain: record it once, for the first of them.
    const bool shipped=c.variant=="shipped";
    if (!shipped || i==0) {
      ZERO_ASSIGN(batch,record(*ze,spec,buffers,chain));
      ZERO_ASSIGN(got,outputs(*ze,spec,buffers,batch));
      if (i==0 && spec.reference.empty()) expected=got;
      batches.push_back(std::move(batch));
      results.push_back({spec.stages[c.stage].kernel,c.variant,got==expected,0,0,0,0,{},{},{}});
    } else results.push_back({spec.stages[c.stage].kernel,c.variant,true,0,0,0,0,{},{},{}});
    auto& result=results.back();
    result.code=c.code;
    const auto& info=c.kernel.kernel.info();
    result.registers=info.registers;
    result.spill_bytes=info.spill_bytes;
    result.subgroup=info.subgroup_size;
    const auto& args=spec.stages[c.stage].args;
    for (const auto& id:std::set<std::string>(args.begin(),args.end()))
      if (const auto it=buffers.find(id);it!=buffers.end()) result.bytes+=it->second.size();
  }
  // Variants interleave round by round, and the order rotates, so no variant always follows the same one.
  const size_t stages=spec.stages.size(), count=batches.size();
  constexpr uint32_t kWarmup=3;
  for (uint32_t round=0;options.repeat && round<options.repeat+kWarmup;++round)
    for (size_t k=0;k<count;++k) {
      const size_t b=(k+round)%count;
      ZERO_CHECK(batches[b].run(true));
      if (round<kWarmup) continue;
      ZERO_ASSIGN(times,batches[b].timings());
      ZERO_ASSIGN(counted,batches[b].counters());
      const auto keep=[&](size_t result, size_t stage) {
        results[result].ms.push_back(times.dispatch_ms[stage]);
        if (ze->metrics()) results[result].counters.push_back(counted[stage]);
      };
      if (b==0) for (size_t s=0;s<stages;++s) keep(s,s);
      else keep(stages+b-1,choices[stages+b-1].stage);
    }
  return results;
}
}

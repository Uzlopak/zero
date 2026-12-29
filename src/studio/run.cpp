#include "studio/run.hpp"
#include "studio/fill.hpp"
#include "studio/reference.hpp"
#include "core/file_read.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <algorithm>
#include <chrono>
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
  std::vector<std::string> args;  // a sibling's own, else empty
};

Status fill(ZeContext& ze, const StudioCase& spec, Buffers& buffers) {
  ZERO_ASSIGN(staging,ZeBuffer::create(ze,kChunk));
  std::mt19937 rng(7);
  for (const auto& b:spec.buffers) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(ze,b.bytes,ZeMemory::device));
    if (b.noise)
      for (size_t at=0;at<b.bytes;at+=kChunk) {
        const size_t bytes=std::min(kChunk,b.bytes-at);
        studio_fill(b,staging.data<uint32_t>(),bytes/4,rng,at/4);
        ZERO_CHECK(ze.copy(buffer.data<char>()+at,staging.mapped(),bytes));
      }
    if (!b.words.empty()) ZERO_CHECK(ze.copy(buffer.mapped(),b.words.data(),b.words.size()*4));
    buffers.emplace(b.name,std::move(buffer));
  }
  return {};
}

Result<ZeArg> argument(const Buffers& buffers, const std::string& text) {
  if (const auto it=buffers.find(text);it!=buffers.end()) return ZeArg(it->second);
  if (text.find('.')!=std::string::npos) { ZERO_ASSIGN(value,parse_number<float>(text,"argument")); return ZeArg::f32(value); }
  ZERO_ASSIGN(word,parse_number<uint32_t>(text,"argument"));
  return ZeArg::u32(word);
}

// The chain with `choices[i]` as stage i, `calls` times.
Result<ZeBatch> record(ZeContext& ze, const StudioCase& spec, const Buffers& buffers,
                       const std::vector<const Choice*>& choices, uint32_t calls=1) {
  if (calls>UINT32_MAX/spec.stages.size()) return failure("studio: too many calls for one list");
  ZERO_ASSIGN(batch,ZeBatch::create(ze,uint32_t(spec.stages.size())*calls));
  for (size_t i=0;i<spec.stages.size()*calls;++i) {
    const size_t s=i%spec.stages.size();
    const auto& stage=spec.stages[s];
    std::vector<ZeArg> a;
    const Choice& c=*choices[s];
    for (const auto& text:c.args.empty()?stage.args:c.args) { ZERO_ASSIGN(arg,argument(buffers,text)); a.push_back(arg); }
    const auto add=[&](std::initializer_list<ZeArg> list) {
      return batch.add(stage.kernel,c.kernel.kernel,c.launch.grid,c.launch.group,list);
    };
    // ZeBatch takes a braced list, so the argument counts are spelled out.
#define A(i) a[i]
    switch (a.size()) {
      case 2: ZERO_CHECK(add({A(0),A(1)})); break;
      case 3: ZERO_CHECK(add({A(0),A(1),A(2)})); break;
      case 4: ZERO_CHECK(add({A(0),A(1),A(2),A(3)})); break;
      case 5: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4)})); break;
      case 6: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5)})); break;
      case 7: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6)})); break;
      case 8: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7)})); break;
      case 9: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8)})); break;
      case 10: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9)})); break;
      case 11: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10)})); break;
      case 12: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10),A(11)})); break;
      case 13: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10),A(11),A(12)})); break;
      case 14: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10),A(11),A(12),A(13)})); break;
      case 15: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10),A(11),A(12),A(13),A(14)})); break;
      case 16: ZERO_CHECK(add({A(0),A(1),A(2),A(3),A(4),A(5),A(6),A(7),A(8),A(9),A(10),A(11),A(12),A(13),A(14),A(15)})); break;
      default: return failure("studio: "+stage.kernel+" has an unsupported argument count");
    }
#undef A
  }
  ZERO_CHECK(batch.prepare());
  return batch;
}

// Puts back the inputs a kernel writes (they are outputs too), so every run starts from the same data.
Status restore(ZeContext& ze, const StudioCase& spec, const Buffers& buffers, const StudioBytes& inputs) {
  for (const auto& id:spec.outputs)
    if (const auto it=inputs.find(id);it!=inputs.end()) ZERO_CHECK(ze.copy(buffers.at(id).mapped(),it->second.data(),it->second.size()));
  return {};
}

// Every written buffer starts at zero, so a kernel that skips work cannot pass on another's output.
Result<std::vector<char>> outputs(ZeContext& ze, const StudioCase& spec, const Buffers& buffers, ZeBatch& batch) {
  for (const auto& b:spec.buffers)
    if (!b.input()) ZERO_CHECK(ze.fill_zero(buffers.at(b.name).mapped(),b.bytes));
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

// The case's buffers, those in `crossing` in memory across a 4 GiB boundary. The rest are views of the usual ones.
struct Moved { std::vector<std::unique_ptr<ZeBoundaryMemory>> memory; Buffers buffers; };
Result<Moved> move(ZeContext& ze, const Buffers& buffers, const StudioBytes& inputs, const std::set<std::string>& crossing) {
  Moved out;
  for (const auto& [name,buffer]:buffers) {
    const size_t below=ZeBoundaryMemory::middle(buffer.size());
    if (crossing.contains(name) && below) {
      ZERO_ASSIGN(memory,ZeBoundaryMemory::create(ze,buffer.size(),below));
      if (const auto it=inputs.find(name);it!=inputs.end())
        ZERO_CHECK(ze.copy(memory->buffer().mapped(),it->second.data(),it->second.size()));
      out.memory.push_back(std::move(memory));
    }
    const ZeBuffer& from=crossing.contains(name) && below?out.memory.back()->buffer():buffer;
    ZERO_ASSIGN(view,ZeBuffer::view(from,0,buffer.size()));
    out.buffers.emplace(name,std::move(view));
  }
  return out;
}

// The names of the buffers that change a chain's output `got` when they cross the boundary, one at a time.
Result<std::string> boundary(ZeContext& ze, const StudioCase& spec, const Buffers& buffers, const StudioBytes& inputs,
                             const std::vector<const Choice*>& chain, const std::vector<char>& got) {
  const auto same=[&](const std::set<std::string>& crossing)->Result<bool> {
    ZERO_ASSIGN(moved,move(ze,buffers,inputs,crossing));
    ZERO_ASSIGN(batch,record(ze,spec,moved.buffers,chain));
    ZERO_CHECK(restore(ze,spec,moved.buffers,inputs));
    ZERO_ASSIGN(output,outputs(ze,spec,moved.buffers,batch));
    return output==got;
  };
  std::set<std::string> all;
  for (const auto& [name,buffer]:buffers) all.insert(name);
  ZERO_ASSIGN(together,same(all));
  if (together) return std::string{};
  std::string wrong;
  for (const auto& name:all) {
    ZERO_ASSIGN(alone,same({name}));
    if (!alone) wrong+=(wrong.empty()?"":", ")+name;
  }
  return wrong.empty()?std::string("only together"):wrong;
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
  if (options.boundary) return choices;
  for (size_t s=0;s<spec.stages.size();++s) {
    const auto& stage=spec.stages[s];
    for (const auto& [name,sibling]:stage.siblings) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(ze,options.kernels,name.c_str()));
      ZERO_ASSIGN(code,count(fs::path(options.kernels)/name/(".text."+name+".asm")));
      choices.push_back({s,name,sibling.launch,std::move(kernel),code,sibling.args});
    }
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
  std::vector<char> expected, shipped_output, truth;
  bool shipped_ok=false;
  StudioResult shipped_mark;
  StudioBytes inputs;
  for (const auto& b:spec.buffers)
    if (b.input()) { ZERO_ASSIGN(bytes,read_back(*ze,buffers.at(b.name))); inputs.emplace(b.name,std::move(bytes)); }
  if (!spec.reference.empty()) {
    ZERO_ASSIGN(want,studio_reference(spec,inputs));
    expected=std::move(want);
    if (spec.truth) {
      StudioCase precise=spec;
      precise.precise=true;
      ZERO_ASSIGN(exact,studio_reference(precise,inputs));
      truth=std::move(exact);
    }
  }
  // Results are told apart by kernel name: the n-th stage of one kernel reports as kernel#n.
  std::vector<std::string> names;
  std::map<std::string,int> uses;
  for (const auto& stage:spec.stages) {
    const int n=++uses[stage.kernel];
    names.push_back(n==1?stage.kernel:stage.kernel+"#"+std::to_string(n));
  }
  for (size_t i=0;i<choices.size();++i) {
    const Choice& c=choices[i];
    std::vector<const Choice*> chain;
    for (size_t s=0;s<spec.stages.size();++s) chain.push_back(c.variant!="shipped" && c.stage==s?&c:&choices[s]);
    // The shipped stages share one chain: record it once, for the first of them.
    const bool shipped=c.variant=="shipped";
    StudioResult mark;
    mark.kernel=names[c.stage];
    mark.variant=c.variant;
    if (!shipped || i==0) {
      ZERO_ASSIGN(batch,record(*ze,spec,buffers,chain));
      ZERO_CHECK(restore(*ze,spec,buffers,inputs));
      ZERO_ASSIGN(got,outputs(*ze,spec,buffers,batch));
      if (i==0 && spec.reference.empty()) expected=got;
      if (i==0) shipped_output=got;
      mark.exact=got==expected;
      mark.error=studio_case_error(spec,got,expected);
      mark.same_as_shipped=got==shipped_output;
      if (spec.truth) mark.accuracy=studio_accuracy(got,expected,truth);
      if (spec.truth && i==0) mark.cpu_accuracy=studio_accuracy(expected,expected,truth);
      const bool close=studio_case_matches(spec,got,expected);
      // A variant keeps the shipped bits or hits the reference exactly, unless the case says its numbers are its own.
      mark.passed=i==0?close:mark.exact || (mark.same_as_shipped && shipped_ok) ||
                  (spec.stages[c.stage].own.contains(c.variant) && close);
      if (options.boundary) {
        ZERO_ASSIGN(wrong,boundary(*ze,spec,buffers,inputs,chain,got));
        mark.boundary=std::move(wrong);
        mark.passed=mark.passed && mark.boundary.empty();
      }
      if (i==0) { shipped_ok=mark.passed; shipped_mark=mark; }
      if (options.repeat && options.plain) {
        ZERO_ASSIGN(repeated,record(*ze,spec,buffers,chain,options.plain));
        batch=std::move(repeated);
      }
      batches.push_back(std::move(batch));
    } else {  // the later shipped stages ran in the first one's chain
      mark=shipped_mark;
      mark.kernel=names[c.stage];
    }
    results.push_back(std::move(mark));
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
      ZERO_CHECK(restore(*ze,spec,buffers,inputs));  // outside the timed dispatch
      const auto started=std::chrono::steady_clock::now();
      ZERO_CHECK(batches[b].run(!options.plain));
      const std::chrono::duration<double,std::milli> took=std::chrono::steady_clock::now()-started;
      if (round<kWarmup) continue;
      ZeBatch::Times times;
      std::vector<DispatchCounters> counted;
      if (!options.plain) {
        ZERO_ASSIGN(measured,batches[b].timings());
        ZERO_ASSIGN(read,batches[b].counters());
        times=std::move(measured);
        counted=std::move(read);
      }
      const auto keep=[&](size_t result, size_t stage) {
        results[result].ms.push_back(options.plain?took.count()/options.plain:times.dispatch_ms[stage]);
        if (!options.plain && ze->metrics()) results[result].counters.push_back(counted[stage]);
      };
      if (b==0) for (size_t s=0;s<stages;++s) keep(s,s);
      else keep(stages+b-1,choices[stages+b-1].stage);
    }
  return results;
}
}

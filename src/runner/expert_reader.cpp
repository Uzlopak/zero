#include "runner/expert_reader.hpp"
#include "runner/expert_file.hpp"
#include "format/qwen4_decode.hpp"
#include "format/read_ahead.hpp"
#include "layers/dense.hpp"
#include "model/config.hpp"

#include <algorithm>
#include <array>
#include <condition_variable>
#include <cstdlib>
#include <mutex>
#include <pthread.h>

namespace zero {
struct ExpertReader::State {
  struct Worker {
    State* owner;
    std::optional<ReadAhead> source;
    std::span<uint8_t> scratch;
    pthread_t thread{};
  };
  std::shared_ptr<ExpertFile> packed;
  std::unique_ptr<uint8_t,decltype(&std::free)> scratch{nullptr,std::free};
  size_t direct_parts=0;
  size_t blocking_limit=0, jobs=0, since_release=0, parts=1;
  std::vector<Worker> workers;
  std::vector<std::array<uint64_t,3>> offsets;
  uint32_t experts{}, hidden{}, width{};
  size_t gate_bytes{}, down_bytes{}, record{};

  std::mutex mutex;
  std::condition_variable work, done;
  bool stopping=false, busy=false;
  Status result;
  uint32_t layer{};
  std::span<const uint32_t> ids;
  std::span<uint8_t> out;
  std::span<ExpertTarget> targets;
  size_t next=0, remaining=0;

  [[nodiscard]] Status pack(Worker& worker,size_t job) {
    if (!targets.empty()) {
      const auto i=job/parts;
      return packed->scatter(layer,ids[i],targets[i],job%parts,parts,
                             direct_parts?worker.scratch:std::span<uint8_t>{});
    }
    if (packed) return packed->read(layer,ids[job],out.subspan(job*record,record));
    const size_t index=job/3, part=job%3;
    const bool down=part==2;
    const size_t rows=down?hidden:width, cols=down?width:hidden;
    const size_t bytes=down?down_bytes:gate_bytes;
    const uint64_t base=offsets[layer][part]+ids[index]*bytes;
    auto target=out.subspan(index*record+part*gate_bytes,bytes);
    // Keep requests within one ReadAhead piece even for large projections.
    // IQ4_XS interleaves four SIMD8 groups across each K block.
    const size_t strip=down?8:32, group=bytes/rows*strip;
    const size_t chunk=std::max(size_t(1),(size_t(2)<<20)/group)*group;
    for (size_t at=0;at<bytes;at+=chunk) {
      auto dst=target.subspan(at,std::min(chunk,bytes-at));
      ZERO_ASSIGN(raw,worker.source->get({base+at,dst.size()}));
      const size_t count=dst.size()/group*strip;
      ZERO_CHECK(down?qwen4_ze_interleave_q4k(raw,count,cols,dst):qwen4_ze_interleave_iq4xs(raw,count,cols,dst));
    }
    return {};
  }

  static void* run(void* context) {
    auto& worker=*static_cast<Worker*>(context);
    auto& s=*worker.owner;
    std::unique_lock lock(s.mutex);
    for (;;) {
      s.work.wait(lock,[&]{return s.stopping || s.next<s.jobs;});
      if (s.stopping) return nullptr;
      const size_t job=s.next++;
      lock.unlock();
      Status status=s.pack(worker,job);
      lock.lock();
      if (!status && s.result) s.result=std::move(status);
      if (!--s.remaining) s.done.notify_one();
    }
  }

  ~State() {
    { std::lock_guard lock(mutex); stopping=true; }
    work.notify_all();
    for (auto& worker:workers) (void)pthread_join(worker.thread,nullptr);
  }
};

ExpertReader::ExpertReader()=default;
ExpertReader::~ExpertReader()=default;
Result<std::unique_ptr<ExpertReader>> ExpertReader::create(const GgufFile& file,const Qwen4Config& c,
                                                         uint32_t layers,uint32_t threads,std::shared_ptr<ExpertFile> packed) {
  ZERO_CHECK(check_expert_read_threads(threads));
  if (!layers || layers>c.layers || layers>file.tensors().size()/3 || !c.experts || !c.hidden || !c.expert_width)
    return failure("Qwen4: invalid expert reader dimensions");
  ZERO_ASSIGN(gate_row,qwen4_row_bytes(GgufType::IQ4_XS,c.hidden));
  ZERO_ASSIGN(down_row,qwen4_row_bytes(GgufType::Q4_K,c.expert_width));
  if (gate_row>SIZE_MAX/c.expert_width || down_row>SIZE_MAX/c.hidden)
    return failure("Qwen4: expert projection size overflow");
  auto reader=std::unique_ptr<ExpertReader>(new ExpertReader);
  reader->state_=std::make_unique<State>();
  State& s=*reader->state_;
  s.hidden=c.hidden;
  s.width=c.expert_width;
  s.experts=c.experts;
  s.gate_bytes=gate_row*s.width;
  s.down_bytes=down_row*s.hidden;
  if (s.gate_bytes>(SIZE_MAX-s.down_bytes)/2) return failure("Qwen4: expert record size overflow");
  s.record=2*s.gate_bytes+s.down_bytes;
  s.offsets.resize(layers);
  for (uint32_t layer=0;layer<layers;++layer) {
    for (size_t part=0;part<3;++part) {
      const auto side=std::array{"gate","up","down"}[part];
      const auto name="blk."+std::to_string(layer)+".ffn_"+side+"_exps.weight";
      const auto t=std::ranges::find(file.tensors(),name,&GgufTensor::name);
      if (t==file.tensors().end()) return failure("Qwen4: missing tensor "+name);
      const bool down=part==2;
      if (t->type!=(down?GgufType::Q4_K:GgufType::IQ4_XS) || t->shape.size()!=3 ||
          t->shape[0]!=(down?s.width:s.hidden) || t->shape[1]!=(down?s.hidden:s.width) ||
          t->shape[2]!=s.experts || t->byte_size%s.experts || t->byte_size/s.experts!=(down?s.down_bytes:s.gate_bytes) ||
          t->byte_offset>file.mapped_size() || t->byte_size>file.mapped_size()-t->byte_offset)
        return failure("Qwen4: unsupported format or size of "+name,ErrorCode::unsupported);
      s.offsets[layer][part]=t->byte_offset;
    }
  }
  s.packed=std::move(packed);
  size_t chunk=0;
  if (s.packed) {
    ZERO_CHECK(s.packed->check_source(file,c));
    threads=std::min(threads,std::max(8u,c.experts));
    if (s.packed->direct_io()) {
      // One record shared by the pool, independent of batch size. Round
      // each worker's slice down to whole pages and add jobs for any tail.
      const auto pages=s.record/4096;
      if (!pages || s.record%4096) return failure("invalid direct I/O record size");
      threads=uint32_t(std::min<size_t>(threads,pages));
      chunk=pages/threads*4096;
      s.scratch.reset(static_cast<uint8_t*>(std::aligned_alloc(4096,s.record)));
      if (s.scratch) s.direct_parts=(s.record+chunk-1)/chunk;
    }
    s.blocking_limit=threads==1?c.experts:c.experts_used;
    if (threads==1) return reader;
  }
  // Only GGUF workers need a conversion buffer. Reserve before passing
  // worker addresses to pthread_create so later additions cannot move them.
  s.workers.reserve(threads);
  for (uint32_t i=0;i<threads;++i) {
    std::optional<ReadAhead> source;
    if (!s.packed) {
      ZERO_ASSIGN(raw,ReadAhead::create(file.descriptor()));
      source.emplace(std::move(raw));
    }
    std::span<uint8_t> scratch;
    if (s.scratch) scratch={s.scratch.get()+i*chunk,chunk};
    auto& worker=s.workers.emplace_back(&s,std::move(source),scratch);
    const int error=pthread_create(&worker.thread,nullptr,State::run,&worker);
    if (error) {
      s.workers.pop_back();
      return failure("cannot start expert reader",ErrorCode::io,error);
    }
  }
  return reader;
}

Status ExpertReader::read(uint32_t layer,std::span<const uint32_t> ids,std::span<uint8_t> out) {
  State& s=*state_;
  if (layer>=s.offsets.size() || ids.size()>s.experts || ids.size()>out.size()/s.record)
    return failure("Qwen4: invalid expert read range or destination");
  for (auto id:ids) if (id>=s.experts) return failure("Qwen4: expert id out of range");
  if (ids.empty()) return {};
  const auto from=reinterpret_cast<uintptr_t>(ids.data()), to=reinterpret_cast<uintptr_t>(out.data());
  if (from<to+ids.size()*s.record && to<from+ids.size_bytes())
    return failure("Qwen4: expert records overlap the requested ids");
  return submit(layer,ids,out,{});
}

Status ExpertReader::place(uint32_t layer,std::span<const uint32_t> ids,std::span<ExpertTarget> targets) {
  State& s=*state_;
  if (!s.packed || layer>=s.offsets.size() || ids.size()>s.experts || ids.size()!=targets.size())
    return failure("invalid direct expert request");
  for (auto id:ids) if (id>=s.experts) return failure("invalid direct expert id");
  if (ids.empty()) return {};
  return submit(layer,ids,{},targets);
}

Status ExpertReader::submit(uint32_t layer,std::span<const uint32_t> ids,std::span<uint8_t> out,
                            std::span<ExpertTarget> targets) {
  State& s=*state_;
  std::unique_lock lock(s.mutex);
  if (s.busy) return failure("Qwen4: expert reader busy");
  if (s.direct_parts && !s.packed->direct_io()) s.direct_parts=0;
  const bool aligned=!targets.empty() && s.direct_parts;
  // Linux may retain pages fetched beyond the requested records. Release
  // them between batches, never while workers still use the descriptor.
  if (s.packed && !aligned && (s.since_release+=ids.size())>=64) {
    s.packed->release_read_ahead();
    s.since_release=0;
  }
  // Buffered reads split only small requests. Direct reads always fit
  // each job in its worker's private portion of the aligned buffer.
  s.parts=1;
  if (aligned) s.parts=s.direct_parts;
  else if (!targets.empty()) {
    const size_t spare=s.workers.size()/ids.size();
    if (spare>=4) s.parts=std::min<size_t>(8,spare);
  }
  if (s.packed && (s.workers.empty() ||
      (targets.empty()?ids.size()<=s.blocking_limit:ids.size()==1 && s.parts==1))) {
    for (size_t j=0;j<ids.size();++j) {
      if (targets.empty()) ZERO_CHECK(s.packed->read(layer,ids[j],out.subspan(j*s.record,s.record)));
      else if (aligned) ZERO_CHECK(s.packed->scatter(layer,ids[j],targets[j],0,1,{s.scratch.get(),s.record}));
      else ZERO_CHECK(s.packed->scatter(layer,ids[j],targets[j]));
    }
    return {};
  }
  s.busy=true;
  s.result={};
  s.ids=ids;
  s.out=out;
  s.targets=targets;
  s.layer=layer;
  s.next=0;
  s.remaining=s.jobs=(s.packed?s.parts:3)*ids.size();
  s.work.notify_all();
  // Drain even on I/O failure before giving the caller back its spans.
  s.done.wait(lock,[&]{return !s.remaining;});
  s.ids={};
  s.out={};
  s.targets={};
  s.busy=false;
  return std::move(s.result);
}
}

#include "core/dispatch_trace.hpp"
#include "core/dispatch_label.hpp"

#include <algorithm>
#include <format>
#include <fstream>

namespace zero {
std::string mermaid_text(std::string_view text) {
  std::string out;
  for (const char c:text) {
    if (c=='"') out+="#quot;";
    else out+=c;
  }
  return out;
}

double occupancy_percent(const DispatchLaunch& launch, const DeviceThreads& device) {
  const uint64_t lanes=uint64_t(launch.block[0])*launch.block[1]*launch.block[2];
  const uint64_t groups=uint64_t(launch.grid[0])*launch.grid[1]*launch.grid[2];
  if (launch.indirect || !lanes || !launch.subgroup || !launch.registers || !device.cores) return -1;
  const uint64_t threads=uint64_t(device.threads_per_core)*128/launch.registers;
  const uint64_t each=(lanes+launch.subgroup-1)/launch.subgroup;
  uint64_t per_core=threads/each;
  if (launch.slm_bytes) per_core=std::min<uint64_t>(per_core,device.slm_bytes/launch.slm_bytes);
  if (!per_core) return -1;
  return 100.0*double(std::min(groups,per_core*device.cores)*each)/double(threads*device.cores);
}

Status write_graph(const std::string& directory, std::string_view name, std::string_view text) {
  const std::string path=directory+"/"+std::string(name)+".mmd";
  std::ofstream file(path,std::ios::binary|std::ios::trunc);
  if (!(file<<text<<std::flush)) return failure("cannot write graph "+path,ErrorCode::io);
  return {};
}

namespace {
// Rates weigh by the time they were counted over; time and bytes add up.
void accumulate(DispatchCounters& sum, const DispatchCounters& one) {
  sum.ns+=one.ns;
  for (const auto rate:{&DispatchCounters::active,&DispatchCounters::stall,&DispatchCounters::occupancy,
                        &DispatchCounters::fpu,&DispatchCounters::xmx,&DispatchCounters::send,&DispatchCounters::ipc,
                        &DispatchCounters::mhz})
    sum.*rate+=one.*rate*one.ns;
  sum.read_bytes+=one.read_bytes;
  sum.write_bytes+=one.write_bytes;
}

DispatchCounters mean(DispatchCounters sum, uint64_t runs) {
  for (const auto rate:{&DispatchCounters::active,&DispatchCounters::stall,&DispatchCounters::occupancy,
                        &DispatchCounters::fpu,&DispatchCounters::xmx,&DispatchCounters::send,&DispatchCounters::ipc,
                        &DispatchCounters::mhz})
    sum.*rate/=sum.ns;
  for (const auto total:{&DispatchCounters::ns,&DispatchCounters::read_bytes,&DispatchCounters::write_bytes})
    sum.*total/=double(runs);
  return sum;
}
}

void DispatchTrace::add(const void* key, std::span<const DispatchInfo> dispatches, std::span<const double> ms,
                        std::span<const uint64_t> weight_bytes,
                        std::span<const double> start_ms,
                        std::span<const DispatchCounters> counters) {
  const size_t count=std::min({dispatches.size(),ms.size(),weight_bytes.size()});
  const auto matches=[&](const Batch& b) {
    if(b.key!=key||b.context!=context_||b.nodes.size()!=count)return false;
    for(size_t i=0;i<count;++i)if(b.nodes[i].name!=dispatches[i].name||b.nodes[i].section!=dispatches[i].section||
        b.nodes[i].launch.grid!=dispatches[i].launch.grid||b.nodes[i].launch.block!=dispatches[i].launch.block)return false;
    return true;
  };
  auto found=std::ranges::find_if(batches_,matches);
  if (found==batches_.end()) found=batches_.insert(batches_.end(),Batch{key,context_,0,{}});
  Batch& batch=*found;
  ++batch.submissions;
  if (batch.nodes.size()<count) batch.nodes.resize(count);
  double end=-1;  // when the dispatches recorded so far had all finished; below 0: none ran
  for (size_t i=0;i<count;++i) {
    Node& node=batch.nodes[i];
    node.name=dispatches[i].name;
    node.section=dispatches[i].section;
    node.waits=dispatches[i].waits;
    node.launch=dispatches[i].launch;
    if (!(ms[i]>0)) continue;
    node.min_ms=node.runs ? std::min(node.min_ms,ms[i]) : ms[i];
    node.max_ms=std::max(node.max_ms,ms[i]);
    node.ms+=ms[i];
    if (i<counters.size() && counters[i].ns>0) { accumulate(node.counters,counters[i]); ++node.counted; }
    node.weight_bytes+=weight_bytes[i];
    ++node.runs;
    if (i>=start_ms.size()) continue;
    if (end>=0) {
      node.gap_ms+=std::max(0.0,start_ms[i]-end);
      ++node.gaps;
    }
    end=std::max(end,start_ms[i]+ms[i]);
  }
}

std::map<std::string,DispatchTrace::Cost> DispatchTrace::costs() const {
  std::map<std::string,Cost> result;
  for (const auto& batch:batches_) for (const auto& node:batch.nodes) {
    if (!node.runs) continue;
    auto& cost=result[node.name];
    cost.ms+=node.ms;
    cost.weight_bytes+=node.weight_bytes;
  }
  return result;
}

double DispatchTrace::kernel_ms() const {
  double gpu=0;
  for (const Batch& batch:batches_)
    for (const Node& node:batch.nodes) gpu+=node.ms;
  return gpu;
}
std::string DispatchTrace::mermaid(std::string_view phase, size_t count, double seconds, std::string_view units) const {
  const double gpu=kernel_ms();
  std::string out="flowchart TD\n  classDef hot fill:#f8a18b\n  classDef warm fill:#ffdc97\n";
  out+=std::format("  summary[\"{}: {} {}, {:.3f} s wall, {:.3f} s GPU<br/>times and weight MB are means per run; "
      "edges are execution order<br/>sg: logical subgroup; occ: theoretical share of hardware threads, not measured; "
      "kernel sums may overlap<br/>weight_bw: weight bytes over time, of {:.1f} GB/s (activations and KV not counted); "
      "gap: idle before the start, in the profiled run<br/>MEM-BOUND: traffic at {:.0f}% of that or more "
      "(all counted traffic where there are counters, else weight_bw); else COMPUTE-BOUND: compute or xmx of "
      "{:.0f}% or more; else LATENCY/LAUNCH-BOUND: gap no shorter than the run{}\"]\n",mermaid_text(phase),count,
      mermaid_text(units),seconds,gpu/1000,kPeakBytesPerMs/1e6,kMemoryBound,kComputeBound,
      note_.empty() ? std::string{} : "<br/>"+mermaid_text(note_));
  std::string edges;
  for (size_t b=0;b<batches_.size();++b) {
    const Batch& batch=batches_[b];
    out+=std::format("  subgraph b{}[\"batch {}: {} submissions{}\"]\n",b,b,batch.submissions,
        batch.context.empty()?std::string{}:" | "+mermaid_text(batch.context));
    std::string_view section;
    size_t sections=0;
    std::vector<size_t> before, together;  // the stage waited for, and the one being filled
    bool open=false;
    for (size_t i=0;i<batch.nodes.size();++i) {
      const Node& node=batch.nodes[i];
      if (i==0 || node.section!=section) {
        if (open) out+="  end\n";
        section=node.section;
        open=!section.empty();
        if (open) out+=std::format("  subgraph b{}s{}[\"{}\"]\n",b,sections++,mermaid_text(section));
      }
      const double share=gpu>0?100*node.ms/gpu:0.0;
      DispatchStats stats{.share=share,.runs=node.runs};
      if (node.runs) {
        stats.ms=node.ms/double(node.runs);
        stats.weight_bytes=double(node.weight_bytes)/double(node.runs);
        stats.min_ms=node.min_ms;
        stats.max_ms=node.max_ms;
      }
      if (node.counted) {
        stats.counters=mean(node.counters,node.counted);
      }
      if (node.gaps) stats.gap_ms=node.gap_ms/double(node.gaps);
      out+=std::format("    b{}d{}[\"{}<br/>{}\"]{}\n",b,i,mermaid_text(node.name),dispatch_label(stats,node.launch),
          share>=1?":::hot":share>=0.35?":::warm":"");
      for (const size_t from:before) edges+=std::format("  b{}d{} --> b{}d{}\n",b,from,b,i);
      together.push_back(i);
      if (node.waits) { before=std::move(together); together.clear(); }
    }
    if (open) out+="  end\n";
    out+="  end\n";
  }
  return out+edges;
}
}

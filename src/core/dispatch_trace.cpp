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
  auto found=std::ranges::find(batches_,key,&Batch::key);
  if (found==batches_.end()) found=batches_.insert(batches_.end(),Batch{key,0,{}});
  Batch& batch=*found;
  ++batch.submissions;
  const size_t count=std::min({dispatches.size(),ms.size(),weight_bytes.size()});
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

std::string DispatchTrace::mermaid(std::string_view phase, size_t tokens, double seconds) const {
  double gpu=0;
  for (const Batch& batch:batches_)
    for (const Node& node:batch.nodes) gpu+=node.ms;
  std::string out="flowchart TD\n  classDef hot fill:#f8a18b\n  classDef warm fill:#ffdc97\n";
  out+=std::format("  summary[\"{}: {} tokens, {:.3f} s wall, {:.3f} s GPU<br/>times and weight MB are means per run; "
      "edges are execution order<br/>sg: logical subgroup; occ: theoretical share of hardware threads, not measured; "
      "one compute queue<br/>weight_bw: weight bytes over time, of 69.5 GB/s (activations and KV not counted); "
      "gap: idle before the start, in the profiled run<br/>MEM-BOUND: weight_bw of 70% or more; "
      "else LATENCY/LAUNCH-BOUND: gap no shorter than the run{}\"]\n",mermaid_text(phase),tokens,seconds,gpu/1000,
      note_.empty() ? std::string{} : "<br/>"+mermaid_text(note_));
  std::string edges;
  for (size_t b=0;b<batches_.size();++b) {
    const Batch& batch=batches_[b];
    out+=std::format("  subgraph b{}[\"batch {}: {} submissions\"]\n",b,b,batch.submissions);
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

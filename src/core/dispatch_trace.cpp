#include "core/dispatch_trace.hpp"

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

void DispatchTrace::add(const void* key, std::span<const DispatchInfo> dispatches, std::span<const double> ms,
                        std::span<const uint64_t> weight_bytes) {
  auto found=std::ranges::find(batches_,key,&Batch::key);
  if (found==batches_.end()) found=batches_.insert(batches_.end(),Batch{key,0,{}});
  Batch& batch=*found;
  ++batch.submissions;
  const size_t count=std::min({dispatches.size(),ms.size(),weight_bytes.size()});
  if (batch.nodes.size()<count) batch.nodes.resize(count);
  for (size_t i=0;i<count;++i) {
    Node& node=batch.nodes[i];
    node.name=dispatches[i].name;
    node.section=dispatches[i].section;
    node.waits=dispatches[i].waits;
    if (!(ms[i]>0)) continue;
    node.ms+=ms[i];
    node.weight_bytes+=weight_bytes[i];
    ++node.runs;
  }
}

std::string DispatchTrace::mermaid(std::string_view phase, size_t tokens, double seconds) const {
  double gpu=0;
  for (const Batch& batch:batches_)
    for (const Node& node:batch.nodes) gpu+=node.ms;
  std::string out="flowchart TD\n  classDef hot fill:#f8a18b\n  classDef warm fill:#ffdc97\n";
  out+=std::format("  summary[\"{}: {} tokens, {:.3f} s wall, {:.3f} s GPU<br/>times and MB are means per run; "
      "edges are execution order\"]\n",mermaid_text(phase),tokens,seconds,gpu/1000);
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
      std::string label="skipped";
      if (node.runs) {
        label=std::format("{:.3f} ms x {}<br/>{:.1f}%",node.ms/double(node.runs),node.runs,share);
        if (node.weight_bytes) label+=std::format(", {:.1f} MB weights",double(node.weight_bytes)/double(node.runs)/1e6);
      }
      out+=std::format("    b{}d{}[\"{}<br/>{}\"]{}\n",b,i,mermaid_text(node.name),label,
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

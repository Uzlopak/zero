#include "startup_trace.hpp"
#include "dispatch_analytics_mermaid.hpp"
#include <algorithm>
#include <iomanip>
#include <sstream>
#include <sys/resource.h>

namespace zero {
Result<std::string> StartupTrace::mermaid(const StartupMetadata& m) const {
  if (invalid_ || !stack_.empty() || entries_.empty())
    return failure("startup trace is incomplete or its counters overflowed");
  uint64_t mapped=0,allocated=0,buffers=0,count=0,pipelines=0,reads=0,dispatches=0,submissions=0;
  const auto sum=[](uint64_t& total,uint64_t value) {
    if (value>UINT64_MAX-total) return false;
    total+=value; return true;
  };
  double total_ms=0;
  for (const auto& e:entries_) {
    if (!sum(mapped,e.metrics.mapped_bytes) || !sum(allocated,e.metrics.allocated_bytes) ||
        !sum(buffers,e.metrics.buffer_bytes) || !sum(count,e.metrics.allocations) || !sum(pipelines,e.metrics.pipelines) ||
        !sum(reads,e.metrics.read_bytes) || !sum(dispatches,e.metrics.preparation_dispatches) ||
        !sum(submissions,e.metrics.preparation_submissions))
      return failure("startup summary counters overflowed");
    if (e.parent==StartupEntry::no_parent) total_ms+=e.inclusive_ms;
  }
  std::ostringstream out;
  out<<std::fixed<<std::setprecision(3)<<"flowchart TD\n"
     <<"  %% Measured startup wall time; tree edges show containment, not GPU dependencies.\n"
     <<"  startup[\"mode=startup<br/>model="<<mermaid_escape(m.model)
     <<"<br/>revision="<<mermaid_escape(m.revision)<<" tree="<<mermaid_escape(m.working_tree)
     <<"<br/>device="<<mermaid_escape(m.device)<<"<br/>startup_wall_ms="<<total_ms
     <<"<br/>file_bytes="<<m.file_bytes<<" tensors="<<m.tensors<<" vocabulary="<<m.vocabulary
     <<"<br/>context_capacity="<<m.context<<" prefill_batch="<<m.prefill_batch
     <<" expert_prefill="<<m.expert_prefill
     <<"<br/>inference_dispatches=0; no warmup or inference; teardown excluded"
     <<"<br/>one observed startup; OS page cache and driver cache are not reset\"]\n"
     <<"  memory[\"Memory accounting<br/>mapped_virtual_bytes="<<mapped
     <<"<br/>cumulative_buffer_bytes="<<buffers<<" cumulative_allocated_bytes="<<allocated
     <<"<br/>allocations="<<count<<" pipelines="<<pipelines
     <<"<br/>read_bytes="<<reads<<" preparation_dispatches="<<dispatches<<" preparation_submissions="<<submissions;
  rusage usage{};
  if (getrusage(RUSAGE_SELF,&usage)==0)
    out<<"<br/>process_peak_rss_bytes="<<uint64_t(std::max(0L,usage.ru_maxrss))*1024u;
  out<<"<br/>Mapped bytes are virtual address space, not resident memory."
     <<"<br/>Allocation totals include temporary/freed buffers; not live RAM or VRAM."
     <<"<br/>Source/prepared bytes are logical spans, not physical disk or DRAM traffic.\"]\n"
     <<"  startup --> memory\n"
     <<"  classDef hot fill:#fee2e2,stroke:#b91c1c\n"
     <<"  classDef warm fill:#fef3c7,stroke:#b45309\n";
  for (size_t i=0;i<entries_.size();++i) {
    const auto& e=entries_[i];const auto& b=e.metrics;
    out<<"  p"<<i<<"[\""<<mermaid_escape(e.name)<<"<br/>calls="<<e.calls
       <<"<br/>inclusive_ms="<<e.inclusive_ms<<" self_ms="<<e.self_ms<<" max_call_ms="<<e.max_ms
       <<"<br/>minor_faults="<<e.minor_faults<<" major_faults="<<e.major_faults;
    for (auto [label,value]:{std::pair{"mapped_virtual_bytes",b.mapped_bytes},
         {"source_bytes",b.source_bytes},{"prepared_bytes",b.prepared_bytes},{"buffer_bytes",b.buffer_bytes},
         {"allocated_bytes",b.allocated_bytes},{"allocations",b.allocations},{"files",b.files},
         {"cache_hits",b.cache_hits},{"pipelines",b.pipelines},{"read_bytes",b.read_bytes},
         {"preparation_dispatches",b.preparation_dispatches},{"preparation_submissions",b.preparation_submissions}})
      if (value) out<<"<br/>"<<label<<'='<<value;
    out<<"\"]\n  ";
    if (e.parent==StartupEntry::no_parent) out<<"startup";
    else {
      if (e.parent>=i) return failure("invalid startup trace parent");
      out<<'p'<<e.parent;
    }
    out<<" --> p"<<i<<'\n';
    if (total_ms>0 && e.self_ms/total_ms>=0.1) out<<"  class p"<<i<<" hot\n";
    else if (total_ms>0 && e.self_ms/total_ms>=0.02) out<<"  class p"<<i<<" warm\n";
  }
  return out.str();
}
}

#include "dispatch_analytics_mermaid.hpp"
#include <algorithm>
#include <map>
#include <set>
#include <sstream>
#include <tuple>

namespace zero {
namespace {
std::string stages(VkPipelineStageFlags2 bits) {
  std::string s;
  for (auto [mask,name] : {std::pair{VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT,"CS"},
                          {VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT,"INDIRECT"},
                          {VK_PIPELINE_STAGE_2_HOST_BIT,"HOST"}})
    if (bits & mask) { if (!s.empty()) s += '+'; s += name; }
  return s.empty() ? "none" : s;
}
std::string accesses(VkAccessFlags2 bits) {
  std::string s;
  for (auto [mask,name] : {std::pair{VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT,"write"},
                          {VK_ACCESS_2_SHADER_STORAGE_READ_BIT,"read"},
                          {VK_ACCESS_2_INDIRECT_COMMAND_READ_BIT,"args"},
                          {VK_ACCESS_2_HOST_READ_BIT,"host-read"}})
    if (bits & mask) { if (!s.empty()) s += '/'; s += name; }
  return s.empty() ? "none" : s;
}
std::string barrier_label(const RecordedCommand& c, uint32_t index) {
  return "cmd " + std::to_string(index) + " vkCmdPipelineBarrier2<br/>" +
      stages(c.barrier.srcStageMask) + ':' + accesses(c.barrier.srcAccessMask) + " -> " +
      stages(c.barrier.dstStageMask) + ':' + accesses(c.barrier.dstAccessMask) +
      "<br/>" + mermaid_escape(c.purpose);
}
}

Result<std::string> DispatchGraph::mermaid(std::span<const uint32_t> requested_details, const GraphAnalytics* analytics) const {
  const AnalyticsOptions options = analytics ? analytics->options : AnalyticsOptions{};
  if (analytics) {
    ZERO_ASSIGN(identity,graph_identity(*this));
    if (analytics->graph_id != identity || analytics->dispatches.size() != dispatches.size() || analytics->scopes.size() != scopes.size())
      return failure("analytics do not match the displayed graph");
  }
  std::vector<uint32_t> details(requested_details.begin(),requested_details.end());
  if (analytics && analytics->available) for (auto scope : analytics->hottest_scopes)
    if (std::ranges::find(details,scope) == details.end()) details.push_back(scope);
  std::ostringstream out;
  ZERO_ASSIGN(deps, dependencies());
  ZERO_ASSIGN(candidates, fusion_candidates(options.fusion_register_limit));
  for (auto scope : details)
    if (scope >= scopes.size()) return failure("detail scope index outside graph");
  const auto barriers = std::ranges::count_if(commands, [](const auto& c) { return c.is_barrier; });
  out << "flowchart TD\n  %% Actual recorded workload: " << std::ranges::count_if(commands,[](const auto& c){return !c.is_barrier;})
      << " dispatches, " << barriers << " vkCmdPipelineBarrier2 calls.\n"
      << "  %% D ids are registration ids; cmd numbers are actual recording positions.\n"
      << "  %% Solid edges: declared SSBO RAW flow. Dotted edges: recorded order; other scopes omitted.\n"
      << "  %% B ids are stable VkBuffer identities; @b gives the bound descriptor index.\n"
      << "  %% Read-only weights/uniforms are omitted from focused dataflow. No fusion is performed.\n"
      << "  classDef fusion stroke:#a66b00,stroke-width:2px\n"
      << "  classDef sync fill:#e8efff,stroke:#526da8\n"
      << "  classDef external fill:#f4f4f4,stroke:#999\n";
  std::vector<uint32_t> counts(scopes.size()), registers(scopes.size());
  if (analytics) analytics_header(out,*analytics);
  for (const auto& c : commands) if (!c.is_barrier) {
    const auto& d = dispatches[c.dispatch];
    ++counts[d.scope];
    registers[d.scope] = std::max(registers[d.scope],d.registers);
  }
  std::set<int32_t> logical_blocks;
  for (const auto& s : scopes) if (s.logical >= 0) logical_blocks.insert(s.logical);
  out << "  subgraph overview[\"Logical builder scopes - " << logical_blocks.size() << " logical blocks; "
      << std::ranges::count_if(scopes,[](const auto& s){return s.logical >= 0;}) << " scope instances\"]\n";
  uint32_t previous = UINT32_MAX, first_scope = UINT32_MAX;
  for (uint32_t s = 0; s < scopes.size(); ++s) if (counts[s]) {
    if (first_scope == UINT32_MAX) first_scope = s;
    out << "    s" << s << "[\"" << mermaid_escape(scopes[s].label) << "<br/>" << counts[s]
        << " dispatches; max GRF=" << (registers[s] ? std::to_string(registers[s]) : "unavailable")
        << (analytics && analytics->available ? timing_label(analytics->scopes[s]) : "") << "\"]\n";
    if (analytics && analytics->available) timing_color(out,"s"+std::to_string(s),analytics->scopes[s],analytics->heat.block);
    if (previous != UINT32_MAX) out << "    s" << previous << " -.-> s" << s << '\n';
    previous = s;
  }
  if (first_scope != UINT32_MAX && !commands.empty() && commands.front().is_barrier)
    out << "    entry{{\"" << barrier_label(commands.front(),0) << "\"}}:::sync\n"
        << "    entry -.-> s" << first_scope << '\n';
  if (previous != UINT32_MAX && !commands.empty() && commands.back().is_barrier)
    out << "    exit{{\"" << barrier_label(commands.back(),uint32_t(commands.size()-1)) << "\"}}:::sync\n"
        << "    s" << previous << " -.-> exit\n";
  out << "  end\n";
  std::set<uint32_t> highlighted;
  for (const auto& c : candidates) { highlighted.insert(c.producer); highlighted.insert(c.consumer); }
  std::set<std::tuple<std::string,std::string,std::string,std::string>> unique;
  out << "  subgraph proposals[\"Potential fusion pairs - adjacent RAW, both GRF &lt;= " << options.fusion_register_limit << " (candidate, not a cost diagnosis)\"]\n";
  uint32_t rank = 0;
  for (auto c : candidates) {
    const auto& a = dispatches[c.producer];
    const auto& b = dispatches[c.consumer];
    if (!unique.emplace(a.name,a.shader,b.name,b.shader).second) continue;
    highlighted.insert(c.producer); highlighted.insert(c.consumer);
    out << "    f" << rank++ << "[\"" << mermaid_escape(scopes[a.scope].label) << "<br/>D" << c.producer
        << ' ' << mermaid_escape(a.name) << " -> D" << c.consumer << ' ' << mermaid_escape(b.name)
        << "<br/>GRF " << a.registers << " + " << b.registers << "; barrier cmd " << c.barrier_command
        << "\"]:::fusion\n";
    if (rank == 5) break;
  }
  if (!rank) out << "    no_fusion[\"No qualifying fusion pairs\"]\n";
  out << "  end\n";
  if (analytics) analytics_extras(out,*this,*analytics);
  for (uint32_t view = 0; view < details.size(); ++view) {
    const uint32_t scope = details[view];
    const std::string prefix = "v" + std::to_string(view) + '_';
    std::set<uint32_t> chosen, events;
    for (uint32_t i = 0; i < commands.size(); ++i)
      if (!commands[i].is_barrier && dispatches[commands[i].dispatch].scope == scope) {
        chosen.insert(commands[i].dispatch); events.insert(i);
        if (i && commands[i-1].is_barrier) events.insert(i-1);
        if (i+1 < commands.size() && commands[i+1].is_barrier) events.insert(i+1);
      }
    if (chosen.empty()) continue;
    for (const auto& d : deps)
      if (chosen.contains(d.consumer) && d.hazard == BufferHazard::raw && d.barrier_command != no_barrier)
        events.insert(d.barrier_command);
    out << "  subgraph " << prefix << "detail[\"" << mermaid_escape(scopes[scope].label) << " - recorded detail\"]\n";
    std::string prev;
    for (auto i : events) {
      const auto& c = commands[i];
      const auto id = prefix + (c.is_barrier ? "b"+std::to_string(i) : "d"+std::to_string(c.dispatch));
      if (c.is_barrier) {
        out << "    " << id << "{{\"" << barrier_label(c,i) << gap_label(analytics,i) << "\"}}:::sync\n";
      } else {
        const auto& d = dispatches[c.dispatch];
        out << "    " << id << "[\"cmd " << i << " D" << c.dispatch << ' ' << mermaid_escape(d.name)
            << "<br/>" << mermaid_escape(d.shader) << "<br/>";
        if (d.source_registration) out << "chunk=" << d.submission << " source D" << *d.source_registration << "<br/>";
        out << geometry_label(d,analytics && analytics->available ? &analytics->dispatches[c.dispatch] : nullptr,options)
            << "<br/>SSBO writes:";
        for (const auto& b : d.buffers) if (b.writes) out << " B" << b.buffer << "@b" << b.binding;
        out << "\"]" << (highlighted.contains(c.dispatch) ? ":::fusion" : "") << '\n';
      }
      if (!c.is_barrier && analytics && analytics->available)
        timing_color(out,id,analytics->dispatches[c.dispatch].timing,analytics->heat.dispatch);
      if (!prev.empty()) out << "    " << prev << " -.-> " << id << '\n';
      prev = id;
    }
    std::map<std::pair<std::string,std::string>,std::set<uint32_t>> edges;
    std::set<std::pair<uint32_t,uint32_t>> externals;
    for (const auto& d : deps) if (chosen.contains(d.consumer) && d.hazard == BufferHazard::raw) {
      std::string from = prefix + "d" + std::to_string(d.producer);
      if (!chosen.contains(d.producer)) {
        from = prefix + "in" + std::to_string(d.buffer) + "d" + std::to_string(d.producer);
        if (externals.emplace(d.buffer,d.producer).second)
          out << "    " << from << "[\"B" << d.buffer << " from D" << d.producer
              << "<br/>" << mermaid_escape(scopes[dispatches[d.producer].scope].label) << "\"]:::external\n";
      }
      const auto to = prefix + "d" + std::to_string(d.consumer);
      if (d.barrier_command == no_barrier) edges[{from,to}].insert(d.buffer);
      else {
        const auto b = prefix + "b" + std::to_string(d.barrier_command);
        edges[{from,b}].insert(d.buffer); edges[{b,to}].insert(d.buffer);
      }
    }
    for (const auto& [ends,buffers] : edges) {
      out << "    " << ends.first << " -->|\"SSBO ";
      bool comma = false;
      for (auto b : buffers) { if (comma) out << ','; out << 'B' << b; comma = true; }
      out << "\"| " << ends.second << '\n';
    }
    out << "  end\n";
  }
  return out.str();
}
}

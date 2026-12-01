#include "model_graph_capture.hpp"
#include "dispatch_traffic.hpp"
#include <algorithm>
#include <cmath>

namespace zero {
Result<CapturedGraph> capture_model_profile(const ModelProfile& profile, std::string_view workload,
                                           double wall_ms, uint32_t completed_tokens) {
  if (profile.submissions.empty() || workload.empty()) return failure("profile has no complete submissions or workload identity");
  CapturedGraph result;
  auto& graph = result.graph; auto& sample = result.sample;
  sample.workload_id = workload; sample.wall_ms = wall_ms; sample.completed_tokens = completed_tokens;
  size_t covered = 0; uint64_t buffer_base = 0;
  double gpu_sum = 0;
  for (uint32_t index = 0; index < profile.submissions.size(); ++index) {
    const auto& submission = profile.submissions[index];
    if (!submission.graph || submission.first_entry != covered || covered > profile.entries.size() ||
        submission.entry_count > profile.entries.size()-covered || !submission.active_tokens)
      return failure("profile submission coverage is incomplete");
    const auto& source = *submission.graph;
    ZERO_CHECK(source.dependencies());
    if (graph.dispatches.size()+source.dispatches.size() > UINT32_MAX || graph.scopes.size()+source.scopes.size() > UINT32_MAX)
      return failure("captured graph exceeds registration limits");
    const auto dispatch_base = uint32_t(graph.dispatches.size()), scope_base = uint32_t(graph.scopes.size());
    uint32_t max_buffer = 0;
    for (auto scope : source.scopes) {
      if (profile.submissions.size() > 1) scope.label = "chunk "+std::to_string(index)+" active="+
          std::to_string(submission.active_tokens)+" context="+std::to_string(submission.context_begin)+" / "+scope.label;
      graph.scopes.push_back(std::move(scope));
    }
    for (auto d : source.dispatches) {
      d.scope += scope_base; d.submission = index;
      if (profile.submissions.size() > 1) d.source_registration = uint32_t(graph.dispatches.size())-dispatch_base;
      max_buffer = std::max(max_buffer,d.indirect_buffer);
      for (auto& use : d.buffers) {
        max_buffer = std::max(max_buffer,use.buffer);
        if (uint64_t(use.buffer)+buffer_base > UINT32_MAX) return failure("capture buffer identity overflow");
        use.buffer += uint32_t(buffer_base);
      }
      if (d.indirect_buffer) {
        if (uint64_t(d.indirect_buffer)+buffer_base > UINT32_MAX) return failure("capture argument identity overflow");
        d.indirect_buffer += uint32_t(buffer_base);
      }
      graph.dispatches.push_back(std::move(d));
    }
    for (auto command : source.commands) {
      if (!command.is_barrier) command.dispatch += dispatch_base;
      graph.commands.push_back(std::move(command));
    }
    buffer_base += max_buffer;
    // This is a virtual workload composition; replaying a graph does not free
    // its activation capacity again. Do not sum allocation-release counters.
    for (const auto& entry : std::span(profile.entries).subspan(covered,submission.entry_count)) {
      if (entry.dispatch >= source.dispatches.size() || entry.name != source.dispatches[entry.dispatch].name)
        return failure("profile entry does not match its registration");
      ZERO_ASSIGN(traffic,modeled_tensor_traffic(source.dispatches[entry.dispatch],
          {submission.active_tokens,submission.context_begin}));
      sample.entries.push_back({entry.dispatch+dispatch_base,index,entry.start_ms*1000,entry.gpu_ms*1000,
                                entry.runtime_grid,std::move(traffic),entry.cache_counters});
    }
    sample.gpu_pass_us.push_back(submission.gpu_ms*1000);
    sample.timestamp_resolution_us = std::max(sample.timestamp_resolution_us,submission.timestamp_resolution_us);
    gpu_sum += submission.gpu_ms; covered += submission.entry_count;
  }
  if (covered != profile.entries.size() || !std::isfinite(profile.total_ms) || std::abs(gpu_sum-profile.total_ms) > 1e-6)
    return failure("profile total does not cover every submission");
  ZERO_ASSIGN(identity,graph_identity(graph)); sample.graph_id = identity;
  return result;
}
}

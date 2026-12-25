#pragma once
#include "core/experts.hpp"

namespace zero {
inline std::string_view expert_cache_flag(std::string_view flag) {
  return flag=="--experts-cache-max-slots"?"--expert-cache-max-slots":flag;
}

inline bool is_expert_cache_flag(std::string_view flag) {
  return flag=="--expert-cache-unpacked-path" || expert_cache_flag(flag)=="--expert-cache-max-slots" || flag=="--expert-cache-idle-timeout" ||
         flag=="--expert-cache-idle-core" || flag=="--expert-cache-core-idle-timeout" ||
         flag=="--expert-cache-memory-reserve-mib" || flag=="--expert-cache-read-threads";
}

// Model and benchmark options share the same units and validation.
[[nodiscard]] Status set_expert_cache_option(auto& options,std::string_view flag,std::string_view value) {
  if (flag=="--expert-cache-unpacked-path") {
    if (value.empty()) return failure("--expert-cache-unpacked-path needs a directory");
    if (!options.expert_cache_unpacked_path.empty()) return failure("duplicate --expert-cache-unpacked-path");
    options.expert_cache_unpacked_path=value;
    return {};
  }
  ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
  if (expert_cache_flag(flag)=="--expert-cache-max-slots") {
    if (n>256) return failure("--expert-cache-max-slots must be from 0 to 256 slots per layer");
    options.max_expert_cache=n;
  } else if (flag=="--expert-cache-idle-timeout") options.eviction_idle_seconds=n;
  else if (flag=="--expert-cache-idle-core") {
    if (n>256) return failure("--expert-cache-idle-core must be from 0 to 256 slots per layer");
    options.idle_core_slots=n;
  } else if (flag=="--expert-cache-core-idle-timeout") options.core_idle_seconds=n;
  else if (flag=="--expert-cache-memory-reserve-mib") options.expert_cache_memory_reserve_mib=n;
  else if (flag=="--expert-cache-read-threads") {
    ZERO_CHECK(check_expert_read_threads(n));
    options.expert_cache_read_threads=n;
  } else return failure("unknown expert cache option: "+std::string(flag));
  return {};
}
}

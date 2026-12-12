#include "core/kv_cache_type.hpp"

#include <string>

namespace zero {
bool is_kv_cache_type_flag(std::string_view flag) {
  return flag=="-ctk" || flag=="--cache-type-k" || flag=="-ctv" || flag=="--cache-type-v";
}
Status KvCacheTypes::set(std::string_view flag, std::string_view value) {
  if (!is_kv_cache_type_flag(flag)) return failure("not a KV cache type option: "+std::string(flag));
  auto& slot=flag.ends_with('k')?keys:values;
  if (slot) return failure(std::string(flag)+" given twice");
  if (value=="f32") slot=KvCacheType::f32;
  else if (value=="nvfp4") slot=KvCacheType::nvfp4;
  else return failure(std::string(flag)+" is f32 or nvfp4, not \""+std::string(value)+"\"",ErrorCode::unsupported);
  return {};
}
Result<KvCacheType> KvCacheTypes::both() const {
  const KvCacheType k=keys.value_or(KvCacheType::f32), v=values.value_or(KvCacheType::f32);
  if (k!=v) return failure("the KV cache holds keys and values in one format: give -ctk and -ctv the same type",
      ErrorCode::unsupported);
  return k;
}
}

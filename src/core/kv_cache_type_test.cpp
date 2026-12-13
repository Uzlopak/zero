#include "core/kv_cache_type.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  test_require(test_value(KvCacheTypes{}.both())==KvCacheType::f32,"f32 by default");
  KvCacheTypes nvfp4;
  test_require(bool(nvfp4.set("-ctk","nvfp4")) && bool(nvfp4.set("--cache-type-v","nvfp4")),"set nvfp4");
  test_require(test_value(nvfp4.both())==KvCacheType::nvfp4,"nvfp4 keys and values");
  KvCacheTypes f32;
  test_require(bool(f32.set("--cache-type-k","f32")) && bool(f32.set("-ctv","f32")),"set f32");
  test_require(test_value(f32.both())==KvCacheType::f32,"f32 keys and values");
  // One cache holds both, in one format: a lone or mismatched type is refused rather than widened.
  KvCacheTypes keys_only;
  test_require(bool(keys_only.set("-ctk","nvfp4")) && !keys_only.both(),"accepted NVFP4 keys over FP32 values");
  KvCacheTypes values_only;
  test_require(bool(values_only.set("-ctv","nvfp4")) && !values_only.both(),"accepted NVFP4 values under FP32 keys");
  KvCacheTypes lone_f32;
  test_require(bool(lone_f32.set("-ctk","f32")) && test_value(lone_f32.both())==KvCacheType::f32,"the default, named once");
  KvCacheTypes mixed;
  test_require(bool(mixed.set("-ctk","f32")) && bool(mixed.set("-ctv","nvfp4")) && !mixed.both(),"accepted mixed types");
  KvCacheTypes other;
  test_require(!other.set("-ctk","f16") && !other.set("-ctv","q8_0") && !other.set("-ctk",""),"accepted f16, q8_0 or nothing");
  KvCacheTypes twice;
  test_require(bool(twice.set("-ctk","nvfp4")) && !twice.set("--cache-type-k","nvfp4"),"accepted the keys' type twice");
  test_require(!KvCacheTypes{}.set("--cache-type","nvfp4"),"accepted an unknown flag");
  test_require(is_kv_cache_type_flag("-ctk") && is_kv_cache_type_flag("--cache-type-v") &&
      !is_kv_cache_type_flag("-c"),"flag names");
}

// What the drafter's config.json reader takes and refuses. No checkpoint needed.
#include "dflash2/model.hpp"
#include "core/test_support.hpp"

#include <filesystem>
#include <fstream>
#include <unistd.h>

int main() {
  using namespace zero;
  namespace fs=std::filesystem;
  const fs::path directory=fs::temp_directory_path()/("zero_dflash2_config_"+std::to_string(::getpid()));
  fs::create_directories(directory);
  const std::string path=(directory/"config.json").string();
  // `top` and `inner` are the members of the config and of its dflash_config.
  const auto read=[&](const std::string& top, const std::string& inner="") {
    std::ofstream(path,std::ios::trunc)<<'{'<<top<<(top.empty()?"":",")<<"\"dflash_config\":{"<<inner<<"}}";
    Dflash2Config config;
    const Status status=dflash2_read_config(path,config);
    return status?Result<Dflash2Config>(config):Result<Dflash2Config>(std::unexpected(status.error()));
  };
  const auto set=test_value(read("\"hidden_size\":512,\"num_hidden_layers\":2,\"rms_norm_eps\":1e-5,"
      "\"layer_types\":[\"sliding_attention\",\"sliding_attention\"]","\"target_layer_ids\":[7,3]"));
  test_require(set.hidden==512 && set.layers==2 && set.epsilon==1e-5f && set.targets==std::vector<uint32_t>{7,3},
               "the config was not read");
  test_require(bool(read("\"layer_types\":null","\"target_layer_ids\":null")),"null lists keep the defaults");

  // Values that only look usable: an epsilon that is zero or infinite in FP32.
  for (const char* eps:{"1e-60","1e60","-1"})
    test_require(!read(std::string("\"rms_norm_eps\":")+eps),std::string("accepted rms_norm_eps ")+eps);
  // Lists of the wrong kind or content.
  test_require(!read("\"layer_types\":\"sliding_attention\""),"accepted layer_types that is no list");
  test_require(!read("\"num_hidden_layers\":2,\"layer_types\":[\"sliding_attention\"]"),"accepted a short layer_types");
  for (const char* ids:{"5","[]","[3,3]","[\"3\"]"})
    test_require(!read("",std::string("\"target_layer_ids\":")+ids),std::string("accepted target_layer_ids ")+ids);
  // Only the attention input is tapped, which is also what a drafter that does not name its tap was trained on.
  for (const char* tap:{"\"feature_tap_mode\":\"attn_mix\"","\"feature_tap_mode\":null"})
    test_require(bool(read("",tap)),std::string("refused ")+tap);
  for (const char* tap:{"\"hc_mean\"","\"ATTN_MIX\"","\"\"","1","[\"attn_mix\"]"})
    test_require(!read("",std::string("\"feature_tap_mode\":")+tap),std::string("accepted feature_tap_mode ")+tap);

  // No file keeps the defaults; one that is there but cannot be read is an error.
  Dflash2Config defaults;
  test_ok(dflash2_read_config((directory/"absent.json").string(),defaults));
  test_require(defaults.hidden==2048,"a missing config changed the defaults");
  test_require(!dflash2_read_config(directory.string(),defaults),"a directory was read as a config");
  if (::geteuid()!=0) {
    fs::permissions(path,fs::perms::none);
    test_require(!dflash2_read_config(path,defaults),"an unreadable config was ignored");
  }
  fs::remove_all(directory);
  return 0;
}

// The register count a zebin records per kernel. Needs no GPU.
#include "ze/zebin_info.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  const std::string binary=std::string("\x7f""ELF\0junk",9)+
      "---\nversion:         '1.73'\nkernels:\n"
      "  - name:            add_more\n    execution_env:\n      grf_count:       256\n"
      "  - name:            add\n    execution_env:\n      grf_count:       128\n"
      "    payload_arguments:\n      - arg_type:        global_id_offset\n"
      "  - name:            bare\n    execution_env:\n      simd_size:       8\n"
      "  - name:            broken\n    execution_env:\n      grf_count:       many\n...\n";
  test_require(zebin_grf_count(binary,"add")==128,"add has 128 registers");
  test_require(zebin_grf_count(binary,"add_more")==256,"add_more has 256 registers");
  test_require(zebin_grf_count(binary,"bare")==0,"a kernel without a count must not take the next one's");
  test_require(zebin_grf_count(binary,"broken")==0,"an unreadable count is unknown");
  test_require(zebin_grf_count(binary,"missing")==0,"an absent kernel is unknown");
  test_require(zebin_grf_count("","add")==0,"an empty binary is unknown");
}

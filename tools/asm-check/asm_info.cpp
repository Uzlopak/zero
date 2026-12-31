#include "asm_info.hpp"
#include <algorithm>
#include <string>
#include <vector>

namespace zero {
namespace {
std::string_view trim(std::string_view s) {
  while (!s.empty() && (s.front()==' ' || s.front()=='\r')) s.remove_prefix(1);
  while (!s.empty() && (s.back()==' ' || s.back()=='\r')) s.remove_suffix(1);
  return s;
}
}

Result<AsmInfo> parse_ze_info(std::string_view yaml, std::string_view kernel) {
  AsmInfo info;
  bool inside=false, found=false, listing=false;
  std::optional<uint32_t> simd;
  std::vector<uint32_t> group;
  // The keys of the current entry of an argument list: one that comes twice means an entry lost its `- arg_type:` line.
  bool arguments=false;
  std::vector<std::string_view> keys;
  // The entry's own type, offset and size, for the pointers that arrive in the inline data.
  std::string_view type;
  std::optional<uint32_t> offset, length;
  bool inline_data=false;
  while (!yaml.empty()) {
    const size_t end=std::min(yaml.find('\n'),yaml.size());
    const auto line=yaml.substr(0,end);
    yaml.remove_prefix(std::min(end+1,yaml.size()));
    // Kernels are the list entries two spaces in.
    if (line.starts_with("  - name:")) {
      inside=trim(line.substr(9))==kernel;
      found=found || inside;
      continue;
    }
    if (!inside) continue;
    const auto text=trim(line);
    const size_t colon=text.find(':');
    const auto key=text.substr(0,colon), value=colon==text.npos ? std::string_view{} : trim(text.substr(colon+1));
    if (listing && text.starts_with("- ")) {
      ZERO_ASSIGN(size,parse_number<uint32_t>(trim(text.substr(2)),"work group size"));
      group.push_back(size);
      continue;
    }
    listing=false;
    if (arguments && line.starts_with("      - ")) keys={"arg_type"};
    else if (arguments && line.starts_with("        ")) {
      if (keys.empty() || std::ranges::contains(keys,key))
        return failure(".ze_info: an argument of "+std::string(kernel)+" has `"+std::string(key)+
            "` without a `- arg_type:` line of its own");
      keys.push_back(key);
    } else {
      arguments=text=="payload_arguments:" || text=="per_thread_payload_arguments:";
      keys.clear();
    }
    if (arguments && key=="- arg_type") { type=value; offset.reset(); length.reset(); }
    else if (arguments && type=="arg_bypointer" && (key=="offset" || key=="size")) {
      ZERO_ASSIGN(number,parse_number<uint32_t>(value,"an argument's offset or size"));
      (key=="offset" ? offset : length)=number;
      // A 64-bit pointer. Of 4 bytes it is a surface offset or the size of local memory.
      if (offset && length==8u && *offset<=32-8) info.inline_pointers|=0xFFu<<*offset;
    }
    if (key=="inline_data_payload_size") inline_data=value!="0";
    if (key=="simd_size") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"simd_size")); simd=number; }
    else if (key=="require_disable_eufusion") info.eufusion_off=value=="true";
    else if (key=="offset_to_skip_per_thread_data_load") {
      ZERO_ASSIGN(number,parse_number<uint32_t>(value,"offset_to_skip_per_thread_data_load"));
      if (number) info.second_entry=number;
    }
    else if (key=="barrier_count") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"barrier_count")); info.barriers=number; }
    else if (key=="per_thread_payload_arguments") info.local_ids=true;
    else if (key=="- arg_type" && value=="printf_buffer") info.printf=true;
    else if (key=="addrmode" && value=="slm") info.slm_argument=true;
    else if (key=="grf_count") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"grf_count")); info.grf=number; }
    else if (key=="slm_size") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"slm_size")); info.slm=number; }
    else if (key=="spill_size") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"spill_size")); info.spill=number; }
    else if (key=="private_size") { ZERO_ASSIGN(number,parse_number<uint32_t>(value,"private_size")); info.private_size=number; }
    else if (key=="reqd_work_group_size") {
      listing=value.empty();
      for (auto rest=value.starts_with('[') && value.ends_with(']') ? value.substr(1,value.size()-2) : value;!rest.empty();) {
        const size_t comma=std::min(rest.find(','),rest.size());
        ZERO_ASSIGN(size,parse_number<uint32_t>(trim(rest.substr(0,comma)),"work group size"));
        group.push_back(size);
        rest.remove_prefix(std::min(comma+1,rest.size()));
      }
    }
  }
  const std::string name(kernel);
  if (!found) return failure(".ze_info has no kernel "+name);
  if (!simd || !*simd) return failure(".ze_info has no simd_size for "+name);
  info.simd=*simd;
  if (!inline_data) info.inline_pointers=0;
  if (!group.empty()) {
    if (group.size()!=3) return failure(".ze_info: reqd_work_group_size of "+name+" has not three sizes");
    info.group={group[0],group[1],group[2]};
  }
  return info;
}
}

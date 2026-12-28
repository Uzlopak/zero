// What `attn_qsa_dual_nvfp4` computes: `attn_qsa_nvfp4` (its reference says what) over one key and value store held in two
// parts, the shared prefix (positions below `boundary`) and the private tail (position p at p - `boundary`). A token's
// list is cut to min(`width` - 1, `valid`) positions, and each position to `valid` - 1.
#include "studio/reference.hpp"
#include <algorithm>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_attn_qsa_nvfp4(const StudioCase&, const StudioBytes&);

namespace {
constexpr size_t row_bytes=144;

uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}
void set_word(std::vector<char>& bytes, size_t index, uint32_t value) { std::memcpy(bytes.data()+index*4,&value,4); }
}

Result<std::vector<char>> studio_reference_attn_qsa_dual_nvfp4(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=11)
    return failure("studio: attn_qsa_dual_nvfp4 takes q, partials, keys, values, tail_keys, tail_values, boundary, valid, "
                   "cells, width, kv_heads");
  const auto keys=inputs.find(args[2]), values=inputs.find(args[3]), tail_keys=inputs.find(args[4]),
             tail_values=inputs.find(args[5]), cells=inputs.find(args[8]);
  if (keys==inputs.end() || values==inputs.end() || tail_keys==inputs.end() || tail_values==inputs.end() || cells==inputs.end())
    return failure("studio: attn_qsa_dual_nvfp4 needs keys, values, tail_keys, tail_values and cells as inputs");
  ZERO_ASSIGN(boundary,parse_number<uint32_t>(args[6],"boundary"));
  ZERO_ASSIGN(valid,parse_number<uint32_t>(args[7],"valid"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[9],"width"));
  ZERO_ASSIGN(kv,parse_number<uint32_t>(args[10],"kv_heads"));
  const size_t prefix=size_t(boundary)*kv*row_bytes;
  if (valid==0 || width<2 || prefix>keys->second.size() || prefix>values->second.size() ||
      tail_keys->second.size()!=tail_values->second.size())
    return failure("studio: attn_qsa_dual_nvfp4 boundary, valid or width do not fit the buffers");

  StudioBytes joined=inputs;
  for (const auto& [name,tail]:{std::pair{args[2],tail_keys},std::pair{args[3],tail_values}}) {
    auto& store=joined[name];
    store.resize(prefix);
    store.insert(store.end(),tail->second.begin(),tail->second.end());
  }
  auto& lists=joined[args[8]];
  const uint32_t tokens=spec.stages.front().launch.grid[1];
  if (lists.size()<size_t(tokens)*width*4) return failure("studio: attn_qsa_dual_nvfp4 cells are too short");
  for (uint32_t t=0;t<tokens;++t) {
    const size_t row=size_t(t)*width;
    const uint32_t count=std::min({word_at(lists,row),width-1,valid});
    set_word(lists,row,count);
    for (uint32_t i=0;i<count;++i) set_word(lists,row+1+i,std::min(word_at(lists,row+1+i),valid-1));
  }

  StudioCase one=spec;
  one.stages.front().args={args[0],args[1],args[2],args[3],args[8],args[9],args[10]};
  return studio_reference_attn_qsa_nvfp4(one,joined);
}
}

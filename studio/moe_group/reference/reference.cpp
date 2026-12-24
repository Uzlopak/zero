// What `moe_group` computes: routes holds, per token, `used` expert indices then `used` weights, each
// token naming an expert at most once. For every expert e < experts (group size): counts[e] is how many
// tokens chose it, order[e * capacity + i] is the i-th choice as token * used + slot, in token order, and
// starts[e] is the total of the counts rounded up to 8 over the experts before e. Indices >= experts are
// skipped. Bytes past those entries stay zero.
#include "studio/reference.hpp"
#include <cstring>
#include <map>

namespace zero {
namespace {
void put(std::vector<char>& out, size_t word, uint32_t value) { std::memcpy(out.data()+word*4,&value,4); }
size_t bytes_of(const StudioCase& spec, const std::string& id) {
  for (const auto& buffer:spec.buffers) if (buffer.name==id) return buffer.bytes;
  return 0;
}
}

Result<std::vector<char>> studio_reference_moe_group(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& stage=spec.stages.front();
  const auto& args=stage.args;
  if (args.size()!=7 || spec.outputs.size()!=3 || spec.outputs[0]!=args[1] || spec.outputs[1]!=args[2] || spec.outputs[2]!=args[3])
    return failure("studio: moe_group takes routes, counts, order, starts, tokens, used, capacity and outputs counts, order, starts");
  const auto live=inputs.find(args[4]);
  if (live==inputs.end() || live->second.size()<4) return failure("studio: moe_group reads the number of tokens from a buffer");
  uint32_t tokens;
  std::memcpy(&tokens,live->second.data(),4);
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[5],"used"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[6],"capacity"));
  const uint32_t experts=stage.launch.group[0];
  if (spec.elements!=tokens || used==0 || used>16 || experts==0 || capacity<tokens)
    return failure("studio: moe_group needs elements = tokens, 1 to 16 slots, and capacity >= tokens");
  const auto routes=inputs.find(args[0]);
  if (routes==inputs.end() || routes->second.size()<size_t(tokens)*2*used*4)
    return failure("studio: moe_group needs routes for every token");
  const size_t counts_bytes=bytes_of(spec,args[1]), order_bytes=bytes_of(spec,args[2]), starts_bytes=bytes_of(spec,args[3]);
  if (counts_bytes<size_t(experts)*4 || starts_bytes<size_t(experts)*4 || order_bytes<size_t(experts)*capacity*4)
    return failure("studio: moe_group output buffers are too small");

  // lists[e]: the choices of expert e, token * used + slot, in token order.
  std::vector<std::vector<uint32_t>> lists(experts);
  for (uint32_t t=0;t<tokens;++t)
    for (uint32_t s=0;s<used;++s) {
      uint32_t e;
      std::memcpy(&e,routes->second.data()+(size_t(t)*2*used+s)*4,4);
      if (e>=experts) continue;
      if (!lists[e].empty() && lists[e].back()/used==t) return failure("studio: moe_group needs distinct experts per token");
      lists[e].push_back(t*used+s);
    }

  std::vector<char> counts(counts_bytes,0), order(order_bytes,0), starts(starts_bytes,0);
  uint32_t before=0;
  for (uint32_t e=0;e<experts;++e) {
    if (lists[e].size()>capacity) return failure("studio: moe_group has more choices for an expert than capacity");
    put(counts,e,uint32_t(lists[e].size()));
    for (size_t i=0;i<lists[e].size();++i) put(order,size_t(e)*capacity+i,lists[e][i]);
    put(starts,e,before);
    before+=uint32_t((lists[e].size()+7)/8*8);
  }

  const std::map<std::string,std::vector<char>*> written{{args[1],&counts},{args[2],&order},{args[3],&starts}};
  std::vector<char> out;
  for (const auto& id:spec.outputs) out.insert(out.end(),written.at(id)->begin(),written.at(id)->end());
  return out;
}
}

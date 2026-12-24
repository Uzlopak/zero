// `dense_q5k_gdn_verify` computes what `dense_q5k_m8` does, from weights with eight rows interleaved (qwen4_ze_interleave_q5k):
// put the rows back in order and take that reference.
#include "studio/q5k_rows.hpp"
#include "studio/reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference_dense_q5k_m8(const StudioCase& spec, const StudioBytes& inputs);

Result<std::vector<char>> studio_reference_dense_q5k_gdn_verify(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8) return failure("studio: dense_q5k_gdn_verify takes x, weights, y, z, k, n, split, m");
  const auto w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  const uint32_t all=(n+7)/8*8;  // the last tile is stored whole
  if (w==inputs.end() || !k || k%256 || !n || w->second.size()<size_t(all)*(k/256)*176)
    return failure("studio: dense_q5k_gdn_verify needs whole blocks and a full last tile of eight rows");
  StudioBytes rows=inputs;
  rows.insert_or_assign(args[1],studio_q5k_rows({w->second.data(),w->second.size()},all,k/256));
  return studio_reference_dense_q5k_m8(spec,rows);
}
}

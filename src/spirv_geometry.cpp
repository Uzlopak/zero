#include "spirv_geometry.hpp"
#include <spirv/unified1/spirv.hpp>
#include <map>
#include <cstring>

namespace zero {
Result<std::optional<std::array<uint32_t,3>>> spirv_workgroup_size(
    std::span<const uint32_t> code, std::span<const std::pair<uint32_t,uint32_t>> specialization) {
  if (code.size() < 5 || code[0] != spv::MagicNumber) return failure("invalid SPIR-V geometry header");
  std::map<uint32_t,uint32_t> constants, spec_ids;
  std::map<uint32_t,std::array<uint32_t,3>> composites;
  std::optional<std::array<uint32_t,3>> literal, ids;
  uint32_t entry = 0, builtin = 0;
  // EntryPoint may precede constants and decorations; resolve after the scan.
  for (size_t i = 5; i < code.size();) {
    const uint32_t length = code[i] >> 16, op = code[i] & 65535;
    if (!length || length > code.size()-i) return failure("truncated SPIR-V geometry instruction");
    const auto w = code.subspan(i,length);
    if (op == spv::OpEntryPoint && length >= 4 && w[1] == spv::ExecutionModelGLCompute) {
      const auto* name = reinterpret_cast<const char*>(w.data()+3);
      const size_t bytes = (length-3)*sizeof(uint32_t);
      const auto* end = static_cast<const char*>(std::memchr(name,0,bytes));
      if (!end) return failure("unterminated SPIR-V entry point");
      if (std::string_view(name,size_t(end-name)) == "main") entry = w[2];
    } else if (op == spv::OpExecutionMode && length >= 6 && w[1] == entry && w[2] == spv::ExecutionModeLocalSize)
      literal = {{w[3],w[4],w[5]}};
    else if (op == spv::OpExecutionModeId && length >= 6 && w[1] == entry && w[2] == spv::ExecutionModeLocalSizeId)
      ids = {{w[3],w[4],w[5]}};
    else if (op == spv::OpDecorate && length >= 4) {
      if (w[2] == spv::DecorationSpecId) spec_ids[w[1]] = w[3];
      if (w[2] == spv::DecorationBuiltIn && w[3] == spv::BuiltInWorkgroupSize) builtin = w[1];
    } else if ((op == spv::OpConstant || op == spv::OpSpecConstant) && length == 4)
      constants[w[2]] = w[3];
    else if ((op == spv::OpConstantComposite || op == spv::OpSpecConstantComposite) && length == 6)
      composites[w[2]] = {w[3],w[4],w[5]};
    i += length;
  }
  if (!entry) return failure("SPIR-V has no main compute entry point");
  for (auto [id,spec_id] : spec_ids)
    for (auto [key,value] : specialization) if (key == spec_id) constants[id] = value;
  if (const auto found = composites.find(builtin); builtin && found != composites.end()) ids = found->second;
  if (ids) {
    std::array<uint32_t,3> resolved{};
    for (size_t i = 0; i < 3; ++i) {
      const auto c = constants.find((*ids)[i]);
      if (c == constants.end()) return std::optional<std::array<uint32_t,3>>{};
      resolved[i] = c->second;
    }
    literal = resolved;
  }
  if (literal) for (auto n : *literal) if (!n) return failure("zero SPIR-V workgroup dimension");
  return literal;
}
}

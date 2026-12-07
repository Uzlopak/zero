#include "qwen4_engram.hpp"

#include <utility>

namespace zero {
Result<Qwen4Engram> Qwen4Engram::open(const std::string& path, const Qwen4Config& c) {
  ZERO_ASSIGN(file,GgufFile::open(path));
  for (const auto& tensor:file.tensors()) {
    if (tensor.name!="per_layer_token_embd.weight") continue;
    if (tensor.type!=GgufType::Q8_0)
      return failure("--ple: the engram table must be Q8_0",ErrorCode::unsupported);
    if (tensor.shape.size()!=2 || tensor.shape[0]!=c.ple.width || tensor.shape[1]<c.ple.rows())
      return failure("--ple: the engram table does not match the model",ErrorCode::validation);
    Qwen4Engram engram;
    engram.rows_=tensor.shape[1];
    engram.byte_offset_=tensor.byte_offset;
    engram.row_bytes_=c.ple.width/32*34;
    engram.file_=std::move(file);
    return engram;
  }
  return failure("--ple: no per_layer_token_embd.weight in "+path,ErrorCode::validation);
}
}

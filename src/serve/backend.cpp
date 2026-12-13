#include "serve/backend.hpp"
#include "serve/backend_files.hpp"
#include "serve/backend_qwen4.hpp"

#include "format/gguf.hpp"
#include "text/tokenizer.hpp"

namespace zero::serve {
Result<ServeEngine> load_engine(const BackendOptions& options) {
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  auto files = std::make_shared<Files>(std::move(file));
  // The architecture first: a model that cannot run is refused before its vocabulary is read.
  const auto& meta = files->file.metadata();
  const auto found = meta.find("general.architecture");
  if (found == meta.end() || found->second.type != 8)   // 8: a GGUF string
    return failure("the GGUF names no model architecture", ErrorCode::unsupported);
  const std::string_view architecture = found->second.text;
  if (architecture != "qwen4exp")
    return failure("unsupported model architecture: " + std::string(architecture), ErrorCode::unsupported);
  ZERO_ASSIGN(tokenizer, Tokenizer::create(files->file));
  files->tokenizer.emplace(std::move(tokenizer));
  return load_qwen4(options, std::move(files));
}
}

#include "serve/serve_backend.hpp"
#include "serve/serve_backend_files.hpp"
#include "serve/serve_backend_qwen4.hpp"

#include "format/gguf.hpp"
#include "text/tokenizer.hpp"

namespace zero::serve {
Result<ServeEngine> load_engine(const BackendOptions& options) {
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  auto files = std::make_shared<Files>(std::move(file));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(files->file));
  files->tokenizer.emplace(std::move(tokenizer));
  const auto& meta = files->file.metadata();
  const auto found = meta.find("general.architecture");
  const std::string_view architecture = found == meta.end() ? std::string_view{} : found->second.text;
  if (architecture == "qwen4exp") return load_qwen4(options, std::move(files));
  return failure("unsupported model architecture: " + std::string(architecture), ErrorCode::unsupported);
}
}

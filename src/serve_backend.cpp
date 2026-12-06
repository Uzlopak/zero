#include "draft_length.hpp"
#include "serve_backend.hpp"

#include "gguf.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "model_sampler.hpp"
#include "qwen35_gpu.hpp"
#include "qwen35_ze.hpp"
#include "tokenizer.hpp"

#include <algorithm>

namespace zero::serve {
namespace {
constexpr uint32_t qwen_default_context = 8192;

// Keeps the mapping alive for the tokenizer, template and model that borrow it.
struct Files {
  GgufFile file;
  std::optional<Tokenizer> tokenizer{};
};

class InklingModel : public ServeModel {
 public:
  InklingModel(std::shared_ptr<Files> files, ModelRunner runner)
      : files_(std::move(files)), runner_(std::move(runner)) {}
  Status configure(const SamplingParams& params) override {
    const bool greedy = params.temperature < greedy_temperature;
    return runner_.set_sampling({greedy ? 1.0 : params.temperature, greedy ? kGreedyTopP : params.top_p,
                                 uint32_t(params.seed)});
  }
  Status feed(std::span<const uint32_t> tokens) override {
    ZERO_CHECK(runner_.prefill(tokens, false));
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    ZERO_CHECK(runner_.prefill(tokens));
    // The GPU wrote the selected token; the logits stay unread.
    const auto selected = runner_.greedy_tokens(files_->tokenizer->size());
    if (selected.empty() || selected.back() < 0) return failure("the GPU selected no token", ErrorCode::validation);
    return selected.back();
  }
  Status rewind(uint32_t position) override { return position ? runner_.rewind(position) : runner_.reset(); }
  // Whole prefill batches, so splitting the prompt records no other graphs.
  size_t prefill_chunk() const override {
    const size_t batch = std::max(1u, runner_.prefill_batch());
    return (255 + batch) / batch * batch;
  }
 private:
  std::shared_ptr<Files> files_;
  ModelRunner runner_;
};

// Qwen3.5 on either runner (Qwen35Gpu or Qwen35Ze); only the Vulkan one drafts.
template <class Runner>
class Qwen35Model : public ServeModel {
 public:
  Qwen35Model(std::shared_ptr<Files> files, std::unique_ptr<Runner> gpu, uint32_t draft)
      : files_(std::move(files)), gpu_(std::move(gpu)), draft_(draft) {}
  Status configure(const SamplingParams& params) override {
    const bool greedy = params.temperature < greedy_temperature;
    return gpu_->set_sampling(greedy ? 0.0 : params.temperature, params.top_p, params.seed);
  }
  Status feed(std::span<const uint32_t> tokens) override {
    ZERO_CHECK(gpu_->prefill(tokens));
    position_ += uint32_t(tokens.size());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    ZERO_CHECK(feed(tokens));
    return gpu_->selected();
  }
  // The recurrent state cannot step back: only keeping everything or nothing works.
  Status rewind(uint32_t position) override {
    if (!position) gpu_->reset();
    else if (position != position_) return failure("Qwen3.5 cannot rewind");
    position_ = position;
    return {};
  }
  uint32_t draft_width() const override { return draft_; }
  Result<std::vector<uint32_t>> draft(uint32_t pending) override {
    if constexpr (requires { gpu_->speculate(pending); }) {
      ZERO_ASSIGN(selected, gpu_->speculate(pending));
      position_ += uint32_t(selected.size());
      return selected;
    } else {
      return failure("drafting needs the Vulkan backend", ErrorCode::unsupported);
    }
  }
 private:
  std::shared_ptr<Files> files_;
  std::unique_ptr<Runner> gpu_;
  const uint32_t draft_;
  uint32_t position_ = 0;
};

void common(ServeEngine& engine, const std::shared_ptr<Files>& files) {
  engine.encode_text = [files](std::string_view text) { return files->tokenizer->encode(text); };
  engine.piece = [files](int32_t token) { return files->tokenizer->decode(std::span(&token, 1)); };
}

Result<ServeEngine> load_inkling(const BackendOptions& options, std::shared_ptr<Files> files) {
  if (options.exact || options.draft) return failure("--exact and --draft apply to Qwen3.5 models");
  const Tokenizer& tokenizer = *files->tokenizer;
  ZERO_ASSIGN(format, model_cli_detail::InklingChat::create(files->file, tokenizer));
  auto chat = std::make_shared<model_cli_detail::InklingChat>(std::move(format));
  ZERO_ASSIGN(config, ModelConfig::create(files->file));
  ServeEngine engine;
  engine.context = options.context ? options.context : std::min(config.window, config.context);
  if (engine.context > config.context) return failure("requested context exceeds the model context");
  ZERO_ASSIGN(runner, ModelRunner::create(files->file, engine.context, ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, uint32_t(tokenizer.size()), true,
      ModelSampling{1.0, 0.9, 0}));  // GPU sampling; each request sets its own values
  runner.allow_prefill_fallback(true);
  engine.model = std::make_unique<InklingModel>(files, std::move(runner));
  engine.fill_empty_assistant = false;
  common(engine, files);
  engine.encode_chat = [chat, files](const std::string& json) { return chat->request(json); };
  engine.is_stop = [chat, files](int32_t token) { return chat->is_stop(token); };
  const auto id = [&](std::string_view piece) { return tokenizer.special_id(piece).value_or(-1); };
  ChannelIds ids{id("<|message_model|>"), id("<|content_text|>"), id("<|content_thinking|>"),
                 id("<|content_invoke_tool_json|>"), chat->end_id(),
                 [files](int32_t token) { return files->tokenizer->is_special(token); }};
  engine.parser = [ids](const ChatRequest& request, const ApiRequest&) {
    return channel_parser(ids, request.open_channel);
  };
  return engine;
}

Result<ServeEngine> load_qwen35(const BackendOptions& options, std::shared_ptr<Files> files) {
  const Tokenizer& tokenizer = *files->tokenizer;
  const auto& meta = files->file.metadata();
  const auto source = meta.find("tokenizer.chat_template");
  if (source == meta.end() || source->second.text.empty()) return failure("GGUF has no chat template");
  ZERO_ASSIGN(compiled, JinjaTemplate::compile(source->second.text, {}, tokenizer.named_special_tokens()));
  auto format = std::make_shared<JinjaTemplate>(std::move(compiled));
  const auto end = tokenizer.special_id("<|im_end|>");
  const auto think = tokenizer.special_id("<think>");
  if (!end) return failure("tokenizer lacks <|im_end|>");

  ServeEngine engine;
  engine.context = options.context ? options.context : qwen_default_context;
  Qwen35Options gpu_options;
  gpu_options.int8 = !options.exact;
  gpu_options.draft = options.draft ? options.draft_length.value_or(kDefaultDraftLength) : 0u;
  gpu_options.draft_min = options.draft_min;
  gpu_options.draft_p_min = options.draft_p_min;
  gpu_options.select = true;
  gpu_options.visible = uint32_t(std::min<size_t>(tokenizer.size(), UINT32_MAX));
  if (qwen35_use_level_zero(options.backend, options.draft, !options.exact)) {
    ZERO_ASSIGN(ze, Qwen35Ze::create(files->file, engine.context, qwen35_ze_kernel_directory()));
    engine.model = std::make_unique<Qwen35Model<Qwen35Ze>>(files, std::move(ze), 0u);
  } else {
    ZERO_ASSIGN(gpu, Qwen35Gpu::create(files->file, engine.context, gpu_options));
    engine.model = std::make_unique<Qwen35Model<Qwen35Gpu>>(files, std::move(gpu), gpu_options.draft);
  }
  common(engine, files);
  engine.encode_chat = [format, files](const std::string& json) {
    return format->encode_request(*files->tokenizer, json);
  };
  engine.is_stop = [files, stop = *end](int32_t token) {
    return token == stop || token == files->tokenizer->eos_id();
  };
  engine.parser = [think](const ChatRequest& request, const ApiRequest& api) {
    // A thinking prompt ends with the opening marker and a newline.
    const auto& ids = request.tokens;
    const bool open = think && ids.size() >= 2 && ids[ids.size() - 2] == *think;
    return tagged_parser(api.schemas, open);
  };
  return engine;
}
}

Result<ServeEngine> load_engine(const BackendOptions& options) {
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  auto files = std::make_shared<Files>(std::move(file));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(files->file));
  files->tokenizer.emplace(std::move(tokenizer));
  const auto& meta = files->file.metadata();
  const auto found = meta.find("general.architecture");
  const std::string_view architecture = found == meta.end() ? std::string_view{} : found->second.text;
  if (architecture == "inkling2_loop") return load_inkling(options, std::move(files));
  if (architecture.starts_with("qwen35")) return load_qwen35(options, std::move(files));
  return failure("unsupported model architecture: " + std::string(architecture), ErrorCode::unsupported);
}
}

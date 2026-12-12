#include "cli/chat_options.hpp"

#include <optional>

namespace zero {
Result<ChatCliOptions> parse_chat_cli(int argc, const char* const* argv) {
  ChatCliOptions o;
  bool prompt=false;
  std::optional<uint32_t> context;
  std::optional<double> temperature;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--conversation") { o.chat=true; continue; }
    if (i+1==argc) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=argv[++i];
    if (flag=="--model") o.gguf=value;
    else if (flag=="--prompt") { o.prompt=value; prompt=true; }
    else if (flag=="--predict") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--predict")); o.max_tokens=n; }
    else if (flag=="--ctx-size") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--ctx-size")); context=n; }
    else if (flag=="--temp") { ZERO_ASSIGN(n,parse_number<double>(value,"--temp")); temperature=n; }
    else if (flag=="--top-p") { ZERO_ASSIGN(n,parse_number<double>(value,"--top-p")); o.top_p=n; }
    else if (flag=="--seed") { ZERO_ASSIGN(n,parse_number<uint64_t>(value,"--seed")); o.seed=n; }
    else return failure("unknown option: "+std::string(flag));
  }
  if (!prompt) o.chat=true;  // as llama-cli: without a prompt, chat
  if (o.gguf.empty() || (prompt && o.chat))
    return failure("usage: zero -m FILE [-p TEXT | -cnv [-c N]] [-n N] [--temp T] [--top-p P] [-s N]");
  if (context && !o.chat) return failure("--ctx-size applies to --conversation");
  if (!o.max_tokens) return failure("--predict must be positive");
  o.context=context.value_or(o.context);
  o.temperature=temperature.value_or(o.chat?0.7:0.0);
  return o;
}
}

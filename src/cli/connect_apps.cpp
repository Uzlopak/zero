#include "cli/connect_apps.hpp"
#include "cli/connect_json.hpp"

#include <algorithm>

namespace zero::cli {
namespace {
constexpr uint32_t output_floor = 4096;

uint32_t output_cap(const ConnectTarget& target) {
  return std::max(output_floor, target.context / 8);
}

uint32_t input_limit(const ConnectTarget& target) {
  return std::max<uint32_t>(1024, target.context - output_cap(target));
}

// Keep Strata's tested 15K compaction point for a 32K window and scale it with the input limit.
uint32_t compact_at(const ConnectTarget& target) {
  return std::max<uint32_t>(1024, uint32_t(uint64_t(input_limit(target)) * 15000 / 28672));
}

std::string display_name(const ConnectTarget& target) {
  return target.model + " (Zero, local)";
}

std::string required_key(const ConnectTarget& target) {
  return target.key.empty() ? "zero-local" : target.key;
}

std::string opencode_config(const ConnectTarget& target) {
  const auto input = target.vision ? R"(["text","image"])" : R"(["text"])";
  auto settings = "{\"baseURL\": " + json_string(base_url(target)) + ", \"encoding\": \"none\"";
  if (!target.key.empty()) settings += ", \"apiKey\": " + json_string(target.key);
  settings += "}";
  return "{\n"
         "  \"$schema\": \"https://opencode.ai/config.json\",\n"
         "  \"model\": \"zero/qwen4\",\n"
         "  \"compaction\": {\"auto\": true, \"background\": false, \"buffer\": 4096, \"keep\": {\"tokens\": 2048}},\n"
         "  \"providers\": {\n"
         "    \"zero\": {\n"
         "      \"name\": \"Zero\",\n"
         "      \"package\": \"@opencode/ai/providers/openai-compatible\",\n"
         "      \"settings\": " + settings + ",\n"
         "      \"models\": {\n"
         "        \"qwen4\": {\n"
         "          \"modelID\": " + json_string(target.model) + ",\n"
         "          \"capabilities\": {\"tools\": true, \"freeform\": [], \"input\": " + std::string(input) + ", \"output\": [\"text\"]},\n"
         "          \"compatibility\": {\"reasoningField\": \"reasoning_content\"},\n"
         "          \"limit\": {\"context\": " + std::to_string(target.context) + ", \"output\": 4096}\n"
         "        }\n"
         "      }\n"
         "    }\n"
         "  }\n"
         "}\n";
}

std::string codex_file(const ConnectTarget& target) {
  return "model = " + json_string(target.model) + "\n"
         "model_provider = \"zero\"\n"
         "model_context_window = " + std::to_string(target.context) + "\n"
         "model_auto_compact_token_limit = " + std::to_string(compact_at(target)) + "\n"
         "model_reasoning_summary = \"auto\"\n"
         "approval_policy = \"never\"\n"
         "sandbox_mode = \"workspace-write\"\n"
         "check_for_update_on_startup = false\n"
         // Zero takes function tools only; these switch off Codex's hosted and namespace tools.
         "web_search = \"disabled\"\n\n"
         "[model_providers.zero]\n"
         "name = \"Zero (local)\"\n"
         "base_url = " + json_string(base_url(target)) + "\n"
         "wire_api = \"responses\"\n"
         "env_key = \"ZERO_API_KEY\"\n"
         "stream_idle_timeout_ms = 600000\n\n"
         "[model_providers.zero.capabilities]\n"
         // Codex then asks Zero for the summary with the tools and history it already holds.
         "remote_compaction = \"v2\"\n\n"
         "[agents]\n"
         "enabled = false\n\n"
         "[features]\n"
         "goals = false\n\n"
         "[tools.experimental_request_user_input]\n"
         "enabled = false\n";
}

std::vector<std::pair<std::string, std::string>> claude_env(const ConnectTarget& target) {
  std::vector<std::pair<std::string, std::string>> env{
      {"ANTHROPIC_BASE_URL", target.url},
      {"ANTHROPIC_AUTH_TOKEN", required_key(target)},
      {"ANTHROPIC_MODEL", target.model},
      {"ANTHROPIC_SMALL_FAST_MODEL", target.model},
      {"ANTHROPIC_DEFAULT_SONNET_MODEL", target.model},
      {"ANTHROPIC_DEFAULT_OPUS_MODEL", target.model},
      {"ANTHROPIC_DEFAULT_HAIKU_MODEL", target.model},
      {"CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC", "1"},
      {"DISABLE_AUTOUPDATER", "1"},
      {"DISABLE_TELEMETRY", "1"},
      // Its attribution line opens the system prompt and changes after compaction, voiding the prompt cache.
      {"CLAUDE_CODE_ATTRIBUTION_HEADER", "0"},
      {"CLAUDE_CODE_MAX_CONTEXT_TOKENS", std::to_string(target.context)},
      {"CLAUDE_CODE_MAX_OUTPUT_TOKENS", std::to_string(output_cap(target))},
  };
  if (target.context <= 40960) env.emplace_back("CLAUDE_CODE_SIMPLE", "1");
  return env;
}

std::string claude_file(const ConnectTarget& target) {
  std::string out = "{\n  \"env\": {\n";
  const auto env = claude_env(target);
  for (size_t i = 0; i < env.size(); ++i) {
    out += "    " + json_string(env[i].first) + ": " + json_string(env[i].second);
    out += i + 1 == env.size() ? "\n" : ",\n";
  }
  return out + "  }\n}\n";
}

std::string cline_file(const ConnectTarget& target) {
  return "{\n"
         "  \"apiProvider\": \"openai\",\n"
         "  \"openAiBaseUrl\": " + json_string(base_url(target)) + ",\n"
         "  \"openAiApiKey\": " + json_string(required_key(target)) + ",\n"
         "  \"openAiModelId\": " + json_string(target.model) + ",\n"
         "  \"openAiModelInfo\": {\"maxTokens\": " + std::to_string(output_cap(target)) +
         ", \"contextWindow\": " + std::to_string(target.context) +
         ", \"supportsImages\": " + (target.vision ? "true" : "false") +
         ", \"supportsPromptCache\": true, \"inputPrice\": 0, \"outputPrice\": 0}\n"
         "}\n";
}

std::string omp_models(const ConnectTarget& target) {
  return "providers:\n"
         "  zero:\n"
         "    baseUrl: " + json_string(base_url(target)) + "\n"
         "    api: openai-completions\n"
         "    auth: none\n"
         "    compat:\n"
         "      supportsDeveloperRole: false\n"
         "    models:\n"
         "      - id: " + json_string(target.model) + "\n"
         "        name: " + json_string(display_name(target)) + "\n"
         "        reasoning: true\n"
         "        input: [text]\n"
         "        contextWindow: " + std::to_string(target.context) + "\n"
         "        maxTokens: " + std::to_string(output_cap(target)) + "\n"
         "        thinking:\n"
         "          mode: effort\n"
         "          efforts: [minimal, low, medium, high]\n"
         "          defaultLevel: medium\n"
         "        cost: {input: 0, output: 0, cacheRead: 0, cacheWrite: 0}\n";
}

std::string omp_config(const ConnectTarget& target) {
  return "modelRoles:\n"
         "  default: zero/" + target.model + "\n"
         "defaultThinkingLevel: medium\n"
         "compaction:\n"
         "  enabled: true\n"
         "  thresholdTokens: " + std::to_string(compact_at(target)) + "\n"
         "  keepRecentTokens: 4000\n"
         "  methodOrder:\n"
         "    - soft\n"
         "  idleEnabled: false\n"
         "setupVersion: 2\n";
}

std::string pi_models(const ConnectTarget& target) {
  return "{\n"
         "  \"providers\": {\n"
         "    \"zero\": {\n"
         "      \"baseUrl\": " + json_string(base_url(target)) + ",\n"
         "      \"api\": \"openai-completions\",\n"
         "      \"apiKey\": " + json_string(required_key(target)) + ",\n"
         "      \"compat\": {\"supportsDeveloperRole\": false, \"supportsReasoningEffort\": false},\n"
         "      \"models\": [{\"id\": " + json_string(target.model) + ", \"name\": " + json_string(display_name(target)) +
         ", \"reasoning\": true, \"input\": [\"text\"], \"contextWindow\": " + std::to_string(target.context) +
         ", \"maxTokens\": " + std::to_string(output_cap(target)) +
         ", \"cost\": {\"input\": 0, \"output\": 0, \"cacheRead\": 0, \"cacheWrite\": 0}}]\n"
         "    }\n"
         "  }\n"
         "}\n";
}

std::string pi_settings(const ConnectTarget& target) {
  return "{\n"
         "  \"defaultProvider\": \"zero\",\n"
         "  \"defaultModel\": " + json_string(target.model) + ",\n"
         "  \"defaultThinkingLevel\": \"medium\",\n"
         "  \"compaction\": {\"enabled\": true, \"reserveTokens\": " +
         std::to_string(std::max<uint32_t>(1024, target.context - compact_at(target))) +
         ", \"keepRecentTokens\": 4000}\n"
         "}\n";
}

std::string hermes_file(const ConnectTarget& target) {
  return "model:\n"
         "  default: " + json_string(target.model) + "\n"
         "  provider: lmstudio\n"
         "  base_url: " + json_string(base_url(target)) + "\n"
         "  context_length: " + std::to_string(target.context) + "\n"
         "compression:\n"
         "  enabled: true\n"
         "  threshold_tokens: " + std::to_string(compact_at(target)) + "\n"
         "auxiliary:\n"
         "  compression:\n"
         "    context_length: 65536\n";
}

std::string openclaw_file(const ConnectTarget& target) {
  return "{\n"
         "  \"models\": {\n"
         "    \"mode\": \"merge\",\n"
         "    \"providers\": {\n"
         "      \"zero\": {\n"
         "        \"baseUrl\": " + json_string(base_url(target)) + ",\n"
         "        \"apiKey\": " + json_string(required_key(target)) + ",\n"
         "        \"api\": \"openai-completions\",\n"
         "        \"models\": [{\"id\": " + json_string(target.model) + ", \"name\": " + json_string(target.model + " (Zero)") +
         ", \"contextWindow\": " + std::to_string(target.context) +
         ", \"contextTokens\": " + std::to_string(uint64_t(target.context) * 23192 / 32768) +
         ", \"maxTokens\": " + std::to_string(output_cap(target)) +
         ", \"reasoning\": true, \"input\": [\"text\"], \"cost\": {\"input\": 0, \"output\": 0, \"cacheRead\": 0, \"cacheWrite\": 0}}]\n"
         "      }\n"
         "    }\n"
         "  },\n"
         "  \"agents\": {\n"
         "    \"defaults\": {\n"
         "      \"model\": {\"primary\": " + json_string("zero/" + target.model) + "},\n"
         "      \"compaction\": {\"enabled\": true, \"notifyUser\": true, \"keepRecentTokens\": 4000}\n"
         "    }\n"
         "  }\n"
         "}\n";
}

std::vector<std::string> limits_for(const Harness& harness, const ConnectTarget& target) {
  switch (harness.kind) {
    case AppKind::opencode:
      return {
          "The setup merges the zero provider into ~/.config/opencode/opencode.json and keeps your other settings.",
          "The config uses a " + std::to_string(target.context) + "-token context; start zero serve with -c " +
              std::to_string(target.context) + " or rerun with --context if the server changes.",
          "For the tested constrained tool-call path, start the server with --constrain-tools.",
          "OpenCode's first start downloads a plug-in from npm (internet needed once; the first run can take over a minute).",
          "In a script or over ssh, run it as: opencode run \"...\" < /dev/null (it waits for typing otherwise).",
          target.key.empty()
              ? "No API key is included; loopback zero serve needs none unless it was started with --api-key or --api-key-file."
              : "The API key is included in the config; keep this file private."};
    case AppKind::codex:
      return {
          "Codex prints \"Model metadata ... not found\" on every start: harmless, it does not know the model.",
          "It will not send without ZERO_API_KEY set; any text works when the server has no key.",
          "Where the sandbox cannot start (no bubblewrap), use --dangerously-bypass-approvals-and-sandbox only in a throwaway folder.",
          "Its system prompt and tools take about 8.6K tokens of the window."};
    case AppKind::claude_code: {
      std::vector<std::string> out{
          "ANTHROPIC_BASE_URL is the server address " + target.url +
              " without /v1: Claude Code adds /v1/messages itself (with /v1 in it the requests go to /v1/v1/messages).",
          "Set CLAUDE_CODE_MAX_CONTEXT_TOKENS to the served context (" + std::to_string(target.context) +
              " here) and CLAUDE_CODE_MAX_OUTPUT_TOKENS=" + std::to_string(output_cap(target)) +
              ": without them Claude Code assumes a 100K window and never compacts, or compacts on every turn.",
          "No Anthropic login or credential is used; the token is only checked by your own zero server.",
          "The notice [claude-code:unrecognized_model] on stderr is harmless."};
      if (target.context <= 40960)
        out.push_back("Its full prompt is 15.6K tokens (20 tools): with a 32K window use CLAUDE_CODE_SIMPLE=1 (3 tools, 1.25K tokens), as set here.");
      return out;
    }
    case AppKind::cline:
      return {
          "Select 'OpenAI Compatible' in Cline's API Provider settings and point Base URL at " + base_url(target) +
              " with Model ID " + target.model + ".",
          "Set Context Window Size to " + std::to_string(target.context) + " and Max Output Tokens to " +
              std::to_string(output_cap(target)) + "; enable Supports Images when vision is on.",
          "No cloud key is needed: any API key text works when zero runs locally without an API key."};
    case AppKind::omp:
      return {"Its system prompt and tools take about 7.5K tokens of the window.",
              "One small title/summary request may come back empty because the model spent its 512 tokens thinking; omp carries on."};
    case AppKind::pi:
      return {"pi has the smallest prompt of the eight (1.5K tokens): the most room for the conversation.",
              "It compacts after the turn that crosses the line, so one turn can reach about " +
                  std::to_string((compact_at(target) + 500) / 1000) + "K tokens before it summarises."};
    case AppKind::hermes: {
      std::vector<std::string> out{
          "Hermes refuses a window under 64,000 tokens unless the provider is lmstudio with an explicit context_length: the config uses that, and auxiliary.compression.context_length 65536 for its summariser (the same floor).",
          "Its system prompt and 20 tools take about 12.9K tokens (40% of a 32K window): about 19K is left for the conversation.",
          "Its own 64K minimum floors the compaction threshold, so it compacts later than the value above; it still fits 32K."};
      if (target.context < 65536)
        out.insert(out.begin(), "WARNING: Hermes is built for 64K or more. At " + std::to_string(target.context / 1024) +
                                    "K it works only through the workaround above.");
      return out;
    }
    case AppKind::openclaw:
      return {"OpenClaw needs Node 24.16 or newer. On older Node, npm install -g openclaw quietly installs an empty 0.0.1 placeholder.",
              "Its own token count runs 10-30% above the server's, so keep contextTokens (set here) below the window.",
              "The embedded agent writes notes into its workspace folder: give it a scratch folder.",
              "Harmless on exit: 'SQLite reclamation Worker failed' and 'semantic vector embeddings unavailable'."};
  }
  return {};
}

void add_json_file(std::vector<RenderedFile>& files, std::string path, std::string text, bool merge = true) {
  files.push_back(RenderedFile{std::move(path), "json", merge, std::move(text)});
}
}

Result<std::string> server_root(std::string_view url) {
  if ((!url.starts_with("http://") && !url.starts_with("https://")) ||
      url.find_first_of("@?#\\ \r\n\t") != url.npos || url.contains('\0'))
    return failure("expected an HTTP(S) server URL such as http://127.0.0.1:8080");
  const auto start = url.find("://") + 3;
  const auto path = url.find('/', start);
  const auto host = url.substr(start, path == url.npos ? url.npos : path - start);
  if (host.empty() || host.front() == ':') return failure("server URL is missing a host");
  if (path != url.npos) {
    auto suffix = url.substr(path);
    while (suffix.size() > 1 && suffix.back() == '/') suffix.remove_suffix(1);
    if (suffix != "/" && suffix != "/v1") return failure("server URL must be the server root or end in /v1");
  }
  return std::string(url.substr(0, path == url.npos ? url.size() : path));
}

std::string base_url(const ConnectTarget& target) {
  return target.url + "/v1";
}

const std::vector<Harness>& harnesses() {
  static const std::vector<Harness> table{
      {AppKind::opencode, "opencode", "OpenCode", "chat + tools", "opencode 2.4.3", "tested (opencode 2.4.3)", "chat",
       "opencode --model zero/qwen4", "npm i -g opencode-ai", {}},
      {AppKind::codex, "codex", "Codex CLI", "responses + tools", "codex-cli 0.179.0", "tested (codex-cli 0.179.0)", "responses",
       "codex exec --skip-git-repo-check \"your task\"", "npm i -g @openai/codex", {}},
      {AppKind::claude_code, "claude-code", "Claude Code", "messages + tools", "Claude Code 2.1.354",
       "tested (Claude Code 2.1.354)", "messages", "claude -p \"your task\"", "npm i -g @anthropic-ai/claude-code",
       {"claude"}},
      {AppKind::cline, "cline", "Cline", "chat + tools", "Cline 3.17", "tested (Cline 3.17)", "chat", "",
       "Install Cline in VS Code (saoudrizwan.claude-dev)", {}},
      {AppKind::omp, "omp", "oh-my-pi (omp)", "chat + tools", "omp 18.11.2", "tested (omp 18.11.2)", "chat",
       "omp -p \"your task\"", "curl -fsSL https://omp.sh/install | sh", {"oh-my-pi"}},
      {AppKind::pi, "pi", "pi (pi.dev)", "chat + tools", "pi 0.74.2", "tested (pi 0.74.2)", "chat",
       "pi -p \"your task\"", "npm install -g @earendil-works/pi-coding-agent", {}},
      {AppKind::hermes, "hermes", "Hermes Agent", "chat + tools", "Hermes Agent 2026.9.24", "tested (Hermes Agent 2026.9.24)",
       "chat", "hermes chat -Q --yolo -q \"your task\"", "", {"hermes-agent"}},
      {AppKind::openclaw, "openclaw", "OpenClaw", "chat + tools", "OpenClaw 2026.10.4", "tested (OpenClaw 2026.10.4)", "chat",
       "openclaw agent --local --agent main --session-id demo --thinking low -m \"your task\"",
       "npm install -g openclaw (Node 24.16+)", {}},
  };
  return table;
}

const Harness* find_harness(std::string_view name) {
  std::string key(name);
  for (auto& c : key) if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
  for (const auto& harness : harnesses()) {
    if (key == harness.id || key == harness.title ||
        std::find(harness.aliases.begin(), harness.aliases.end(), key) != harness.aliases.end())
      return &harness;
  }
  return nullptr;
}

std::vector<RenderedFile> render_files(const Harness& harness, const ConnectTarget& target) {
  std::vector<RenderedFile> files;
  switch (harness.kind) {
    case AppKind::opencode:
      add_json_file(files, "~/.config/opencode/opencode.json", opencode_config(target));
      break;
    case AppKind::codex:
      files.push_back(RenderedFile{"~/.codex/config.toml", "toml", false, codex_file(target)});
      break;
    case AppKind::claude_code:
      add_json_file(files, "~/.claude/settings.json", claude_file(target));
      break;
    case AppKind::cline:
      add_json_file(files, "~/.cline/zero-provider.json", cline_file(target));
      break;
    case AppKind::omp:
      files.push_back(RenderedFile{"~/.omp/agent/models.yml", "yaml", false, omp_models(target)});
      files.push_back(RenderedFile{"~/.omp/agent/config.yml", "yaml", false, omp_config(target)});
      break;
    case AppKind::pi:
      add_json_file(files, "~/.pi/agent/models.json", pi_models(target));
      add_json_file(files, "~/.pi/agent/settings.json", pi_settings(target));
      break;
    case AppKind::hermes:
      files.push_back(RenderedFile{"~/.hermes/config.yaml", "yaml", false, hermes_file(target)});
      break;
    case AppKind::openclaw:
      add_json_file(files, "~/.openclaw/openclaw.json", openclaw_file(target));
      break;
  }
  return files;
}

std::vector<std::pair<std::string, std::string>> render_env(const Harness& harness, const ConnectTarget& target) {
  switch (harness.kind) {
    case AppKind::codex:
      return {{"ZERO_API_KEY", required_key(target)}};
    case AppKind::claude_code:
      return claude_env(target);
    case AppKind::pi:
      return {{"PI_SKIP_VERSION_CHECK", "1"}};
    case AppKind::hermes:
      return {{"OPENAI_API_KEY", required_key(target)}};
    default:
      return {};
  }
}

std::vector<std::string> render_limits(const Harness& harness, const ConnectTarget& target) {
  auto notes = limits_for(harness, target);
  notes.push_back(
      "Start zero serve with --start-prompt-cache --start-cache-dir DIR: new conversations and compaction then resume "
      "after the system prompt and tools instead of reading them again, also after a restart.");
  return notes;
}

std::string mask_key(std::string_view text, std::string_view key) {
  if (key.empty()) return std::string(text);
  const std::string replacement = std::string(key.substr(0, 10)) + "\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2\xe2\x80\xa2";
  std::string out;
  size_t at = 0;
  while (at < text.size()) {
    const auto found = text.find(key, at);
    if (found == text.npos) {
      out.append(text.substr(at));
      break;
    }
    out.append(text.substr(at, found - at));
    out += replacement;
    at = found + key.size();
  }
  return out;
}

std::string expand_path(std::string_view path, std::string_view home) {
  std::string out;
  if (path == "~") out = std::string(home);
  else if (path.starts_with("~/")) out = std::string(home) + std::string(path.substr(1));
  else out = std::string(path);
  return out;
}
}

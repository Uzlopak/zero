#include "cli/connect_http.hpp"
#include "cli/connect_json.hpp"
#include "core/file_read.hpp"

#include <simdjson.h>
#include <fcntl.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>

#include <cerrno>
#include <charconv>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <string>
#include <vector>

extern char** environ;

namespace zero::cli {
namespace {
struct Temporary {
  std::string path;
  int fd = -1;
  Temporary() {
    std::string pattern = "/tmp/zero-connect-XXXXXX";
    fd = mkstemp(pattern.data());
    if (fd >= 0) path = std::move(pattern);
  }
  ~Temporary() {
    if (fd >= 0) close(fd);
    if (!path.empty()) unlink(path.c_str());
  }
  Temporary(const Temporary&) = delete;
  Temporary& operator=(const Temporary&) = delete;
};

bool write_all(int fd, std::string_view text) {
  while (!text.empty()) {
    const auto n = write(fd, text.data(), text.size());
    if (n < 0) {
      if (errno == EINTR) continue;
      return false;
    }
    text.remove_prefix(size_t(n));
  }
  return true;
}

struct Pipe {
  int fds[2]{-1, -1};
  Pipe() {
    if (pipe2(fds, O_CLOEXEC)) fds[0] = fds[1] = -1;
  }
  ~Pipe() {
    if (fds[0] >= 0) close(fds[0]);
    if (fds[1] >= 0) close(fds[1]);
  }
  void close_write() {
    if (fds[1] >= 0) close(fds[1]);
    fds[1] = -1;
  }
};

std::string lower(std::string_view text) {
  std::string out(text);
  for (auto& c : out) if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
  return out;
}

Result<std::string> read_file(const std::string& path) {
  std::ifstream input(path, std::ios::binary);
  if (!input) return failure("cannot read HTTP response", ErrorCode::io);
  return read_text(input, "HTTP response");
}

Result<int> parse_status(std::string_view text) {
  int status = 0;
  const auto [end, error] = std::from_chars(text.data(), text.data() + text.size(), status);
  if (text.empty() || error != std::errc{} || end != text.data() + text.size() || status < 100 || status > 999)
    return failure("missing HTTP status from curl", ErrorCode::io);
  return status;
}

enum class Wire { chat, responses, messages };

Wire parse_wire(std::string_view name) {
  if (name == "responses") return Wire::responses;
  if (name == "messages") return Wire::messages;
  return Wire::chat;
}

std::string tool_schema() {
  return R"({"type":"object","properties":{"word":{"type":"string"}},"required":["word"]})";
}

struct CheckRunner {
  Wire wire;
  const ConnectTarget& target;
  int timeout_seconds;

  Result<HttpReply> post(const char* path, const std::string& body) const {
    return http_request(base_url(target) + path, target.key, body, "application/json", timeout_seconds);
  }

  CheckResult finish(CheckResult result, std::chrono::steady_clock::time_point started) const {
    result.seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - started).count();
    return result;
  }

  CheckResult prompt() const {
    const auto started = std::chrono::steady_clock::now();
    CheckResult result{"prompt", "", false, 0};
    const std::string prompt = "Reply with exactly: ok";
    const char* path = "/chat/completions";
    std::string body;
    if (wire == Wire::responses) {
      path = "/responses";
      body = "{\"model\":" + json_string(target.model) + ",\"input\":" + json_string(prompt) +
             ",\"max_output_tokens\":64}";
    } else if (wire == Wire::messages) {
      path = "/messages";
      body = "{\"model\":" + json_string(target.model) + ",\"max_tokens\":64,\"messages\":[{\"role\":\"user\",\"content\":" +
             json_string(prompt) + "}]}";
    } else {
      body = "{\"model\":" + json_string(target.model) + ",\"messages\":[{\"role\":\"user\",\"content\":" +
             json_string(prompt) + "}],\"max_tokens\":64,\"temperature\":0,\"stream\":false}";
    }
    const auto reply = post(path, body);
    if (!reply) {
      result.detail = reply.error().message;
      return finish(result, started);
    }
    if (reply->status != 200) {
      result.detail = "HTTP " + std::to_string(reply->status);
      return finish(result, started);
    }
    simdjson::dom::parser parser;
    simdjson::dom::element root;
    if (parser.parse(reply->body).get(root)) {
      result.detail = "the reply was not JSON";
      return finish(result, started);
    }
    std::string answer;
    if (wire == Wire::messages) {
      simdjson::dom::array blocks;
      if (!root["content"].get_array().get(blocks)) {
        for (const auto block : blocks) {
          std::string_view type, text;
          if (!block["type"].get_string().get(type) && type == "text" &&
              !block["text"].get_string().get(text))
            answer.append(text);
        }
      }
    } else if (wire == Wire::responses) {
      simdjson::dom::array output;
      if (!root["output"].get_array().get(output)) {
        for (const auto item : output) {
          std::string_view type;
          if (!item["type"].get_string().get(type) && type == "function_call") continue;
          simdjson::dom::array content;
          if (item["content"].get_array().get(content)) continue;
          for (const auto block : content) {
            std::string_view block_type, text;
            if (!block["type"].get_string().get(block_type) && !block_type.empty() &&
                block_type != "output_text" && block_type != "text")
              continue;
            if (!block["text"].get_string().get(text)) answer.append(text);
          }
        }
      }
      if (answer.empty()) {
        std::string_view text;
        if (!root["output_text"].get_string().get(text)) answer.append(text);
      }
    } else {
      simdjson::dom::array choices;
      if (!root["choices"].get_array().get(choices) && choices.size() > 0) {
        std::string_view content;
        const auto message = *choices.begin();
        if (!message["message"]["content"].get_string().get(content)) answer.append(content);
      }
    }
    if (answer.empty()) {
      result.detail = "the reply had no text content";
      return finish(result, started);
    }
    result.ok = lower(answer).find("ok") != std::string::npos;
    result.detail = result.ok ? "the server answered the prompt" : "the reply did not contain ok";
    return finish(result, started);
  }

  CheckResult tool() const {
    const auto started = std::chrono::steady_clock::now();
    CheckResult result{"tool call", "", false, 0};
    const std::string prompt = "Call the echo tool with the word hello. Do not answer in prose.";
    const char* path = "/chat/completions";
    std::string body;
    if (wire == Wire::responses) {
      path = "/responses";
      body = "{\"model\":" + json_string(target.model) + ",\"input\":" + json_string(prompt) +
             ",\"max_output_tokens\":512,\"tool_choice\":\"auto\",\"tools\":[{\"type\":\"function\",\"name\":\"echo\","
             "\"description\":\"Echo a word\",\"parameters\":" + tool_schema() + "}]}";
    } else if (wire == Wire::messages) {
      path = "/messages";
      body = "{\"model\":" + json_string(target.model) + ",\"max_tokens\":512,\"messages\":[{\"role\":\"user\",\"content\":" +
             json_string(prompt) + "}],\"tools\":[{\"name\":\"echo\",\"description\":\"Echo a word\",\"input_schema\":" +
             tool_schema() + "}]}";
    } else {
      body = "{\"model\":" + json_string(target.model) + ",\"messages\":[{\"role\":\"user\",\"content\":" +
             json_string(prompt) + "}],\"tools\":[{\"type\":\"function\",\"function\":{\"name\":\"echo\","
             "\"description\":\"Echo a word\",\"parameters\":" + tool_schema() + "}}],"
             "\"max_tokens\":512,\"temperature\":0,\"stream\":false}";
    }
    const auto reply = post(path, body);
    if (!reply) {
      result.detail = reply.error().message;
      return finish(result, started);
    }
    if (reply->status != 200) {
      result.detail = "HTTP " + std::to_string(reply->status);
      return finish(result, started);
    }
    simdjson::dom::parser parser;
    simdjson::dom::element root;
    if (parser.parse(reply->body).get(root)) {
      result.detail = "the tool reply was not JSON";
      return finish(result, started);
    }
    std::string_view arguments;
    std::string_view name;
    bool matched_echo = false;
    bool got_arguments = false;
    if (wire == Wire::messages) {
      simdjson::dom::array blocks;
      if (!root["content"].get_array().get(blocks)) {
        for (const auto block : blocks) {
          std::string_view type;
          if (block["type"].get_string().get(type) || type != "tool_use") continue;
          if (!block["name"].get_string().get(name) && name == "echo") {
            simdjson::dom::object object;
            if (!block["input"].get_object().get(object)) {
              std::string_view word;
              if (!object["word"].get_string().get(word) && !word.empty()) {
                result.ok = true;
                result.detail = "the server returned the echo tool call";
                return finish(result, started);
              }
            }
          }
        }
      }
    } else if (wire == Wire::responses) {
      simdjson::dom::array output;
      if (!root["output"].get_array().get(output)) {
        for (const auto item : output) {
          std::string_view type;
          if (item["type"].get_string().get(type) || type != "function_call") continue;
          if (item["name"].get_string().get(name) || name != "echo") continue;
          if (!item["arguments"].get_string().get(arguments)) {
            matched_echo = true;
            got_arguments = true;
          }
        }
      }
    } else {
      simdjson::dom::array choices;
      if (!root["choices"].get_array().get(choices) && choices.size() > 0) {
        simdjson::dom::array calls;
        const auto message = *choices.begin();
        if (!message["message"]["tool_calls"].get_array().get(calls)) {
          for (const auto call : calls) {
            if (call["function"]["name"].get_string().get(name) || name != "echo") continue;
            if (!call["function"]["arguments"].get_string().get(arguments)) {
              matched_echo = true;
              got_arguments = true;
            }
          }
        }
      }
    }
    if (matched_echo && got_arguments) {
      simdjson::dom::parser arguments_parser;
      simdjson::dom::element arguments_root;
      std::string_view word;
      if (!arguments_parser.parse(arguments).get(arguments_root) &&
          !arguments_root["word"].get_string().get(word) && !word.empty()) {
        result.ok = true;
        result.detail = "the server returned the echo tool call";
        return finish(result, started);
      }
    }
    result.detail = wire == Wire::messages ? "the tool call did not match echo(word)" : "no echo tool call came back";
    return finish(result, started);
  }
};
}

Result<HttpReply> http_request(std::string_view url, std::string_view key, std::string_view body,
                               std::string_view content_type, int timeout_seconds) {
  if (url.empty() || url.contains('\0') || key.find_first_of("\r\n") != key.npos || key.contains('\0') ||
      content_type.find_first_of("\r\n") != content_type.npos || content_type.contains('\0') ||
      timeout_seconds <= 0)
    return failure("invalid HTTP request parameters");
  if (!body.empty() && content_type.empty()) return failure("request body needs a content type");
  Temporary input, output;
  if (input.fd < 0 || output.fd < 0) return failure("cannot create temporary files for curl", ErrorCode::io);
  if (!body.empty()) {
    if (!write_all(input.fd, body)) return failure("cannot write request body", ErrorCode::io, errno);
    if (close(input.fd)) return failure("cannot close request body", ErrorCode::io, errno);
    input.fd = -1;
  }
  Pipe status_pipe;
  if (status_pipe.fds[0] < 0) return failure("cannot create curl status pipe", ErrorCode::io, errno);
  posix_spawn_file_actions_t actions{};
  const int action_error = posix_spawn_file_actions_init(&actions);
  if (action_error) return failure("cannot prepare curl", ErrorCode::io, action_error);
  struct Cleanup {
    posix_spawn_file_actions_t* actions;
    ~Cleanup() { posix_spawn_file_actions_destroy(actions); }
  } cleanup{&actions};
  if (posix_spawn_file_actions_adddup2(&actions, status_pipe.fds[1], STDOUT_FILENO) ||
      posix_spawn_file_actions_addopen(&actions, STDERR_FILENO, "/dev/null", O_WRONLY, 0))
    return failure("cannot prepare curl", ErrorCode::io);

  std::vector<std::string> flags{"curl", "--disable", "--silent", "--globoff", "--proto", "=http,https",
                                 "--noproxy", "*", "--connect-timeout", "2", "--max-time", std::to_string(timeout_seconds),
                                 "--output", output.path, "--write-out", "%{http_code}"};
  const std::string endpoint(url);
  if (!key.empty()) {
    flags.insert(flags.end(), {"--header", "Authorization: Bearer " + std::string(key)});
    flags.insert(flags.end(), {"--header", "x-api-key: " + std::string(key)});
  }
  if (!body.empty()) {
    flags.insert(flags.end(), {"--request", "POST", "--header", "Content-Type: " + std::string(content_type),
                               "--data-binary", "@" + std::string(input.path)});
  } else {
    flags.insert(flags.end(), {"--request", "GET"});
  }
  flags.insert(flags.end(), {"--url", endpoint});
  std::vector<char*> argv;
  for (auto& flag : flags) argv.push_back(flag.data());
  argv.push_back(nullptr);
  pid_t pid = 0;
  const int spawned = posix_spawnp(&pid, "curl", &actions, nullptr, argv.data(), environ);
  if (spawned) return failure("cannot launch curl (install curl and check PATH)", ErrorCode::io, spawned);
  status_pipe.close_write();
  int child_status = 0;
  while (waitpid(pid, &child_status, 0) < 0)
    if (errno != EINTR) return failure("cannot wait for curl", ErrorCode::io, errno);
  std::string status_text;
  for (;;) {
    char block[32]{};
    const auto n = read(status_pipe.fds[0], block, sizeof block);
    if (n < 0 && errno == EINTR) continue;
    if (n <= 0) break;
    status_text.append(block, size_t(n));
  }
  if (!WIFEXITED(child_status) || WEXITSTATUS(child_status) != 0)
    return failure("could not reach the zero server at " + std::string(url), ErrorCode::io);
  ZERO_ASSIGN(status, parse_status(status_text));
  ZERO_ASSIGN(response_body, read_file(output.path));
  return HttpReply{status, std::move(response_body)};
}

Result<ServerInfo> query_server(const ConnectTarget& target) {
  ZERO_ASSIGN(reply, http_request(base_url(target) + "/models", target.key, {}, {}, 3));
  if (reply.status == 401) return failure("the server requires an API key; pass --key or --key-env");
  if (reply.status != 200) return failure("the server answered /v1/models with HTTP " + std::to_string(reply.status));
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  if (parser.parse(reply.body).get(root)) return failure("the server's /v1/models reply was not JSON");
  simdjson::dom::array data;
  if (root["data"].get_array().get(data) || data.size() == 0)
    return failure("the server's /v1/models reply had no model");
  const auto model = *data.begin();
  ServerInfo info;
  uint64_t context = 0;
  if (model["id"].get_string().get(info.model) || info.model.empty())
    return failure("the server's model has no ID");
  auto context_error = model["context_length"].get_uint64().get(context);
  if (context_error) context_error = model["max_model_len"].get_uint64().get(context);
  if (context_error || context == 0 || context > UINT32_MAX)
    return failure("the server's model has an invalid context length");
  info.context = uint32_t(context);
  simdjson::dom::array modalities;
  if (!model["architecture"]["input_modalities"].get_array().get(modalities)) {
    for (const auto modality : modalities) {
      std::string_view name;
      if (!modality.get_string().get(name) && name == "image") info.vision = true;
    }
  }
  return info;
}

std::vector<CheckResult> run_checks(std::string_view wire, const ConnectTarget& target) {
  const CheckRunner runner{parse_wire(wire), target, 600};
  return {runner.prompt(), runner.tool()};
}
}

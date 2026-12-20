#include "bench/media_process.hpp"
#include <array>
#include <cerrno>
#include <cstdio>
#include <cstring>
#include <memory>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>

namespace zero::media {
namespace {
[[nodiscard]] Result<std::string> read_capture(FILE* file) {
  if (fseek(file, 0, SEEK_SET))
    return failure("cannot rewind child output");
  std::string text;
  std::array<char, 8192> block;
  while (auto n = fread(block.data(), 1, block.size(), file))
    text.append(block.data(), n);
  if (ferror(file))
    return failure("cannot read child output");
  return text;
}
} // namespace

[[nodiscard]] Result<Output> run(const std::vector<std::string>& args, const std::map<std::string, std::string>& env) {
  if (args.empty() || args.front().empty())
    return failure("missing executable");
  std::vector<char*> argv;
  for (const auto& arg : args)
    argv.push_back(const_cast<char*>(arg.c_str()));
  argv.push_back(nullptr);
  std::vector<std::string> overrides;
  std::vector<char*> variables;
  for (auto p = environ; *p; ++p) {
    std::string_view item(*p);
    if (!env.contains(std::string(item.substr(0, item.find('=')))))
      variables.push_back(*p);
  }
  for (auto& [key, value] : env)
    overrides.push_back(key + "=" + value);
  for (auto& item : overrides)
    variables.push_back(item.data());
  variables.push_back(nullptr);

  // Independent files avoid pipe deadlock when a benchmark fills both output streams.
  using File = std::unique_ptr<FILE, int (*)(FILE*)>;
  File out(tmpfile(), fclose), err(tmpfile(), fclose);
  if (!out || !err)
    return failure("cannot create child output files", ErrorCode::io);
  posix_spawn_file_actions_t actions;
  if (posix_spawn_file_actions_init(&actions))
    return failure("cannot initialize process actions");
  pid_t pid{};
  int rc = posix_spawn_file_actions_adddup2(&actions, fileno(out.get()), STDOUT_FILENO);
  if (!rc)
    rc = posix_spawn_file_actions_adddup2(&actions, fileno(err.get()), STDERR_FILENO);
  if (!rc)
    rc = posix_spawnp(&pid, argv.front(), &actions, nullptr, argv.data(), variables.data());
  posix_spawn_file_actions_destroy(&actions);
  if (rc)
    return failure(args.front() + ": " + std::strerror(rc), ErrorCode::io);
  int status{};
  while (waitpid(pid, &status, 0) < 0)
    if (errno != EINTR)
      return failure("cannot wait for " + args.front(), ErrorCode::io);
  ZERO_ASSIGN(stdout_text, read_capture(out.get()));
  ZERO_ASSIGN(stderr_text, read_capture(err.get()));
  return Output{WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status), std::move(stdout_text),
                std::move(stderr_text)};
}
} // namespace zero::media

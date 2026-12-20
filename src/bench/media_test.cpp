#include "bench/media_test.hpp"
#include <cerrno>
#include <chrono>
#include <csignal>
#include <thread>
#include <filesystem>
#include <fstream>
#include <fcntl.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>

namespace zero::media_test {
TempDir::TempDir() {
  char name[] = "/tmp/zero-media-test-XXXXXX";
  test_require(::mkdtemp(name) != nullptr, "create media test directory");
  path = name;
}
TempDir::~TempDir() {
  std::error_code ec;
  std::filesystem::remove_all(path, ec);
}

void write(const std::string& path, std::string_view contents) {
  std::ofstream out(path, std::ios::binary);
  out.write(contents.data(), std::streamsize(contents.size()));
  out.close();
  test_require(bool(out), "write media test fixture");
}
void wav(const std::string& path, uint32_t frames, uint32_t channels) {
  test_require((channels == 1 || channels == 2) && frames <= 19200000, "WAV test dimensions");
  std::string bytes = "RIFF";
  const auto append = [&](uint32_t value, unsigned count) {
    for (unsigned i = 0; i < count; ++i) bytes.push_back(char((value >> (8 * i)) & 255));
  };
  append(36 + frames * channels * 2, 4);
  bytes += "WAVEfmt ";
  append(16, 4);
  append(1, 2);
  append(channels, 2);
  append(16000, 4);
  append(32000 * channels, 4);
  append(2 * channels, 2);
  append(16, 2);
  bytes += "data";
  append(frames * channels * 2, 4);
  for (uint32_t i = 0; i < frames * channels; ++i) append(uint16_t(int(i % 201) - 100), 2);
  write(path, bytes);
}

static std::string captured(const std::string& path) {
  std::ifstream in(path, std::ios::binary);
  test_require(bool(in), "open captured output");
  return {std::istreambuf_iterator<char>(in), {}};
}

// Use files for both output streams so the child can flush a partial before the
// test sends the remaining PCM, without blocking on an unread stderr pipe.
Output run(std::vector<std::string> args, const Feed& feed) {
  test_require(!args.empty(), "missing media tool");
  TempDir dir;
  const auto out = dir.path + "/out", err = dir.path + "/err";
  int input[2];
  test_require(::pipe2(input, O_CLOEXEC) == 0, "stdin pipe");
  if (feed) test_require(::fcntl(input[1], F_SETFL, O_NONBLOCK) == 0, "nonblocking stdin");
  std::vector<char*> argv;
  for (auto& arg : args) argv.push_back(arg.data());
  argv.push_back(nullptr);
  posix_spawn_file_actions_t actions;
  constexpr auto flags = O_CREAT | O_TRUNC | O_WRONLY;
  test_require(!posix_spawn_file_actions_init(&actions) &&
                   !posix_spawn_file_actions_adddup2(&actions, input[0], STDIN_FILENO) &&
                   !posix_spawn_file_actions_addopen(&actions, STDOUT_FILENO, out.c_str(), flags, 0600) &&
                   !posix_spawn_file_actions_addopen(&actions, STDERR_FILENO, err.c_str(), flags, 0600),
               "child file actions");
  pid_t pid;
  const int result = posix_spawnp(&pid, argv.front(), &actions, nullptr, argv.data(), environ);
  posix_spawn_file_actions_destroy(&actions);
  test_require(result == 0, "launch " + args.front());
  ::close(input[0]);
  auto sent = feed ? feed(input[1], out) : Status{};
  ::close(input[1]);
  int status;
  const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(45);
  while (sent) {
    const auto child = ::waitpid(pid, &status, WNOHANG);
    if (child == pid) break;
    if (child < 0 && errno == EINTR) continue;
    test_require(child == 0, "wait for media tool");
    if (std::chrono::steady_clock::now() >= deadline) {
      sent = failure("media tool timed out");
      break;
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(5));
  }
  if (!sent) {
    ::kill(pid, SIGKILL);
    while (::waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
    return {-1, captured(out), sent.error().message + "\n" + captured(err)};
  }
  test_require(WIFEXITED(status), "media tool failed to exit normally");
  return {WEXITSTATUS(status), captured(out), captured(err)};
}
} // namespace zero::media_test

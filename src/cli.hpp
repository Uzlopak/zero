#pragma once
// llama.cpp spellings of the options of `zero` and `zero serve`.
#include <span>
#include <string_view>
#include <string>
#include <vector>

namespace zero {
// The arguments with llama.cpp's short forms replaced by the long names the parsers read.
// Option values are left alone, whatever they look like.
std::vector<std::string> cli_llama_aliases(std::span<const char* const> arguments);

// The text of `zero --help`.
std::string_view cli_help();

// The translated arguments as an argv; the count is unchanged.
class CliArguments {
 public:
  CliArguments(int argc, const char* const* argv);
  CliArguments(const CliArguments&)=delete;
  CliArguments& operator=(const CliArguments&)=delete;
  char** argv() { return pointers_.data(); }
 private:
  std::vector<std::string> strings_;
  std::vector<char*> pointers_;
};
}

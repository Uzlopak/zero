#pragma once
// The prompt cache's file: the tokens a Qwen4 sequence holds and its state buffers' bytes. A file is written under a
// temporary name and renamed when finished, so a name only ever holds a complete one. `identity` ties it to the
// model and engine options that wrote it; a reader takes only a matching, complete file.
#include "core/status.hpp"

#include <fstream>
#include <cstdio>
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace zero {
class Qwen4StateWriter {
 public:
  // `sections` buffers follow, each begin() then append()s adding up to its size.
  [[nodiscard]] static Result<Qwen4StateWriter> create(const std::string& path, uint64_t identity,
                                                       std::span<const uint32_t> tokens, uint32_t sections);
  [[nodiscard]] Status begin(const std::string& name, uint64_t size);
  [[nodiscard]] Status append(std::span<const uint8_t> bytes);
  [[nodiscard]] Status finish();
  Qwen4StateWriter(Qwen4StateWriter&&) = default;
  // No assignment: it would drop an unfinished writer's temporary file.
  Qwen4StateWriter& operator=(Qwen4StateWriter&&) = delete;
  ~Qwen4StateWriter();

 private:
  Qwen4StateWriter() = default;
  std::string path_, temporary_;
  std::unique_ptr<std::FILE, int (*)(std::FILE*)> out_{nullptr, &std::fclose};
  uint32_t sections_=0, begun_=0;
  uint64_t remaining_=0;
  bool finished_=false;
};

struct Qwen4StateSection { std::string name; uint64_t size=0, offset=0; };

class Qwen4StateReader {
 public:
  // Nothing when the file is missing, not a state file, written for another identity or incomplete: the cache is
  // best effort. An error only for a file that cannot be read.
  [[nodiscard]] static Result<std::optional<Qwen4StateReader>> open(const std::string& path, uint64_t identity);
  const std::vector<uint32_t>& tokens() const { return tokens_; }
  const std::vector<Qwen4StateSection>& sections() const { return sections_; }
  [[nodiscard]] Status read(const Qwen4StateSection&, uint64_t offset, std::span<uint8_t> into);

 private:
  Qwen4StateReader() = default;
  std::ifstream in_;
  std::vector<uint32_t> tokens_;
  std::vector<Qwen4StateSection> sections_;
};
}

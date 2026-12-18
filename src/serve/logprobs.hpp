#pragma once
#include "core/filters.hpp"
#include "core/status.hpp"

#include <deque>
#include <span>
#include <string>
#include <vector>

namespace zero::serve {
struct ServeEngine;
// Retain owned copies while the chat parser and stop filter hold output.
class Logprobs {
 public:
  Logprobs(const ServeEngine& engine,bool chat):engine_(engine),chat_(chat) {}
  [[nodiscard]] Status push(int32_t token,std::string_view piece,std::span<const TokenProbability>);
  std::string take(std::string_view visible);
 private:
  struct Alternative { std::string piece;float score;bool selected; };
  struct Record {
    size_t end;
    float score;
    std::vector<Alternative> alternatives;
  };
  const ServeEngine& engine_;
  bool chat_;
  std::string pending_;
  std::deque<Record> records_;
  size_t base_=0,offset_=0;
};
}

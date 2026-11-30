#pragma once
#include "mtp_model.hpp"
#include "test_support.hpp"

#include <string>

namespace zero::mtp_test {
// Seeded random DSpark weights written as SafeTensors beside a config.json, so
// that runner tests draft for a tiny target model without the released file.
// The directory and its files are removed with the object.
class SyntheticSpeculator {
 public:
  struct Shape {
    uint32_t hidden, vocab, layers = 3, q_heads = 6, kv_heads = 2, intermediate = 64, rank = 8;
    uint32_t window = 16;
  };
  explicit SyntheticSpeculator(const Shape& shape);
  ~SyntheticSpeculator();
  SyntheticSpeculator(const SyntheticSpeculator&) = delete;
  SyntheticSpeculator& operator=(const SyntheticSpeculator&) = delete;
  const std::string& path() const { return path_; }

 private:
  std::string directory_, path_;
};
}

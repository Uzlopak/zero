#pragma once
// Puts a test model's weights into a file, to load them through TensorReader as the real models are.
#include "core/test_support.hpp"
#include "qwen-image/config.hpp"
#include <filesystem>
#include <fstream>
#include <random>
#include <string>
#include <vector>

namespace zero::qwen_image {
// Writes the matrices to a file and makes their spans name it: `unread`, where the spans then lie, holds zeros,
// so their values can only come through the reader.
[[nodiscard]] inline TensorReader put_on_file(std::span<Matrix* const> matrices, std::vector<uint8_t>& unread) {
  std::vector<uint8_t> content;
  std::vector<size_t> at;
  for (const Matrix* m:matrices) {
    at.push_back(content.size());
    content.insert(content.end(),m->raw.begin(),m->raw.end());
    content.resize((content.size()+63)/64*64);
  }
  unread.assign(content.size(),0);
  const auto path=(std::filesystem::temp_directory_path()/
                   ("zero_weights_"+std::to_string(std::random_device{}())+".bin")).string();
  std::ofstream(path,std::ios::binary).write(reinterpret_cast<const char*>(content.data()),std::streamsize(content.size()));
  auto reader=test_value(TensorReader::open(path,unread));
  std::filesystem::remove(path);
  for (size_t i=0;i<matrices.size();++i) matrices[i]->raw={unread.data()+at[i],matrices[i]->raw.size()};
  return reader;
}
}

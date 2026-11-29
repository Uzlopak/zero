#include "gguf.hpp"
#include "vk_buffer.hpp"
#include <iostream>
#include <limits>
#include <unistd.h>

namespace {
zero::Status inspect_import(const std::string& path) {
  ZERO_ASSIGN(file, zero::GgufFile::open(path));
  const zero::GgufTensor* tensor = nullptr;
  for (const auto& candidate : file.tensors())
    if (candidate.name == "blk.0.ffn_down_exps.weight") { tensor = &candidate; break; }
  if (!tensor) return zero::failure("probe tensor not found");
  const long page_size = sysconf(_SC_PAGESIZE);
  if (page_size <= 0) return zero::failure("cannot determine page size", zero::ErrorCode::io);
  const auto page = static_cast<uint64_t>(page_size);
  const auto start = tensor->byte_offset / page * page;
  const auto tensor_end = tensor->byte_offset + tensor->byte_size;
  if (tensor_end > std::numeric_limits<uint64_t>::max() - (page - 1))
    return zero::failure("host import range overflow");
  const auto end = (tensor_end + page - 1) / page * page;
  if (end > file.mapped_length() || end <= start)
    return zero::failure("host import range outside mapping");
  // Both the mapped file and context outlive the buffer's borrowed host pages.
  ZERO_ASSIGN(context, zero::VkDeviceContext::create());
  ZERO_ASSIGN(imported, zero::HostImportedBuffer::create(
      context, const_cast<uint8_t*>(file.data() + start), end - start));
  std::cout << "host_import supported=" << (imported.imported() ? 1 : 0)
            << " storage=" << (imported.imported() ? "imported" : "fallback_memcpy")
            << " tensor=" << tensor->name << " tensor_offset=" << tensor->byte_offset
            << " range_start=" << start << " range_bytes=" << imported.size()
            << " min_alignment=" << imported.min_alignment();
  if (!imported.imported()) std::cout << " reason=\"" << imported.fallback_reason() << '"';
  std::cout << '\n';
  if (!std::cout) return zero::failure("cannot write host import output", zero::ErrorCode::io);
  return {};
}
}

int main(int argc, char** argv) {
  if (argc != 2 && argc != 3) {
    std::cerr << "usage: gguf_inspect FILE [--benchmark|--import]\n";
    return 2;
  }
  zero::Status result;
  if (argc == 3 && std::string_view(argv[2]) == "--benchmark")
    result = zero::benchmark_gguf(argv[1]);
  else if (argc == 3 && std::string_view(argv[2]) == "--import")
    result = inspect_import(argv[1]);
  else
    result = zero::inspect_gguf(argv[1]);
  if (!result) {
    std::cerr << "gguf_inspect: " << result.error().message << '\n';
    return 1;
  }
  return 0;
}

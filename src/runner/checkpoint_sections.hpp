#pragma once
// The section writer and reader that the cache's file formats share.
#include "model/state_file.hpp"
#include "runner/checkpoint_checksum.hpp"
#include "runner/checkpoint_stream.hpp"

#include <algorithm>
#include <map>

namespace zero {
constexpr size_t checkpoint_piece=16u<<20;

// Writes a state file section by section, checksumming as it goes.
class Emitter {
 public:
  Emitter(Qwen4StateWriter& writer, std::span<uint8_t> staging):writer_(writer),staging_(staging) {}
  [[nodiscard]] Status words(const std::string& name, std::span<const uint32_t> values) {
    for (const auto value:values) checksum.word(value);
    return raw(name,{reinterpret_cast<const uint8_t*>(values.data()),values.size_bytes()});
  }
  [[nodiscard]] Status buffers(const std::string& name, std::span<const StreamBuffer> list) {
    checksum.word(list.size());
    for (size_t j=0;j<list.size();++j) ZERO_CHECK(buffer(name+"."+std::to_string(j),list[j]));
    return {};
  }
  [[nodiscard]] Status finish() {
    ZERO_CHECK(raw("checksum",{reinterpret_cast<const uint8_t*>(&checksum.value),8}));
    return writer_.finish();
  }
  Checksum checksum;

 private:
  [[nodiscard]] Status raw(const std::string& name, std::span<const uint8_t> bytes) {
    ZERO_CHECK(writer_.begin(name,bytes.size()));
    for (size_t done=0;done<bytes.size();done+=checkpoint_piece)
      ZERO_CHECK(writer_.append(bytes.subspan(done,std::min(checkpoint_piece,bytes.size()-done))));
    return {};
  }
  // Pieces are multiples of 8 bytes except the last, so the checksum matches Checksum::bytes() of the whole.
  [[nodiscard]] Status buffer(const std::string& name, const StreamBuffer& source) {
    checksum.word(source.size);
    ZERO_CHECK(writer_.begin(name,source.size));
    const size_t step=source.fill?staging_.size()&~size_t(7):checkpoint_piece;
    if (source.size && !step) return failure("a streamed checkpoint needs a staging buffer of at least 8 bytes");
    if (!source.fill && source.host.size()!=source.size) return failure("checkpoint buffer size mismatch",ErrorCode::internal);
    for (size_t done=0;done<source.size;done+=step) {
      const size_t count=std::min(step,source.size-done);
      std::span<const uint8_t> bytes=source.fill?staging_.first(count):source.host.subspan(done,count);
      if (source.fill) ZERO_CHECK(source.fill(done,staging_.first(count)));
      checksum.feed(bytes);
      ZERO_CHECK(writer_.append(bytes));
    }
    return {};
  }
  Qwen4StateWriter& writer_;
  std::span<uint8_t> staging_;
};

// The file's sections by name.
struct Sections {
  Qwen4StateReader& reader;
  std::map<std::string,const Qwen4StateSection*> named;
  [[nodiscard]] Result<std::vector<uint32_t>> words(const std::string& name) {
    const auto found=named.find(name);
    if (found==named.end() || found->second->size%4 || found->second->size>(128u<<20)) return std::vector<uint32_t>{};
    std::vector<uint32_t> out(size_t(found->second->size/4));
    ZERO_CHECK(reader.read(*found->second,0,{reinterpret_cast<uint8_t*>(out.data()),out.size()*4}));
    return out;
  }
  // "name.0", "name.1", ... as long as they go, in one allocation.
  [[nodiscard]] Result<std::vector<HostBytes>> numbered(const std::string& name, const HostAlloc& memory) {
    std::vector<const Qwen4StateSection*> found;
    std::vector<size_t> sizes;
    for (size_t j=0;named.contains(name+"."+std::to_string(j));++j) {
      found.push_back(named.at(name+"."+std::to_string(j)));
      sizes.push_back(size_t(found.back()->size));
    }
    ZERO_ASSIGN(out,host_block(sizes,memory));
    for (size_t j=0;j<out.size();++j)
      for (size_t done=0;done<out[j].size();done+=checkpoint_piece)
        ZERO_CHECK(reader.read(*found[j],done,out[j].span().subspan(done,std::min(checkpoint_piece,out[j].size()-done))));
    return out;
  }
};
}

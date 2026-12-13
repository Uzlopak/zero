#include "runner/weights.hpp"
#include "core/loading_progress.hpp"
#include "core/startup_trace.hpp"
#include "format/q8_codec.hpp"
#include "format/qwen4_decode.hpp"
#include "layers/dense.hpp"

#include <algorithm>
#include <cstring>
#include <optional>
#include <vector>

namespace zero {
Qwen4ZeWeights::Qwen4ZeWeights(ZeContext& context, const GgufFile& file)
    : context_(context), arena_(context), file_(file) {
  for (const auto& t:file.tensors()) tensors_.emplace(t.name,&t);
}

Result<std::span<const uint8_t>> Qwen4ZeWeights::source(const std::string& name, GgufType type, size_t rows,
                                                        size_t width) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen4: missing tensor "+name);
  const auto& t=*found->second;
  ZERO_ASSIGN(row,qwen4_row_bytes(type,width));
  if (t.type!=type || (row && rows>SIZE_MAX/row) || t.byte_size!=rows*row || t.byte_offset>file_.mapped_size() ||
      t.byte_size>file_.mapped_size()-t.byte_offset)
    return failure("Qwen4: unsupported format or size of "+name,ErrorCode::unsupported);
  return std::span<const uint8_t>(file_.data()+t.byte_offset,t.byte_size);
}

Result<const ZeBuffer*> Qwen4ZeWeights::upload(std::span<const uint8_t> bytes) {
  StartupScope uploading("Upload weights");
  uploading.add({.uploaded_bytes=bytes.size()});
  constexpr size_t chunk=64u<<20;
  if (!staging_.size()) { ZERO_ASSIGN(staging,ZeBuffer::create(context_,chunk)); staging_=std::move(staging); }
  ZERO_ASSIGN(buffer,arena_.take(bytes.size()));
  for (size_t at=0;at<bytes.size();at+=chunk) {
    const size_t count=std::min(chunk,bytes.size()-at);
    std::memcpy(staging_.mapped(),bytes.data()+at,count);
    ZERO_CHECK(context_.copy(static_cast<char*>(buffer.mapped())+at,staging_.mapped(),count));
  }
  total_+=bytes.size();
  buffer.mark_weights();
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Result<const ZeBuffer*> Qwen4ZeWeights::plain(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  ZERO_ASSIGN(buffer,upload(raw));
  ZERO_CHECK(file_.discard_source_pages(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::grouped(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  if (type!=GgufType::Q4_K && type!=GgufType::IQ4_XS) return failure("Qwen4: no grouped layout for "+name);
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  std::optional<StartupScope> repacking;
  repacking.emplace("Repack weights");
  std::vector<uint8_t> mixed(raw.size());
  ZERO_CHECK(type==GgufType::Q4_K?qwen4_ze_interleave_q4k(raw,rows,width,mixed)
                                 :qwen4_ze_interleave_iq4xs(raw,rows,width,mixed));
  repacking.reset();
  ZERO_ASSIGN(buffer,upload(mixed));
  ZERO_CHECK(file_.discard_source_pages(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::packed(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  ZERO_ASSIGN(from,qwen4_row_bytes(type,256));
  ZERO_ASSIGN(to,qwen4_ze_block_bytes(type));
  const ZeBuffer* buffer=nullptr;
  if (from==to) {
    ZERO_ASSIGN(copied,upload(raw));
    buffer=copied;
  } else {
    std::vector<uint8_t> padded(raw.size()/from*to);
    StartupScope repacking("Repack weights");
    ZERO_CHECK(qwen4_ze_pack(type,raw,padded));
    repacking.finish();
    ZERO_ASSIGN(copied,upload(padded));
    buffer=copied;
  }
  ZERO_CHECK(file_.discard_source_pages(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<Qwen4ZeQ8> Qwen4ZeWeights::q8(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) {
    const auto scales=named_.find(name+"#scales");
    if (scales==named_.end()) return failure("Qwen4: "+name+" was loaded in another format");
    return Qwen4ZeQ8{it->second,scales->second};
  }
  ZERO_ASSIGN(raw,source(name,GgufType::Q8_0,rows,width));
  std::optional<StartupScope> repacking;
  repacking.emplace("Repack weights");
  ZERO_ASSIGN(split,pack_q8_rows(raw));
  repacking.reset();
  const auto bytes=[](const std::vector<uint32_t>& v) {
    return std::span(reinterpret_cast<const uint8_t*>(v.data()),v.size()*4);
  };
  ZERO_ASSIGN(words,upload(bytes(split.payload)));
  ZERO_ASSIGN(scales,upload(bytes(split.scales)));
  ZERO_CHECK(file_.discard_source_pages(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=words;
  named_[name+"#scales"]=scales;
  return Qwen4ZeQ8{words,scales};
}

Result<const ZeBuffer*> Qwen4ZeWeights::widened(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,GgufType::F16,rows,width));
  std::vector<float> values(rows*width);
  std::optional<StartupScope> repacking;
  repacking.emplace("Repack weights");
  ZERO_CHECK(qwen4_decode_row(GgufType::F16,raw,values));
  repacking.reset();
  ZERO_ASSIGN(buffer,upload({reinterpret_cast<const uint8_t*>(values.data()),values.size()*4}));
  ZERO_CHECK(file_.discard_source_pages(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::state(const std::string& name, size_t bytes) {
  if (const auto it=named_.find(name);it!=named_.end()) {
    if (it->second->size()!=bytes) return failure("Qwen4: state "+name+" was made at another size");
    return it->second;
  }
  ZERO_ASSIGN(buffer,zeros(bytes));
  named_[name]=buffer;
  states_.emplace_back(name,buffer);
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::cache(const std::string& name) const {
  const auto it=named_.find(name);
  if (it==named_.end()) return failure("Qwen4: no state "+name);
  return it->second;
}

Result<const ZeBuffer*> Qwen4ZeWeights::zeros(size_t bytes) {
  ZERO_ASSIGN(buffer,arena_.take(bytes));
  total_+=bytes;
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}
}

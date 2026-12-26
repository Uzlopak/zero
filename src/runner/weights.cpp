#include "runner/weights.hpp"
#include "core/loading_progress.hpp"
#include "format/q8_codec.hpp"
#include "format/gguf_decode.hpp"
#include "layers/dense.hpp"

#include <algorithm>
#include <cstring>

namespace zero {
Qwen4ZeWeights::Qwen4ZeWeights(ZeContext& context, const GgufFile& file, size_t staging, ZeArena&& arena, ZeArena&& weights)
    : context_(context), arena_(std::move(arena)), weights_(std::move(weights)), file_(file),
      staging_(staging) {
  for (const auto& t:file.tensors()) tensors_.emplace(t.name,&t);
}

Result<std::unique_ptr<Qwen4ZeWeights>> Qwen4ZeWeights::create(ZeContext& context, const GgufFile& file, size_t staging) {
  ZERO_ASSIGN(arena,ZeArena::create(context));
  ZERO_ASSIGN(weights,ZeArena::create(context,size_t(64)<<20,ZeMemory::device_unfilled));
  return std::unique_ptr<Qwen4ZeWeights>(new Qwen4ZeWeights(context,file,staging,std::move(arena),std::move(weights)));
}

Result<std::span<const uint8_t>> Qwen4ZeWeights::source(const std::string& name, GgufType type, size_t rows,
                                                        size_t width) {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen4: missing tensor "+name);
  const auto& t=*found->second;
  ZERO_ASSIGN(row,gguf_row_bytes(type,width));
  if (t.type!=type || (row && rows>SIZE_MAX/row) || t.byte_size!=rows*row || t.byte_offset>file_.mapped_size() ||
      t.byte_size>file_.mapped_size()-t.byte_offset)
    return failure("Qwen4: unsupported format or size of "+name,ErrorCode::unsupported);
  ZERO_CHECK(open_reader());
  return reader_->get({t.byte_offset,t.byte_size});
}

Status Qwen4ZeWeights::open_reader() {
  if (reader_) return {};
  // Large resident tensors already queue many SSD requests per 4 MiB read.
  ZERO_ASSIGN(reader,ReadAhead::create(file_.descriptor(),experts()?0:kModelReadWorkers));
  reader_.emplace(std::move(reader));
  return {};
}

Result<ExpertPlanes> Qwen4ZeWeights::expert_planes(const Qwen4Config& c,uint32_t layer,bool scalar) {
  if (layer>=c.layers) return failure("Qwen4: expert layer out of range");
  if (auto* cache=experts()) return cache->planes(layer,scalar);
  const auto p="blk."+std::to_string(layer)+".";
  const size_t rows=size_t(c.experts)*c.expert_width;
  ZERO_ASSIGN(gate,grouped(p+"ffn_gate_exps.weight",GgufType::IQ4_XS,rows,c.hidden));
  ZERO_ASSIGN(up,grouped(p+"ffn_up_exps.weight",GgufType::IQ4_XS,rows,c.hidden));
  ZERO_ASSIGN(down,grouped(p+"ffn_down_exps.weight",GgufType::Q4_K,size_t(c.experts)*c.hidden,c.expert_width));
  return ExpertPlanes{gate,up,down};
}

Status Qwen4ZeWeights::read_ahead(const std::string& prefix) {
  std::vector<FileRange> ranges;
  for (const auto& t:file_.tensors())
    if (t.name.starts_with(prefix) && t.byte_size && !named_.contains(t.name) &&
        !(experts() && t.name.ends_with("_exps.weight")))
      ranges.push_back({t.byte_offset,t.byte_size});
  if (ranges.empty()) return {};
  ZERO_CHECK(open_reader());
  return reader_->ahead(ranges);
}

Result<const ZeBuffer*> Qwen4ZeWeights::copied(std::span<const uint8_t> bytes) {
  return upload(bytes.size(),1,[bytes](size_t at,std::span<uint8_t> out)->Status {
    std::memcpy(out.data(),bytes.data()+at,out.size());
    return {};
  });
}

Result<const ZeBuffer*> Qwen4ZeWeights::plain(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) {
    if (type==GgufType::F32 && (width>SIZE_MAX/4 || (width && rows>SIZE_MAX/(4*width)) ||
                                it->second->size()!=rows*width*4))
      return failure("Qwen4: "+name+" was loaded in another format or shape");
    return it->second;
  }
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  ZERO_ASSIGN(buffer,copied(raw));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::router(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,GgufType::F32,rows,width));
  // All router kernels share one layout. Even one nonzero low bit requires
  // the original FP32 words, including subnormals and NaN payloads.
  bool compact=width%128==0;
  for (size_t i=0;compact && i<raw.size();i+=4) compact=!raw[i] && !raw[i+1];
  const auto high_words=[raw](size_t at,std::span<uint8_t> out)->Status {
    for (size_t i=0;i<out.size();i+=2) std::memcpy(out.data()+i,raw.data()+2*(at+i)+2,2);
    return {};
  };
  ZERO_ASSIGN(buffer,compact?upload(raw.size()/2,2,high_words):copied(raw));
  named_[name]=buffer;
  LoadingProgress::advance(raw.size());
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::grouped(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  if (type!=GgufType::Q4_K && type!=GgufType::IQ4_XS) return failure("Qwen4: no grouped layout for "+name);
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  ZERO_ASSIGN(block,gguf_row_bytes(type,256));
  const size_t row_bytes=width/256*block;
  if (!row_bytes || width%256 || rows%8) return failure("Qwen4: unsupported interleave shape of "+name);
  const size_t unit=type==GgufType::IQ4_XS?1088:row_bytes*8;
  ZERO_ASSIGN(buffer,upload(raw.size(),unit,[&](size_t at,std::span<uint8_t> out) {
    if (type==GgufType::IQ4_XS) return qwen4_ze_iq4xs_slice(raw,rows,width,at,out);
    return qwen4_ze_interleave_q4k(raw.subspan(at,out.size()),out.size()/row_bytes,width,out);
  }));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::interleaved(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,GgufType::Q5_K,rows,width));
  const size_t row_bytes=width/256*176;
  if (!row_bytes || width%256 || rows%8) return failure("Qwen4: unsupported interleave shape of "+name);
  ZERO_ASSIGN(buffer,upload(raw.size(),row_bytes*8,[&](size_t at,std::span<uint8_t> out) {
    return qwen4_ze_interleave_q5k(raw.subspan(at,out.size()),out.size()/row_bytes,width,out);
  }));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::packed(const std::string& name, GgufType type, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,type,rows,width));
  ZERO_ASSIGN(from,gguf_row_bytes(type,256));
  ZERO_ASSIGN(to,qwen4_ze_block_bytes(type));
  const ZeBuffer* buffer=nullptr;
  if (from==to) {
    ZERO_ASSIGN(made,copied(raw));
    buffer=made;
  } else {
    if (raw.size()%from) return failure("Qwen4: "+name+" is not whole blocks");
    ZERO_ASSIGN(made,upload(raw.size()/from*to,to,[&](size_t at,std::span<uint8_t> out) {
      return qwen4_ze_pack(type,raw.subspan(at/to*from,out.size()/to*from),out);
    }));
    buffer=made;
  }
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
  // A block is 34 bytes: 32 of payload words, and one half of a scale word.
  const size_t blocks=raw.size()/34;
  ZERO_ASSIGN(words,upload(blocks*32,32,[&](size_t at,std::span<uint8_t> out) {
    return pack_q8_interleaved_payload(raw,width,at/32,out);
  }));
  ZERO_ASSIGN(scales,upload((blocks+1)/2*4,4,[&](size_t at,std::span<uint8_t> out) {
    const size_t first=at/4*68;
    return pack_q8_scales(raw.subspan(first,std::min(out.size()/4*68,raw.size()-first)),out);
  }));
  LoadingProgress::advance(raw.size());
  named_[name]=words;
  named_[name+"#scales"]=scales;
  return Qwen4ZeQ8{words,scales};
}

Result<Qwen4ZeQ8> Qwen4ZeWeights::q8_tiled(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) {
    const auto scales=named_.find(name+"#tiled-scales");
    if (scales==named_.end()) return failure("Qwen4: "+name+" was loaded in another format");
    return Qwen4ZeQ8{it->second,scales->second};
  }
  if (!rows || rows%8 || !width || width%256) return failure("Qwen4: unsupported Q8_0 tile shape of "+name);
  ZERO_ASSIGN(raw,source(name,GgufType::Q8_0,rows,width));
  // Upload whole tiles of eight rows: 8*width payload bytes, width/2 scale bytes, 8*width/32*34 bytes in the file.
  const size_t tile=8*width, tile_scales=width/2, from=width/4*34;
  ZERO_ASSIGN(words,upload(rows*width,tile,[&](size_t at,std::span<uint8_t> out) {
    return pack_q8_tiled_payload(raw.subspan(at/tile*from,out.size()/tile*from),width,out);
  }));
  ZERO_ASSIGN(scales,upload(rows*width/16,tile_scales,[&](size_t at,std::span<uint8_t> out) {
    return pack_q8_tiled_scales(raw.subspan(at/tile_scales*from,out.size()/tile_scales*from),width,out);
  }));
  LoadingProgress::advance(raw.size());
  named_[name]=words;
  named_[name+"#tiled-scales"]=scales;
  return Qwen4ZeQ8{words,scales};
}

Result<const ZeBuffer*> Qwen4ZeWeights::widened(const std::string& name, size_t rows, size_t width) {
  if (const auto it=named_.find(name);it!=named_.end()) return it->second;
  ZERO_ASSIGN(raw,source(name,GgufType::F16,rows,width));
  ZERO_ASSIGN(buffer,upload(rows*width*4,4,[&](size_t at,std::span<uint8_t> out) {
    // Slots are 64-byte aligned and the ranges start on whole values.
    return gguf_decode_row(GgufType::F16,raw.subspan(at/2,out.size()/2),
                            {reinterpret_cast<float*>(out.data()),out.size()/4});
  }));
  LoadingProgress::advance(raw.size());
  named_[name]=buffer;
  return buffer;
}

Result<const ZeBuffer*> Qwen4ZeWeights::state(const std::string& name, size_t bytes) {
  if (const auto it=named_.find(name);it!=named_.end()) {
    if (it->second->size()!=bytes) return failure("Qwen4: state "+name+" was made at another size");
    return it->second;
  }
  const StateRows rows=positions_?qwen4_state_rows(name,bytes,positions_,blocks_,pool_):StateRows{};
  const ZeBuffer* buffer=nullptr;
  if (rows.row) {
    ZERO_ASSIGN(memory,ZePagedMemory::sequence(context_,bytes));
    // Level Zero binds pointer arguments while recording: establish device backing before that binding.
    ZERO_CHECK(memory->commit(std::min<size_t>(bytes,1)));
    buffer=&memory->buffer();
    paged_.push_back({rows,std::move(memory),KvCopyPin::attention(name)});
  } else { ZERO_ASSIGN(made,zeros(bytes));buffer=made; }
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

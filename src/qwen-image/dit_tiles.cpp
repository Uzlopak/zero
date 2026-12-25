#include "core/parallel.hpp"
#include "qwen-image/dit_tiles.hpp"
#include <bit>
#include <cstring>

namespace zero::qwen_image {
namespace {
float half(const uint8_t* at) {
  uint16_t bits;
  std::memcpy(&bits,at,2);
  return static_cast<float>(std::bit_cast<_Float16>(bits));
}

// One row's 256-column block into lane `lane` of row tile `tile`; `to` is the block's first 32 columns, `size` dwords a piece.
void tile_block(const uint8_t* at, bool five, size_t tile, size_t lane, uint32_t* to, size_t size) {
  // d, dmin (FP16), then eight 6-bit scales and eight 6-bit minima packed in 12 bytes: the first four of each keep their
  // low six bits in a byte, whose top two bits belong to the last four.
  const float d=half(at), dmin=half(at+2);
  const uint8_t *s=at+4, *bits=at+16, *nibbles=at+(five?48:16);
  for (size_t j=0;j<8;++j, to+=size) {
    const uint32_t scale=j<4?s[j]&63u:(s[4+j]&15u)|((s[j-4]>>6)<<4), minimum=j<4?s[4+j]&63u:(s[4+j]>>4)|((s[j]>>6)<<4);
    const float step=d*float(scale), low=-(dmin*float(minimum));
    std::memcpy(to+256+tile*16+lane,&step,4);
    std::memcpy(to+264+tile*16+lane,&low,4);
    // Columns 32j.. and the next 32 share 32 bytes: the even piece has the low nibbles.
    const uint8_t* n=nibbles+j/2*32;
    const uint32_t shift=4*(j&1);
    for (size_t q=0;q<4;++q) {
      uint32_t first, second;
      std::memcpy(&first,n+(five?4*q:8*q),4);
      std::memcpy(&second,n+(five?4*q+16:8*q+4),4);
      first=(first>>shift)&0x0f0f0f0fu;
      second=(second>>shift)&0x0f0f0f0fu;
      if (five) first|=second<<4;
      else {
        // Four bytes with a nibble each to 16 bits.
        const auto close=[](uint32_t v) { v=(v|v>>4)&0x00ff00ffu; return (v|v>>8)&0xffffu; };
        first=close(first)|close(second)<<16;
      }
      to[tile*32+q*8+lane]=first;
    }
    if (!five) continue;
    uint32_t word=0;
    for (size_t e=0;e<8;++e) {
      uint32_t four;
      std::memcpy(&four,bits+4*e,4);
      word|=((four>>j)&0x01010101u)<<e;
    }
    to[384+tile*8+lane]=word;
  }
}

// One row's 32-column Q8_0 block into lane `lane` of row tile `tile`.
void tile_q8_block(const uint8_t* at, size_t tile, size_t lane, uint32_t* to) {
  to+=tile/4*288;
  const float scale=half(at);
  std::memcpy(to+256+tile%4*8+lane,&scale,4);
  for (size_t q=0;q<8;++q) std::memcpy(to+tile%4*64+q*8+lane,at+2+4*q,4);
}

// Bytes of a block of a row, its columns, and the dwords of 64 rows and 32 columns tiled.
struct Layout { size_t bytes, columns, size; };
Layout layout(GgufType type) {
  return type==GgufType::Q8_0?Layout{34,32,576}:type==GgufType::Q5_K?Layout{176,256,448}:Layout{144,256,384};
}

template<class Row> Result<TiledShape> tile(GgufType type, uint32_t rows, uint32_t columns, std::span<uint32_t> out, Row row) {
  const auto [bytes,block,size]=layout(type);
  const size_t blocks=columns/block, pieces=columns/32, words=size_t(rows/64)*pieces*size;
  if (words>out.size()) return failure("Qwen-Image: the tiled weight does not fit",ErrorCode::validation);
  ZERO_CHECK(parallel_ranges(rows/64,1,[&](size_t first,size_t last)->Status {
    for (size_t r=first;r<last;++r)
      for (size_t i=0;i<64;++i) {
        const uint8_t* from=row(r,i);
        for (size_t b=0;b<blocks;++b) {
          uint32_t* to=out.data()+(r*pieces+b*(block/32))*size;
          if (type==GgufType::Q8_0) tile_q8_block(from+b*bytes,i/8,i%8,to);
          else tile_block(from+b*bytes,type==GgufType::Q5_K,i/8,i%8,to,size);
        }
      }
    return {};
  }));
  return TiledShape{rows,columns,type,words};
}

Status check(const Matrix& w) {
  if (w.type!=GgufType::Q4_K && w.type!=GgufType::Q5_K && w.type!=GgufType::Q8_0)
    return failure("Qwen-Image: the DiT kernels take Q4_K, Q5_K and Q8_0 weights",ErrorCode::unsupported);
  const auto [bytes,block,size]=layout(w.type);
  if (!w.rows || w.rows%64 || !w.columns || w.columns%block || w.raw.size()!=size_t(w.rows)*(w.columns/block)*bytes)
    return failure("Qwen-Image: bad weight shape for tiling",ErrorCode::validation);
  return {};
}
}

size_t tiled_words(const Matrix& w, size_t parts) {
  if (w.type!=GgufType::Q4_K && w.type!=GgufType::Q5_K && w.type!=GgufType::Q8_0) return 0;
  return w.rows*parts/64*(w.columns/32)*layout(w.type).size;
}

namespace {
Status check_parts(std::span<const Matrix* const> parts) {
  if (parts.empty()) return failure("Qwen-Image: no weight to tile",ErrorCode::validation);
  const Matrix& w=*parts[0];
  for (const Matrix* part:parts) {
    ZERO_CHECK(check(*part));
    if (part->type!=w.type || part->rows!=w.rows || part->columns!=w.columns)
      return failure("Qwen-Image: q, k and v differ in type or shape",ErrorCode::unsupported);
  }
  return {};
}

Status check_gate_up(const Matrix& w) {
  ZERO_CHECK(check(w));
  if (w.rows%128) return failure("Qwen-Image: the MLP's width is not a multiple of 64",ErrorCode::unsupported);
  return {};
}

// A fresh vector for the tiles, filled by `into`.
template<class Into> Result<TiledWeight> owned(size_t words, Into into) {
  std::vector<uint32_t> out(words);
  ZERO_ASSIGN(shape,into(std::span<uint32_t>(out)));
  return TiledWeight{shape.rows,shape.columns,shape.type,std::move(out)};
}
}

Result<TiledShape> tile_weight(std::span<const Matrix* const> parts, std::span<uint32_t> out) {
  ZERO_CHECK(check_parts(parts));
  const Matrix& w=*parts[0];
  const size_t row_bytes=w.raw.size()/w.rows, tiles=w.rows/64;
  return tile(w.type,static_cast<uint32_t>(w.rows*parts.size()),w.columns,out,[&](size_t r,size_t i) {
    return parts[r/tiles]->raw.data()+(r%tiles*64+i)*row_bytes;
  });
}

Result<TiledWeight> tile_weight(std::span<const Matrix* const> parts) {
  ZERO_CHECK(check_parts(parts));
  return owned(tiled_words(*parts[0],parts.size()),[&](std::span<uint32_t> out) { return tile_weight(parts,out); });
}

Result<TiledShape> tile_gate_up(const Matrix& w, std::span<uint32_t> out) {
  ZERO_CHECK(check_gate_up(w));
  const size_t row_bytes=w.raw.size()/w.rows;
  return tile(w.type,w.rows,w.columns,out,[&](size_t r,size_t i) {
    return w.raw.data()+((i<32?0:w.rows/2)+r*32+i%32)*row_bytes;
  });
}

Result<TiledWeight> tile_gate_up(const Matrix& w) {
  ZERO_CHECK(check_gate_up(w));
  return owned(tiled_words(w),[&](std::span<uint32_t> out) { return tile_gate_up(w,out); });
}

Result<size_t> tile_q8(const Matrix& w, std::span<uint32_t> out) {
  const size_t blocks=w.columns/32;
  if (w.type!=GgufType::Q8_0) return failure("Qwen-Image: the text encoder kernels take Q8_0 weights",ErrorCode::unsupported);
  if (!w.rows || w.rows%16 || !blocks || w.columns%32 || w.raw.size()!=size_t(w.rows)*blocks*34)
    return failure("Qwen-Image: bad weight shape for tiling",ErrorCode::validation);
  const size_t words=size_t(w.rows/16)*blocks*144;
  if (words>out.size()) return failure("Qwen-Image: the tiled weight does not fit",ErrorCode::validation);
  ZERO_CHECK(parallel_ranges(w.rows/16,2,[&](size_t first,size_t last)->Status {
    for (size_t r=first;r<last;++r)
      for (size_t b=0;b<blocks;++b) {
        uint32_t* to=out.data()+(r*blocks+b)*144;
        for (size_t row=0;row<16;++row) {
          const uint8_t* from=w.raw.data()+((r*16+row)*blocks+b)*34;
          const float scale=half(from);
          std::memcpy(to+row,&scale,4);
          for (size_t d=0;d<8;++d) std::memcpy(to+16+row/8*64+d*8+row%8,from+2+d*4,4);
        }
      }
    return {};
  }));
  return words;
}
}

#include "weight_repack_inplace.hpp"
#include <algorithm>
#include <array>
#include <cstring>
#include <vector>

namespace zero {
namespace {
struct Shape { size_t records,record_bytes,flag_words; uint32_t tile_rows; };
using SavedRecord=std::array<uint8_t,68>;
using SavedTile=std::array<uint8_t,544>;
[[nodiscard]] Result<Shape> shape(uint32_t rows,uint32_t blocks,bool gate,bool q8) {
  const uint32_t tile_rows=gate?4:8;
  const size_t record_bytes=q8?68:36;
  const uint64_t row_blocks=uint64_t(rows)*blocks;
  const size_t planes=gate?2:1;
  if (!rows || rows%tile_rows || !blocks || row_blocks>SIZE_MAX/planes/record_bytes)
    return failure("invalid in-place expert shape");
  const size_t records=size_t(row_blocks)*planes;
  return Shape{records,record_bytes,(records+63)/64,tile_rows};
}
size_t source_record(size_t destination,uint32_t rows,uint32_t blocks,uint32_t tile_rows) {
  const size_t tile=destination/8,column=destination%8;
  const size_t row=(tile/blocks)*tile_rows+column%tile_rows+(column/tile_rows)*rows;
  return row*blocks+tile%blocks;
}
void pack_tile(uint8_t* output,const uint8_t* records,bool q8) {
  for (size_t column=0;column<8;++column) {
    const auto* source=records+column*(q8?68:36);
    if (q8) {
      std::memcpy(output+column*4,source,2);
      std::memcpy(output+column*4+2,source+34,2);
      for (size_t panel=0;panel<4;++panel)
        std::memcpy(output+32+panel*128+column*16,source+(panel/2)*34+2+(panel%2)*16,16);
    } else {
      std::memcpy(output+column*4,source,4);
      for (size_t panel=0;panel<4;++panel) for (size_t pair=0;pair<4;++pair) {
        const auto lo=source[4+panel*8+pair*2],hi=source[5+panel*8+pair*2];
        const size_t destination=32+panel*64+column*8+pair;
        output[destination]=uint8_t((lo&15)|((hi&15)<<4));
        output[destination+4]=uint8_t((lo>>4)|(hi&0xf0));
      }
    }
  }
}
}
Result<size_t> xmx_inplace_scratch_bytes(uint32_t rows,uint32_t blocks,bool gate,bool q8) {
  ZERO_ASSIGN(s,shape(rows,blocks,gate,q8));
  return s.flag_words*sizeof(uint64_t)+sizeof(SavedRecord)+sizeof(SavedTile);
}
Status repack_xmx_in_place(std::span<uint8_t> raw,uint32_t rows,uint32_t blocks,
    uint32_t experts,bool gate,bool q8) {
  ZERO_ASSIGN(s,shape(rows,blocks,gate,q8));
  const size_t expert_bytes=s.records*s.record_bytes;
  if (!experts || expert_bytes>SIZE_MAX/experts || raw.size()!=expert_bytes*experts)
    return failure("in-place expert tensor byte count differs from shape");
  std::vector<uint64_t> visited(s.flag_words);
  SavedRecord saved{};
  SavedTile tile{};
  for (uint32_t expert=0;expert<experts;++expert) {
    auto* data=raw.data()+size_t(expert)*expert_bytes;
    std::ranges::fill(visited,0);
    // First permute whole 36/68-byte records into tile-major column order.
    // Each cycle saves its first record before any overwrite; the next source
    // remains untouched until consumed. Indices here count records, not bytes.
    for (size_t first=0;first<s.records;++first) {
      if (visited[first/64]&(uint64_t(1)<<(first%64))) continue;
      std::memcpy(saved.data(),data+first*s.record_bytes,s.record_bytes);
      size_t current=first;
      for (;;) {
        visited[current/64]|=uint64_t(1)<<(current%64);
        const auto next=source_record(current,rows,blocks,s.tile_rows);
        if (next==first) {
          std::memcpy(data+current*s.record_bytes,saved.data(),s.record_bytes);
          break;
        }
        std::memcpy(data+current*s.record_bytes,data+next*s.record_bytes,s.record_bytes);
        current=next;
      }
    }
    // All eight source records of a tile are now contiguous. Snapshot them
    // before distributing scales/panels into that same tile's final bytes.
    const size_t tile_bytes=8*s.record_bytes;
    for (size_t offset=0;offset<expert_bytes;offset+=tile_bytes) {
      std::memcpy(tile.data(),data+offset,tile_bytes);
      pack_tile(data+offset,tile.data(),q8);
    }
  }
  return {};
}
}

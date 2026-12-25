#pragma once
// The host side of the new layouts: shipped ones in, new ones out.
#include "core/parallel.hpp"
#include "core/test_support.hpp"
#include "qwen-image/config.hpp"
#include <bit>
#include <cstring>
#include <vector>

namespace zero::studio {
// dit_pack's words (m16 tokens, k / 32 blocks: scales, sums, then per 8 tokens and block 64 dwords high, 64 low) <->
// per 16 tokens and block 288 dwords: 16 scales, 16 sums, then high and low bytes of tokens 0-3, 8-11, 4-7, 12-15.
inline size_t packed_at(size_t token) { return 32+((token>>2)&1)*128+((token>>3)&1)*64+(token&3)*8; }
template<bool to_new> std::vector<uint32_t> convert_words(const std::vector<uint32_t>& from, size_t m, size_t k) {
  const size_t m16=(m+15)/16*16, blocks=k/32;
  std::vector<uint32_t> to(m16*blocks*18);
  test_require(from.size()>=to.size(),"words are too short");
  test_ok(parallel_ranges(m16,16,[&](size_t first,size_t last)->Status {
    for (size_t t=first;t<last;++t)
      for (size_t b=0;b<blocks;++b) {
        const size_t tile=(t/16*blocks+b)*288;
        const size_t pairs[4][3]={{b*m16+t,tile+t%16,1},{(blocks+b)*m16+t,tile+16+t%16,1},
            {2*m16*blocks+(t/8*blocks+b)*128+t%8*8,tile+packed_at(t%16),8},{2*m16*blocks+(t/8*blocks+b)*128+64+t%8*8,tile+packed_at(t%16)+32,8}};
        for (const auto& p:pairs) std::memcpy(to.data()+p[to_new?1:0],from.data()+p[to_new?0:1],p[2]*4);
      }
    return {};
  }));
  return to;
}
// Q4_K or Q5_K rows for 64-row threads: per 64 rows and 32 columns 384 dwords: per 8 rows 32 of nibbles (dword q * 8 + l of row l: low
// nibbles columns 8q..8q+3, high ones 8q+4..8q+7), then per 8 rows step[8] and -minimum[8]. Q5_K: 448 dwords, the last 64 per
// 8 rows a register of fifth bits (dword = row, bit e of byte b = column 4e + b). `order` names the rows.
// Nibbles::direct: nibble i of a dword is column 8q + i, the order dpasw takes as u4. Nibbles::halves: the low nibbles are columns
// 4q..4q+3, the high ones 4q+16..4q+19, so two registers at a time unpack into two (Q5_K, whose fifth bits have to be added).
enum class Nibbles { pairs, direct, halves };
template<class Order> std::vector<uint32_t> tiles64(const qwen_image::Matrix& w, Order order, Nibbles nibbles=Nibbles::pairs) {
  const bool five=w.type==GgufType::Q5_K;
  const size_t blocks=w.columns/256, groups=w.columns/32, bytes=five?176:144, size=five?448:384;
  std::vector<uint32_t> out(size_t(w.rows/64)*groups*size);
  test_ok(parallel_ranges(w.rows/64,1,[&](size_t first,size_t last)->Status {
    for (size_t r=first;r<last;++r)
      for (size_t c=0;c<8;++c)
        for (size_t l=0;l<8;++l) {
          const uint8_t* row=w.raw.data()+size_t(order(r,c*8+l))*blocks*bytes;
          for (size_t b=0;b<blocks;++b) {
            const uint8_t* at=row+b*bytes; uint16_t half[2]; uint8_t s[12]; std::memcpy(half,at,4); std::memcpy(s,at+4,12);
            const float d=float(std::bit_cast<_Float16>(half[0])), dmin=float(std::bit_cast<_Float16>(half[1]));
            for (size_t j=0;j<8;++j) {
              const uint32_t scale=j<4?s[j]&63u:(s[8+j-4]&15u)|((s[j-4]>>6)<<4), minimum=j<4?s[4+j]&63u:(s[8+j-4]>>4)|((s[4+j-4]>>6)<<4);
              uint32_t* to=out.data()+(r*groups+b*8+j)*size;
              const float step=d*float(scale), low=-(dmin*float(minimum));
              std::memcpy(to+256+c*16+l,&step,4); std::memcpy(to+256+c*16+8+l,&low,4);
              if (five) { uint32_t word=0; for (size_t i=0;i<32;++i) word|=uint32_t((at[16+i]>>j)&1)<<(8*(i%4)+i/4); to[384+c*8+l]=word; }
              const uint8_t* n=at+(five?48:16)+j/2*32;  // sub-blocks j and j ^ 1 share 32 bytes, the even one in the low nibbles
              for (size_t q=0;q<4;++q) {
                uint32_t word=0;
                const bool halves=nibbles==Nibbles::halves;
                for (size_t i=0;i<4;++i) { const uint32_t lo=(n[(halves?4:8)*q+i]>>(4*(j&1)))&15u, hi=(n[halves?4*q+16+i:8*q+4+i]>>(4*(j&1)))&15u; word|=nibbles==Nibbles::direct ? lo<<(4*i)|hi<<(16+4*i) : (lo|hi<<4)<<(8*i); }
                to[c*32+q*8+l]=word;
              }
            }
          }
        }
    return {};
  }));
  return out;
}
// Q4_K rows for threads of 64 rows, 38 bytes a column: the nibbles as in tiles64 with Nibbles::direct (256 dwords per 32 columns), then per
// 64 columns 64 dwords (row: scale and minimum of the first 32 columns, of the second, a byte each), then per 256 columns
// d[32] -dmin[32] of rows 0-31 and the same of rows 32-63.
template<class Order> std::vector<uint32_t> tiles64_bytes(const qwen_image::Matrix& w, Order order) {
  const size_t blocks=w.columns/256, size=w.columns/32*304;
  std::vector<uint32_t> out(size_t(w.rows/64)*size);
  test_ok(parallel_ranges(w.rows/64,1,[&](size_t first,size_t last)->Status {
    for (size_t r=first;r<last;++r) for (size_t row=0;row<64;++row) {
      const uint8_t* from=w.raw.data()+size_t(order(r,row))*blocks*144;
      uint32_t *nibbles=out.data()+r*size, *scales=nibbles+size_t(w.columns)*8, *factors=scales+size_t(w.columns);
      for (size_t b=0;b<blocks;++b) {
        const uint8_t* at=from+b*144; uint16_t half[2]; uint8_t s[12]; std::memcpy(half,at,4); std::memcpy(s,at+4,12);
        const float d=float(std::bit_cast<_Float16>(half[0])), low=-float(std::bit_cast<_Float16>(half[1]));
        uint32_t* f=factors+b*128+row/32*64+row%32; std::memcpy(f,&d,4); std::memcpy(f+32,&low,4);
        for (size_t j=0;j<8;++j) {
          const uint32_t scale=j<4?s[j]&63u:(s[8+j-4]&15u)|((s[j-4]>>6)<<4), minimum=j<4?s[4+j]&63u:(s[8+j-4]>>4)|((s[4+j-4]>>6)<<4);
          scales[(b*4+j/2)*64+row]|=(scale|minimum<<8)<<(16*(j&1));
          const uint8_t* n=at+16+j/2*32;
          for (size_t q=0;q<4;++q) {
            uint32_t word=0;
            for (size_t i=0;i<4;++i) word|=((n[8*q+i]>>(4*(j&1)))&15u)<<(4*i)|((n[8*q+4+i]>>(4*(j&1)))&15u)<<(16+4*i);
            nibbles[(b*8+j)*256+row/8*32+q*8+row%8]=word;
          }
        }
      }
    }
    return {};
  }));
  return out;
}
// The engine's Q4_K and Q5_K order until commit 0007466f, which the old dit_gemm and dit_qkv read: per 8 rows and 256
// columns a register for each dword of the block, a dword a row.
inline std::vector<uint32_t> rows8(const qwen_image::Matrix& w) {
  const size_t block=w.type==GgufType::Q5_K?176:144, blocks=w.columns/256, dwords=block/4;
  std::vector<uint32_t> out(w.raw.size()/4);
  test_ok(parallel_ranges(w.rows/8,4,[&](size_t first,size_t last)->Status {
    for (size_t tile=first;tile<last;++tile)
      for (size_t b=0;b<blocks;++b) {
        uint32_t* to=out.data()+(tile*blocks+b)*dwords*8;
        for (size_t lane=0;lane<8;++lane) {
          const uint8_t* from=w.raw.data()+((tile*8+lane)*blocks+b)*block;
          for (size_t d=0;d<dwords;++d) std::memcpy(to+d*8+lane,from+d*4,4);
        }
      }
    return {};
  }));
  return out;
}
// Zero what belongs to tokens m and later in dit_pack's words, which nothing reads.
inline void clear_tail(std::vector<uint32_t>& words, size_t m, size_t k) {
  const size_t m16=(m+15)/16*16, blocks=k/32;
  for (size_t t=m;t<m16;++t) for (size_t b=0;b<blocks;++b) {
    words[b*m16+t]=words[(blocks+b)*m16+t]=0;
    uint32_t* at=words.data()+2*m16*blocks+(t/8*blocks+b)*128+t%8*8;
    std::memset(at,0,32); std::memset(at+64,0,32);
  }
}
// dit_qkv's queries [head][query tiles][512 dwords] with the number of tiles rounded up to even.
inline std::vector<uint32_t> even_queries(const std::vector<uint32_t>& q, size_t heads, size_t tiles) {
  const size_t even=(tiles+1)/2*2; std::vector<uint32_t> to(heads*even*512);
  for (size_t h=0;h<heads;++h) std::memcpy(to.data()+h*even*512,q.data()+h*tiles*512,tiles*2048);
  return to;
}
// dit_qkv's keys [head][key tile of 8][8 dim groups][8 keys * 8 dwords] and values [head][group of 16 keys][16 channel tiles]
// [8 channels * 8 dwords] as one stream: [head][group of 16 keys][half of the rows][dim groups * 2 key tiles, channel tiles].
inline std::vector<uint32_t> key_stream(const std::vector<uint32_t>& k, const std::vector<uint32_t>& v, size_t heads, size_t groups) {
  std::vector<uint32_t> to(heads*groups*2048);
  test_require(k.size()>=heads*groups*1024 && v.size()>=heads*groups*1024,"keys are too short");
  for (size_t h=0;h<heads;++h) for (size_t g=0;g<groups;++g) for (size_t half=0;half<2;++half) {
    uint32_t* at=to.data()+((h*groups+g)*2+half)*1024;
    for (size_t d=0;d<8;++d) for (size_t tile=0;tile<2;++tile) std::memcpy(at+(d*2+tile)*32,k.data()+(((h*groups+g)*2+tile)*8+d)*64+half*32,128);
    for (size_t c=0;c<16;++c) std::memcpy(at+512+c*32,v.data()+((h*groups+g)*16+c)*64+half*32,128);
  }
  return to;
}
}

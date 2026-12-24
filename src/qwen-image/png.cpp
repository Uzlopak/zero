#include "qwen-image/png.hpp"
#include <algorithm>
#include <array>
#include <fstream>
#include <string_view>

namespace zero::qwen_image {
namespace {
constexpr auto crc_table=[] {
  std::array<uint32_t,256> table{};
  for (uint32_t n=0;n<256;++n) {
    uint32_t c=n;
    for (int bit=0;bit<8;++bit) c=c&1?0xedb88320u^(c>>1):c>>1;
    table[n]=c;
  }
  return table;
}();

void big_endian(std::vector<uint8_t>& out, uint32_t value) {
  for (int shift=24;shift>=0;shift-=8) out.push_back(static_cast<uint8_t>(value>>shift));
}

void chunk(std::vector<uint8_t>& out, std::string_view type, std::span<const uint8_t> data) {
  big_endian(out,static_cast<uint32_t>(data.size()));
  const size_t start=out.size();
  out.insert(out.end(),type.begin(),type.end());
  out.insert(out.end(),data.begin(),data.end());
  uint32_t crc=0xffffffffu;
  for (size_t i=start;i<out.size();++i) crc=crc_table[(crc^out[i])&255]^(crc>>8);
  big_endian(out,crc^0xffffffffu);
}
}

Result<std::vector<uint8_t>> encode_png(uint32_t width, uint32_t height, std::span<const uint8_t> rgba) {
  constexpr uint32_t limit=16384;
  if (!width || !height || width>limit || height>limit || rgba.size()!=size_t(width)*height*4)
    return failure("PNG: bad image dimensions");
  const size_t row=size_t(width)*4;
  std::vector<uint8_t> raw;
  raw.reserve((row+1)*height);
  for (uint32_t y=0;y<height;++y) {
    raw.push_back(0);  // filter: none
    const auto line=rgba.subspan(y*row,row);
    raw.insert(raw.end(),line.begin(),line.end());
  }
  std::vector<uint8_t> zlib{0x78,0x01};
  for (size_t at=0;at<raw.size();) {
    const size_t size=std::min<size_t>(raw.size()-at,65535);
    const uint16_t length=static_cast<uint16_t>(size), inverse=static_cast<uint16_t>(~length);
    zlib.insert(zlib.end(),{static_cast<uint8_t>(at+size==raw.size()),static_cast<uint8_t>(length),
        static_cast<uint8_t>(length>>8),static_cast<uint8_t>(inverse),static_cast<uint8_t>(inverse>>8)});
    zlib.insert(zlib.end(),raw.begin()+static_cast<std::ptrdiff_t>(at),raw.begin()+static_cast<std::ptrdiff_t>(at+size));
    at+=size;
  }
  uint32_t a=1,b=0;
  for (const uint8_t byte:raw) { a=(a+byte)%65521; b=(b+a)%65521; }
  big_endian(zlib,b<<16|a);
  std::vector<uint8_t> png{0x89,'P','N','G','\r','\n',0x1a,'\n'};
  std::vector<uint8_t> header;
  big_endian(header,width); big_endian(header,height);
  header.insert(header.end(),{8,6,0,0,0});  // 8 bits, RGBA, deflate, adaptive filtering, no interlace
  chunk(png,"IHDR",header);
  chunk(png,"IDAT",zlib);
  chunk(png,"IEND",{});
  return png;
}

Status write_png(const std::string& path, uint32_t width, uint32_t height, std::span<const uint8_t> rgba) {
  ZERO_ASSIGN(png,encode_png(width,height,rgba));
  std::ofstream file(path,std::ios::binary|std::ios::trunc);
  file.write(reinterpret_cast<const char*>(png.data()),static_cast<std::streamsize>(png.size()));
  file.close();
  if (!file) return failure("PNG: cannot write "+path,ErrorCode::io);
  return {};
}
}

#include "model_moe_pack.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <vector>

int main() {
  using namespace zero;
  constexpr uint32_t experts=2, rows=16, blocks=3;
  for (bool gate : {false,true}) {
    const uint32_t tile_rows=gate ? 4u : 8u;
    const uint32_t projection_rows=gate ? 2u*rows : rows;
    std::vector<uint8_t> raw(size_t(experts)*projection_rows*blocks*68);
    for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t((i*73u+i/7u)%256u);
    std::vector<uint8_t> packed(raw.size()+32,0xa5), restored(raw.size(),0);
    pack_xmx_q8(raw,packed.data(),rows,blocks,experts,gate);
    for (uint32_t e=0;e<experts;++e) for (uint32_t row=0;row<projection_rows;++row)
      for (uint32_t k=0;k<blocks;++k) {
        const uint32_t output_row=gate ? row%rows : row;
        const uint32_t column=output_row%tile_rows+(gate ? row/rows*4u : 0u);
        const size_t tile=(size_t(e)*(rows/tile_rows)+output_row/tile_rows)*blocks+k;
        const auto* src=packed.data()+tile*544;
        auto* dst=restored.data()+((size_t(e)*projection_rows+row)*blocks+k)*68;
        for (uint32_t block=0;block<2;++block) {
          std::copy_n(src+column*4+block*2,2,dst+block*34);
          for (uint32_t panel=0;panel<2;++panel)
            std::copy_n(src+32+(block*2+panel)*128+column*16,16,dst+block*34+2+panel*16);
        }
      }
    test_require(raw==restored,"Q8 XMX tile reorder changed INT8 payloads or FP16 scales");
    test_require(std::all_of(packed.end()-32,packed.end(),[](auto v){return v==0xa5;}),"Q8 tile reorder exceeded its buffer");
  }
}

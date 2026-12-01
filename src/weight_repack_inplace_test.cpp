#include "weight_repack_inplace.hpp"
#include "model_moe_pack.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <vector>

namespace {
void verify(uint32_t rows,uint32_t blocks,uint32_t experts,bool gate,bool q8) {
  using namespace zero;
  const size_t bytes=size_t(rows)*blocks*experts*(gate?2:1)*(q8?68:36);
  std::vector<uint8_t> owner(bytes+128,0xa5),expected(bytes);
  auto raw=std::span(owner).subspan(64,bytes);
  for (size_t i=0;i<bytes;++i) raw[i]=uint8_t(i*73+i/7+rows+experts);
  if (q8) pack_xmx_q8(raw,expected.data(),rows,blocks,experts,gate);
  else pack_xmx_nvfp4(raw,expected.data(),rows,blocks,experts,gate);
  const auto* address=raw.data();
  test_ok(repack_xmx_in_place(raw,rows,blocks,experts,gate,q8));
  test_require(raw.data()==address && std::ranges::equal(raw,expected),
      "in-place expert permutation differs from independent out-of-place packing");
  test_require(std::all_of(owner.begin(),owner.begin()+64,[](uint8_t v){return v==0xa5;}) &&
      std::all_of(owner.end()-64,owner.end(),[](uint8_t v){return v==0xa5;}),
      "in-place expert permutation overwrote an adjacent range");
}
}
int main() {
  using namespace zero;
  for (uint32_t rows:{4u,8u,12u,24u}) for (uint32_t blocks:{1u,3u,19u,32u})
    for (uint32_t experts:{1u,3u}) for (bool gate:{false,true}) for (bool q8:{false,true}) {
      if (rows%(gate?4:8)) continue;
      verify(rows,blocks,experts,gate,q8);
    }
  for (bool q8:{false,true}) {
    verify(768,32,1,true,q8);
    verify(1536,32,1,true,q8);
    verify(2048,12,1,false,q8);
    verify(2048,24,1,false,q8);
  }
  std::array<uint8_t,1024> invalid{};
  invalid.fill(0x5a);
  test_require(!repack_xmx_in_place({},8,1,1,false,false),"accepted an empty tensor");
  test_require(!repack_xmx_in_place(invalid,0,1,1,false,false),"accepted zero rows");
  test_require(!repack_xmx_in_place(invalid,8,0,1,false,false),"accepted zero blocks");
  test_require(!repack_xmx_in_place(invalid,8,1,0,false,false),"accepted zero experts");
  test_require(!repack_xmx_in_place(invalid,6,1,1,false,false),"accepted partial Down rows");
  test_require(!repack_xmx_in_place(invalid,6,1,1,true,false),"accepted partial Gate/Up rows");
  test_require(!repack_xmx_in_place(invalid,UINT32_MAX-3,UINT32_MAX,UINT32_MAX,true,true),
      "accepted overflowing dimensions");
  test_require(!repack_xmx_in_place(invalid,8,1,1,false,false),"accepted an incorrect byte count");
  test_require(std::ranges::all_of(invalid,[](uint8_t v){return v==0x5a;}),
      "a rejected shape modified its input");
  // Scratch belongs to one expert and is reused. It does not scale with the
  // tensor's expert count or require another weight-sized destination.
  const auto workspace=test_value(xmx_inplace_scratch_bytes(768,32,true,true));
  test_require(workspace<8192,"in-place workspace grew beyond the per-expert bitset and tile");
  test_require(!xmx_inplace_scratch_bytes(7,32,false,false),"scratch query accepted partial rows");
}

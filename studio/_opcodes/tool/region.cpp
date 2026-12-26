// What the Arc 140T computes where a form is taken but read another way than written: source regions it does not have,
// and `mac` with dword sources. Measured; the probes state the rule, the kernels run it.
#include "lanes.hpp"
#include <bit>

namespace zero::opcodes {
namespace {
uint32_t as_float(uint32_t value) { return std::bit_cast<uint32_t>(float(value)); }

// x = 1000003+1000*lane, y = base+3*lane
Inputs counted(uint32_t base) {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  for (uint32_t n=0;n<8;++n) { in.a[n]=1000003+1000*n; in.a[8+n]=base+3*n; }
  return in;
}

// The second source counts as a 17-bit signed number.
uint32_t mac(uint32_t n, uint32_t x, uint32_t y) {
  const int32_t factor=int32_t(y<<15)>>15;
  return 0x20000000u+0x100u*n+x*uint32_t(factor);
}
}

std::vector<Family> region_families() {
  // y has a second byte, so that a word of it differs from its byte.
  Family regions{"regions",1,256,counted(0x511),{
    lane("mov :f <- :ub<8;8,1> takes byte 4*lane",0,[](Lane v) { return as_float(v.x&0xff); }),
    lane("mov :f <- :uw<8;8,1> takes word 2*lane",1,[](Lane v) { return as_float(v.x&0xffff); }),
    lane("add :d <- :d, :ub reads src1 as words",2,[](Lane v) {
      return v.x+((v.all[8+v.n/2]>>(16*(v.n&1)))&0xffff); }),
    lane("mov :d <- :v takes nibble 2*lane",3,[](Lane v) { return (2*v.n)&7; })}};
  Family width{"mac_dd",1,256,counted(17),{
    lane("mac :d, bit 16 of src1 is its sign",0,[](Lane v) { return mac(v.n,v.x,v.y|0x10000); }),
    lane("mac :d, bit 17 of src1 does not count",1,[](Lane v) { return mac(v.n,v.x,v.y|0x20000); }),
    lane("mac :d, src0 counts with 32 bits",2,[](Lane v) { return mac(v.n,v.x|0x5A000000,v.y|0x10000); }),
    lane("acc0 after the three",3,[](Lane v) { return 0x20000000u+0x100u*v.n; })}};
  return {std::move(regions),std::move(width)};
}
}

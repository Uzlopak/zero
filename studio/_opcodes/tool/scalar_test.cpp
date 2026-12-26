#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>

namespace zero::opcodes {
namespace {
// Lane 0 of a probe's result for x, y, z, w.
uint32_t first(const Family& family, const std::string& name, uint32_t x, uint32_t y=0, uint32_t z=0, uint32_t w=0) {
  const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
  test_require(it!=family.probes.end(),"no probe "+name);
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  in.a[0]=x; in.a[8]=y; in.a[16]=z; in.a[24]=w;
  std::array<uint32_t,64> out{};
  it->expect(in,0,out.data());
  return out[0];
}

uint32_t real(float v) { return std::bit_cast<uint32_t>(v); }

void bits() {
  const Family f=bits_family();
  test_require(first(f,"bfn.F8",0xc,0xa,1)==9,"c | (a & b)");
  test_require(first(f,"bfe ud",0xabcd1234,0,8,4)==0x23,"width in z, offset in w");
  test_require(first(f,"bfe d",0x00000f00,0,4,8)==0xffffffff,"a signed field");
  test_require(first(f,"bfi1",0,0,4,8)==0xf00,"mask");
  test_require(first(f,"bfi2",0x5,0xffff0000,4,8)==0xffff0500,"insert at the mask");
  test_require(first(f,"cbit",0xf0f0)==8 && first(f,"lzd",1)==31 && first(f,"fbh ud",0)==0xffffffff,"counts");
  test_require(first(f,"fbh d",0xfffffff0)==28 && first(f,"fbl",8)==3 && first(f,"bfrev",1)==0x80000000,"scans");
  test_require(first(f,"rol",0x80000001,0,0,1)==3 && first(f,"ror",1,0,0,1)==0x80000000,"rotates");
}

void rounding() {
  const Family f=rounding_family();
  test_require(first(f,"rnde x",real(2.5f))==real(2.f) && first(f,"rndd x",real(-1.5f))==real(-2.f),"even, down");
  test_require(first(f,"rndu x",real(1.25f))==real(2.f) && first(f,"rndz x",real(-1.75f))==real(-1.f),"up, zero");
  test_require(first(f,"frc x",real(-1.25f))==real(.75f),"the fraction is above the floor");
}

void words() {
  const Family f=multiword_family();
  test_require(first(f,"add3",1,2,3)==6 && first(f,"addc carry",0xffffffff,2)==1,"sums");
  test_require(first(f,"add3 ov d",0x7fffffff,1,0)==1 && first(f,"add3 ov ud",0xffffffff,1,0)==1,"overflow flags");
  test_require(first(f,"subb borrow",1,2)==1 && first(f,"mulh",0x80000000,4)==2,"borrow, high half");
}

void products() {
  const Family f=mad_family();
  test_require(first(f,"dp4a d*d",10,0x01010101,0x02020202)==18,"four bytes");
  test_require(first(f,"dp4a ud*d",0,0x000000ff,0x00000001)==255,"unsigned first operand");
  test_require(first(f,"dp4a d*ud",0,0x00000001,0x000000ff)==255,"unsigned second operand");
  test_require(first(f,"mad d w<1>",5,3,0xfffe)==uint32_t(-1) && first(f,"mad d w<2>",5,3,0xfffe)==uint32_t(-1),"signed words");
  test_require(first(f,"mad d w src1",5,3,0xfffe)==uint32_t(-1) && first(f,"mad d w src2",5,3,0xfffe)==uint32_t(-1),"one operand packed");
}

void math() {
  const Family f=math_family();
  test_require(first(f,"exp2(y)",0,real(3.f))==real(8.f) && first(f,"log2(x)",real(8.f))==real(3.f),"base two");
  test_require(first(f,"invm(y,x)",real(3.f),real(4.f))==real(.25f),"the reciprocal of the first operand, whatever the second");
  test_require(first(f,"exp2 simd16^simd8",1,2)==0 && first(f,"exp2 simd1^simd8",1,2)==0,"the width changes no bit");
}
}
}

int main() {
  using namespace zero::opcodes;
  bits();
  rounding();
  words();
  products();
  math();
}

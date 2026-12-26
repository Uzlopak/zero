// What the ALU probes should compute: moves, selects, compares, logic, shifts and the remaining arithmetic.
#include "lanes.hpp"
#include <algorithm>

namespace zero::opcodes {
namespace {
float value(uint32_t v) { return std::bit_cast<float>(v); }
uint32_t bits_of(float v) { return std::bit_cast<uint32_t>(v); }
int32_t sgn(uint32_t v) { return int32_t(v); }
// The float operands f, g, h of a lane.
float f(const Lane& v) { return value(v.all[32+v.n]); }
float g(const Lane& v) { return value(v.all[40+v.n]); }
float h(const Lane& v) { return value(v.all[48+v.n]); }
uint32_t mask(bool set) { return set?0xffffffffu:0u; }

// x, y random integers with the ends of the range in front, z shift counts; f, g, h small floats of both signs.
Inputs operands() {
  Inputs in{random_words(41,64),std::vector<uint32_t>(32,0)};
  for (size_t n=0;n<8;++n) in.a[16+n]%=32;
  in.a[0]=0x7fffffffu; in.a[8]=1; in.a[1]=0x80000000u; in.a[9]=0xffffffffu;
  const float left[8]={1.5f,-2,3,-4,5.25f,-6,0,8}, right[8]={-1.5f,2,3.5f,-5,.5f,-6.5f,1,-8};
  const float third[8]={-1,1,-.5f,.5f,2,-2,-3,3};
  for (size_t n=0;n<8;++n) { in.a[32+n]=bits_of(left[n]); in.a[40+n]=bits_of(right[n]); in.a[48+n]=bits_of(third[n]); }
  return in;
}
}

namespace {
std::vector<Probe> every_probe() {
  return {
    lane("mov",0,[](Lane v) { return v.x; }),
    lane("sel.l d",1,[](Lane v) { return uint32_t(std::min(sgn(v.x),sgn(v.y))); }),
    lane("sel.ge d",2,[](Lane v) { return uint32_t(std::max(sgn(v.x),sgn(v.y))); }),
    lane("sel.l f",3,[](Lane v) { return bits_of(std::min(f(v),g(v))); }),
    lane("csel",4,[](Lane v) { return bits_of(h(v)<0?f(v):g(v)); }),
    lane("cmp.l d",5,[](Lane v) { return mask(sgn(v.x)<sgn(v.y)); }),
    lane("cmpn.l f",6,[](Lane v) { return mask(f(v)<g(v)); }),
    lane("and",7,[](Lane v) { return v.x&v.y; }),
    lane("or",8,[](Lane v) { return v.x|v.y; }),
    lane("xor",9,[](Lane v) { return v.x^v.y; }),
    lane("not",10,[](Lane v) { return ~v.x; }),
    lane("shl",11,[](Lane v) { return v.x<<(v.z&31); }),
    lane("shr",12,[](Lane v) { return v.x>>(v.z&31); }),
    lane("asr",13,[](Lane v) { return uint32_t(sgn(v.x)>>(v.z&31)); }),
    lane("add",14,[](Lane v) { return v.x+v.y; }),
    lane("add.sat",15,[](Lane v) {
      return uint32_t(std::clamp<int64_t>(int64_t(sgn(v.x))+sgn(v.y),INT32_MIN,INT32_MAX)); }),
    lane("mul d*w",16,[](Lane v) { return uint32_t(int64_t(sgn(v.x))*int16_t(v.y)); }),
    lane("mul d*d",17,[](Lane v) { return v.x*v.y; }),
    lane("avg",18,[](Lane v) { return uint32_t((int64_t(sgn(v.x))+sgn(v.y)+1)>>1); }),
    lane("mac",19,[](Lane v) { return bits_of(f(v)*g(v)+h(v)); })};
}
// The kernel of each form no shipped kernel runs, and that form's probe.
constexpr std::pair<const char*,const char*> suspects[]={
    {"cmpn","cmpn.l f"},{"csel","csel"},{"mac","mac"},{"avg","avg"},{"mul_dd","mul d*d"}};
}

// The forms shipped kernels run. One kernel with these and the suspects together hung the GPU.
Family alu_family() {
  std::vector<Probe> probes;
  for (auto& probe:every_probe())
    if (std::none_of(std::begin(suspects),std::end(suspects),[&](const auto& s) { return probe.name==s.second; }))
      probes.push_back(std::move(probe));
  return {"alu",1,640,operands(),std::move(probes)};
}

std::vector<Family> alu_suspects() {
  std::vector<Family> out;
  for (const auto& [kernel,name]:suspects)
    for (auto& probe:every_probe()) {
      if (probe.name!=name) continue;
      probe.slot=0;
      // mul :d * :d hung the GPU on its own (2026-12-26); the other four were right.
      out.push_back({kernel,1,128,operands(),{std::move(probe)},std::string_view(kernel)=="mul_dd"});
    }
  return out;
}
}

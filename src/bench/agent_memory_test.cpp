#include "bench/agent_memory.hpp"
#include "core/test_support.hpp"
using namespace zero;
using namespace zero::agent;
int main() {
  Ledger l;
  int host[16]{},device[64]{},other[64]{};
  l.add(host,sizeof(host),Kind::host);
  l.add(device,sizeof(device),Kind::reservation);
  l.map(device,128,42);
  l.map(other,128,42);
  l.copy(device+3,host+2,8);
  l.copy(host,device+1,4);
  l.copy(device,other,32);
  auto a=l.snapshot();
  test_require(a.host==64 && a.device==128 && a.reserved==256 && a.aliases==1,"unique physical backing");
  test_require(a.mapped_bytes==128 && !a.unmapped_bytes,"aliases do not commit additional pages");
  test_require(a.h2d==8 && a.d2h==4 && a.d2d==32,"interior address copy classification");
  l.unmap(device);
  l.remove(host);
  l.add(device+32,128,Kind::device);
  a=l.snapshot();
  test_require(a.device==256 && !a.aliases && a.peak==256 && a.peak_host==0,"simultaneous peak");
  test_require(a.maps==2 && a.unmaps==1 && !a.unmapped_bytes,"the second mapping still pins this allocation");
  l.begin_wave();
  l.remove(device+32);
  l.unmap(other);
  l.remove(device);
  a=l.snapshot();
  test_require(!a.host && !a.device && !a.reserved && !a.maps && a.unmaps==1,"all allocations released");
  test_require(!a.mapped_bytes && a.unmapped_bytes==128,"last unmap retires the previous wave's backing");
}

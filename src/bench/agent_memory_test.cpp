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
  test_require(a.h2d==8 && a.d2h==4 && a.d2d==32,"interior address copy classification");
  l.unmap(device);
  l.remove(host);
  l.add(device+32,128,Kind::device);
  a=l.snapshot();
  test_require(a.device==256 && !a.aliases && a.peak==256 && a.peak_host==0,"simultaneous peak");
  l.remove(device+32);
  l.unmap(other);
  l.remove(device);
  a=l.snapshot();
  test_require(!a.host && !a.device && !a.reserved && a.maps==2 && a.unmaps==2,"all allocations released");
}

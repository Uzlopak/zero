#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <string>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const std::vector<Family> families=flow_families();
  const std::array<const char*,12> names{"flow_nop","flow_sendc","flow_if","flow_loop","flow_goto","flow_call","flow_halt",
                                         "flow_calla","flow_brd","flow_sync_host","flow_movi","flow_jmpi"};
  test_require(families.size()==names.size(),"twelve kernels");
  for (size_t i=0;i<names.size();++i)
    test_require(families[i].name==names[i] && families[i].on_request && !families[i].probes.empty(),names[i]);
  const auto at=[&](const std::string& family, size_t probe, size_t lane) {
    const auto it=std::find_if(families.begin(),families.end(),[&](const Family& f) { return f.name==family; });
    test_require(it!=families.end() && probe<it->probes.size(),"no probe of "+family);
    std::array<uint32_t,8> out{};
    it->probes[probe].expect(it->inputs,0,out.data());
    return out[lane];
  };
  test_require(at("flow_if",0,4)==117 && at("flow_if",0,5)==118,"then and else");
  test_require(at("flow_if",1,1)==8 && at("flow_if",1,5)==5 && at("flow_if",1,2)==0,"nested");
  test_require(at("flow_if",2,3)==9 && at("flow_if",3,3)==8,"no lane and every lane");
  // {turns, passes the break, passes the continue}
  test_require(at("flow_loop",0,0)==1 && at("flow_loop",1,0)==0 && at("flow_loop",2,0)==0,"lane 0 breaks at once");
  test_require(at("flow_loop",0,5)==6 && at("flow_loop",1,5)==5 && at("flow_loop",2,5)==20,"lane 5 breaks on the last turn");
  test_require(at("flow_loop",0,7)==6 && at("flow_loop",1,7)==6 && at("flow_loop",3,7)==1,"lane 7 leaves at the while");
  test_require(at("flow_goto",0,1)==1005 && at("flow_goto",0,2)==1105 && at("flow_goto",1,2)==5,"forward");
  test_require(at("flow_goto",2,6)==7,"backward");
  test_require(at("flow_call",0,3)==21 && at("flow_call",0,4)==14,"two calls, and one of lanes 0..3");
  test_require(at("flow_halt",0,0)==101 && at("flow_halt",0,1)==1,"halted lanes skip");
  test_require(at("flow_movi",0,0)==7 && at("flow_movi",0,6)==1,"the lanes reversed through a0");
  test_require(at("flow_jmpi",0,3)==1 && at("flow_jmpi",1,3)==101 && at("flow_jmpi",2,3)==5,"jmpi taken, not taken, backward");
  test_require(at("flow_brd",0,2)==1 && at("flow_brd",1,2)==101 && at("flow_brd",2,1)==1 && at("flow_brd",2,2)==101,"branches");
}

#include "core/test_support.hpp"
#include "check_add3.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_add3(program,AsmInfo{}));
}
std::string add(const std::string& to, const std::string& a, const std::string& b, const std::string& head="(W) ") {
  return head+"add (1|M0) "+to+"<1>:d "+a+" "+b+"\n";
}
std::string reg(const std::string& name, const std::string& type="d") { return name+"<0;1,0>:"+type; }
std::string store(const std::string& data) {
  return "(W) send.slm (1|M0) null r30 "+data+":1 0x0 0x02000504 {$2}\n";
}
const std::string first=add("r20.0",reg("r10.0"),reg("r11.0"));
const std::string second=add("r21.0",reg("r20.0"),reg("r12.0"));
void none(const std::string& text, std::string_view what) { test_require(run(text).empty(),what); }
}

int main() {
  const auto plain=run(first+second+store("r21"));
  test_require(plain.size()==1 && plain[0].rule=="add3" && plain[0].level==AsmLevel::report && plain[0].line==1 &&
      plain[0].other==2,"two adds");
  test_require(plain[0].message=="only line 2 reads this sum: one `add3` does both","the message");
  test_require(run(first+add("r21.0",reg("r12.0"),reg("r20.0"))+store("r21")).size()==1,"the sum as the second source");
  test_require(run(add("r20.0",reg("r20.0"),reg("r11.0"))+add("r20.0",reg("r20.0"),reg("r12.0"))+store("r20")).size()==1,
      "one register throughout");
  test_require(run(first+add("r20.0",reg("r20.0"),"4:w")+store("r20")).size()==1,"a constant in an add3");
  const auto constants=run(add("r20.0",reg("r10.0"),"4:w")+add("r21.0",reg("r20.0"),"8:w")+store("r21"));
  test_require(constants.size()==1 &&
      constants[0].message=="only line 2 reads this sum, and both add a constant: one `add` of the two constants does both",
      "two constants");

  none(first+second+store("r20")+store("r21"),"a message reads the sum");
  none(first+second+add("r22.0",reg("r20.0"),reg("r13.0"))+store("r21")+store("r22"),"a second add reads it");
  none(first+add("r10.0",reg("r13.0"),reg("r14.0"))+second+store("r21")+store("r10"),"a source changes in between");
  none(first+add("r21.0",reg("r20.0"),reg("r20.0"))+store("r21"),"the sum twice");
  none(first+"L1:\n"+second+store("r21"),"a label in between");
  none(first+"(W&f0.0) jmpi L1\nL1:\n"+second+store("r21"),"a jump in between");
  none("(W&f0.0) add (1|M0) r20.0<1>:d r10.0<0;1,0>:d r11.0<0;1,0>:d\n"+second+store("r21"),"under a flag");
  none(first+"(W) add (1|M0) (lt)f0.0 r21.0<1>:d r20.0<0;1,0>:d r12.0<0;1,0>:d\n"+store("r21"),"a condition");
  none(first+"(W) add (1|M0) r21.0<1>:d (sat)r20.0<0;1,0>:d r12.0<0;1,0>:d\n"+store("r21"),"a modifier on the sum");
  none(first+"add (1|M0) r21.0<1>:d r20.0<0;1,0>:d r12.0<0;1,0>:d\n"+store("r21"),"one over all lanes, one not");
  none(first+"(W) add (8|M0) r21.0<1>:d r20.0<0;1,0>:d r12.0<1;1,0>:d\n"+store("r21"),"other lanes");
  none(first+add("r21.0",reg("r20.0","uw"),reg("r12.0"))+store("r21"),"half of the sum");
  none(add("r20.0",reg("r10.0"),"100000:d")+second+store("r21"),"a constant no add3 holds");
  none(add("r20.0",reg("r10.0","b"),reg("r11.0"))+second+store("r21"),"add3 takes no bytes");
  none("(W) add (1|M0) r20.0<1>:f r10.0<0;1,0>:f r11.0<0;1,0>:f\n(W) add (1|M0) r21.0<1>:f r20.0<0;1,0>:f "
      "r12.0<0;1,0>:f\n"+store("r21"),"floats");

  const auto looped=run("LTop:\n"+first+second+store("r21")+"(W&f0.0) jmpi LTop\n");
  test_require(looped.size()==1 && looped[0].message=="only line 3 reads this sum: one `add3` does both (in a loop)",
      "in a loop");
}

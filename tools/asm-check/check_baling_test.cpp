#include "core/test_support.hpp"
#include "check_baling.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_baling(program,AsmInfo{}));
}
std::string neg(std::string_view type="f", std::string_view from="-r20.0<1;1,0>") {
  return "mov (8|M0) r10.0<1>:"+std::string(type)+" "+std::string(from)+":"+std::string(type)+"\n";
}
std::string use(std::string_view op="mul", std::string_view type="f", std::string_view into="r30") {
  return std::string(op)+" (8|M0) "+std::string(into)+".0<1>:"+std::string(type)+" r10.0<1;1,0>:"+std::string(type)+
      " r40.0<1;1,0>:"+std::string(type)+"\n";
}
const std::string kOther="add (8|M0) r50.0<1>:f r51.0<1;1,0>:f r52.0<1;1,0>:f\n";
}

int main() {
  const auto fold=scan(neg()+kOther+use());
  test_require(fold.size()==1 && fold[0].rule=="baling" && fold[0].level==AsmLevel::report && fold[0].line==1 &&
      fold[0].other==3 && fold[0].message==
      "only line 3 reads what this negation or absolute value writes: it can take the source so itself","a negation");
  test_require(scan(neg("d")+use("add","d")).size()==1,"signed integers add the same");
  test_require(scan(neg("f","(abs)r20.0<1;1,0>")+use()).size()==1,"an absolute value");
  test_require(scan(neg("f","-r20.3<0;1,0>")+use()).size()==1,"a scalar");
  test_require(scan(neg()+"mad (8|M0) r30.0<1>:f r40.0<1;0>:f r10.0<1;0>:f r41.0<1>:f\n").size()==1,"a mad");
  test_require(scan(neg()+use("mul","f","r10")).size()==1,"the reader writes over it");

  test_require(scan(neg()+use()+use("add","f","r31")).empty(),"two readers");
  test_require(scan(neg()+use()+"mov (8|M0) r10.0<1>:f r60.0<1;1,0>:f\n"+use("add","f","r31")).size()==1,
      "written anew before the next read");
  test_require(scan(neg("d")+use("or","d")).empty(),"a logic instruction reads a modifier as not");
  test_require(scan(neg("d")+use("cmp","d")).empty() && scan(neg("ud")+use("add","ud")).empty(),"unsigned or compared integers");
  test_require(scan("(f0.0) "+neg()+use()).empty(),"a conditional negation");
  test_require(scan("mov (8|M0) r10.0<1>:f r20.0<1;1,0>:f\n"+use()).empty(),"a plain copy");
  test_require(scan(neg("f","-r20.0<2;1,0>")+use()).empty(),"a region, which the chip may read another way");
  test_require(scan(neg("f","-r20.4<1;1,0>")+use()).empty(),"a source at another subregister");
  test_require(scan("mov (8|M0) r10.0<1>:d -r20.0<1;1,0>:w\n"+use("add","d")).empty(),"a conversion");
  test_require(scan(neg()+"mov (8|M0) r20.0<1>:f r60.0<1;1,0>:f\n"+use()).empty(),"the source changes in between");
  test_require(scan(neg()+"L1:\n"+use()).empty(),"a jump may enter between them");
  test_require(scan(neg()+use()+"send.ugm (1|M0) null r5 r10:1 0x0 0x0200C584 {$1}\n").empty(),"a message reads it too");
  test_require(scan(neg()+use()+"(f0.0) jmpi L2\n"+use("add","f","r31")+"L2:\n").empty(),"read on one way");
  test_require(scan("L1:\n"+use("add","f","r31")+neg()+use()+"(f0.0) jmpi L1\n").empty(),"read on the next round");
  test_require(scan(neg()+use()+"mov (8|M0) r60.0<1>:ud r[a0.0]<1;1,0>:ud\n").empty(),"an indirect read may be of it");
  const auto spread=scan("mov (8|M0) r10.0<1>:f r20.3<0;1,0>:f\n"+use());
  test_require(spread.size()==1 && spread[0].message==
      "only line 2 reads this copy of a scalar: it can read the scalar itself","a scalar copied to all lanes");
  test_require(scan("mov (1|M0) r10.0<1>:f r20.3<0;1,0>:f\nadd (1|M0) r30.0<1>:f r10.0<0;1,0>:f r40.0<0;1,0>:f\n").size()==1,
      "one lane");
  test_require(scan("mov (8|M0) r10.0<1>:f r20.3<0;1,0>:f\n"+use()+use("add","f","r31")).empty(),"two readers of a copy");
  test_require(scan("mov (8|M0) r10.0<1>:f r20.3<0;1,0>:d\n"+use()).empty(),"a conversion of a scalar");
  test_require(scan("mov (8|M0) r10.0<1>:f r20.3<0;1,0>:f\nmov (1|M0) r20.3<1>:f 0.0:f\n"+use()).empty(),
      "the scalar changes in between");
  return 0;
}

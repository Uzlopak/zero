#include "core/test_support.hpp"
#include "check_banks.hpp"
#include <string>
using namespace zero;

namespace {
std::string mad(uint32_t a, uint32_t b, uint32_t c) {
  return "        mad (8|M0) r"+std::to_string(a)+".0<1>:f r"+std::to_string(a)+".0<1;0>:f r"+std::to_string(b)+
      ".0<1;0>:f r"+std::to_string(c)+".0<1>:f {Compacted}\n";
}
std::string add(uint32_t a, uint32_t b, std::string_view lanes="8") {
  return "(W)     add ("+std::string(lanes)+"|M0) r90.0<1>:f r"+std::to_string(a)+".0<1;1,0>:f r"+std::to_string(b)+".0<1;1,0>:f\n";
}
BankReport scan(std::string_view text) {
  const auto program=test_value(parse_asm(text));
  return test_value(find_bank_reads(program));
}
// `lost` is in hundredths of a clock.
void is(std::string_view text, uint32_t instructions, uint32_t collisions, uint32_t one_parity, uint32_t lost, std::string_view what) {
  const auto r=scan(text);
  test_require(r.instructions==instructions && r.collisions==collisions && r.one_parity==one_parity && r.lost_outside==lost &&
      r.lost_in_loops==0,what);
}
}

std::vector<Finding> found(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_banks(program,AsmInfo{}));
}

int main() {
  // Integer instructions lose about a third of what floats do, and address arithmetic is full of them: they are listed
  // at level report, only in loops, and only from eight lanes on.
  const std::string integer="        mad (8|M0) r20.0<1>:d r4.0<1;0>:d r68.0<1;0>:d r9.0<1>:d\n";
  const auto loop_of=[&](const std::string& line) { return found("L1:\n"+line+"(W&f0.0) jmpi L1\n"); };
  for (const std::string_view name:{"mad","add","mul","and","shl","sel","cmp"}) {
    const auto line="        "+std::string(name)+" (8|M0) r20.0<1>:d r4.0<1;1,0>:d r68.0<1;1,0>:d\n";
    const auto hit=loop_of(line);
    test_require(hit.size()==1 && hit[0].level==AsmLevel::report && hit[0].line==2 && hit[0].message==
        "r4 and r68 collide in an integer "+std::string(name)+" in a loop (they lose less than floats do)",name);
    test_require(found(line).empty(),"outside a loop");
  }
  for (const std::string_view name:{"or","xor","shr","asr"}) {
    const auto hit=loop_of("        "+std::string(name)+" (8|M0) r20.0<1>:ud r4.0<1;1,0>:ud r68.0<1;1,0>:ud\n");
    test_require(hit.size()==1 && hit[0].message.starts_with("r4 and r68 collide in an integer "+std::string(name)),name);
  }
  // Three sources; a function code after the name, as in `bfn.0x96`, is not part of it.
  for (const std::string_view name:{"add3","bfn.0x96","dp4a","csel"}) {
    const auto hit=loop_of("        "+std::string(name)+" (8|M0) r20.0<1>:d r4.0<1;0>:d r68.0<1;0>:d r9.0<1>:d\n");
    test_require(hit.size()==1 && hit[0].message.starts_with(
        "r4 and r68 collide in an integer "+std::string(name.substr(0,name.find('.')))),name);
  }
  test_require(loop_of("        add (1|M0) r20.0<1>:d r4.0<0;1,0>:d r68.0<0;1,0>:d\n").empty(),"a scalar address");
  test_require(loop_of("        rol (8|M0) r20.0<1>:ud r4.0<1;1,0>:ud r68.0<1;1,0>:ud\n").empty(),"not timed");
  test_require(loop_of("        mad (8|M0) r20.0<1>:d r4.0<1;0>:d r6.0<1;0>:d r9.0<1>:d\n").empty(),"no collision");
  // rA and rB collide when A/2 and B/2 are equal mod 16.
  is(add(4,68),1,1,0,77,"64 apart");
  is(add(4,36),1,1,0,77,"32 apart");
  is(add(34,35),1,1,0,77,"the two halves of a pair");
  is(add(4,70),1,0,0,0,"the next pair");
  is(add(4,4),0,0,0,0,"one register read twice is one read");
  is(mad(68,4,112),1,1,0,53,"the sum against x");
  is(mad(80,4,112),1,1,0,53,"the sum against the third source");
  is(mad(68,4,36),1,1,0,168,"all three");
  is(mad(70,4,112),1,0,1,53,"free, but three registers of one parity");
  is(mad(71,4,112),1,0,0,0,"free and mixed");
  is(mad(71,5,113),1,0,1,53,"all odd");
  is(mad(4,4,6),1,0,0,0,"two registers of one parity");
  // A scalar counts as its whole register; immediates and the accumulator are not registers.
  is("        mul (8|M0) r10.0<1>:f r35.3<0;1,0>:f r3.0<1;1,0>:f\n",1,1,0,77,"a scalar");
  is("        mul (8|M0) r10.0<1>:f r35.0<1;1,0>:f 2.0:f\n",0,0,0,0,"an immediate");
  is("        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r4.0<1;0>:f r68.0<1>:f\n",1,1,0,77,"the sum in the accumulator");
  // Sixteen lanes of dwords are two halves of one register each, and each half takes its time.
  is(add(2,34,"16"),1,1,0,154,"both halves collide");
  is(add(2,35,"16"),1,1,0,77,"the first half collides");
  is(add(3,36,"16"),1,1,0,77,"the second half collides");
  // Sixteen words fill one register and run once.
  is("        add (16|M0) r10.0<1>:hf r4.0<1;1,0>:hf r68.0<1;1,0>:hf\n",1,1,0,77,"sixteen words");
  // A float minimum or maximum reads as add does.
  const std::string least="        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r10.0<1;1,0>:f  (abs)r11.0<1;1,0>:f\n";
  is(least,1,1,0,77,"sel of a register pair");
  is("(W&f0.0) sel (8|M0) r20.0<1>:f r4.0<1;1,0>:f r68.0<1;1,0>:f\n",1,1,0,77,"sel under a predicate");
  is("        sel (8|M0)    (lt)f0.0   r20.0<1>:d r4.0<1;1,0>:d r68.0<1;1,0>:d\n",0,0,0,0,"an integer sel");
  // A compare reads the same way, with or without a result register.
  is("(W) cmp (8|M0) (lt)f0.0 null<1>:f r4.0<1;1,0>:f r68.0<1;1,0>:f\n",1,1,0,77,"cmp");
  is("        cmp (8|M0)    (lt)f0.1   r20.0<1>:d r4.0<1;1,0>:d r68.0<1;1,0>:d\n",0,0,0,0,"an integer cmp");
  // A float csel reads three registers and loses to a pair on one bank; three of one parity cost it nothing.
  const auto csel=[](uint32_t a, uint32_t b, uint32_t c) {
    return "        csel (8|M0) (lt)f0.0 r90.0<1>:f r"+std::to_string(a)+".0<1;0>:f r"+std::to_string(b)+".0<1;0>:f r"+
        std::to_string(c)+".0<1>:f\n";
  };
  is(csel(4,68,9),1,1,0,53,"csel with a pair on one bank");
  is(csel(68,4,36),1,1,0,168,"csel with all three");
  is(csel(16,18,20),1,0,0,0,"csel of one parity");
  // Only add, mul, mad, sel, csel and cmp count here; comments, messages and dpas do not.
  is("        mov (8|M0) r10.0<1>:f r4.0<1;1,0>:f\n        add3 (8|M0) r10.0<1>:d r4.0<1;0>:d r68.0<1;0>:d r5.0<1>:d\n"
      "// add r4 r68\n        dpas.8x8 (8|M0) r10.0:f r4.0:f r68.0:hf r36.0:hf {$0}\n",0,0,0,0,"other instructions");
  // Integer address arithmetic is not what sets the pace.
  is("        add (8|M0) r10.0<1>:d r4.0<1;1,0>:d r68.0<1;1,0>:d\n",0,0,0,0,"integers");
  // Every register that shares a bank is named, not only the first two: renaming one of two would leave a collision.
  const auto said=[&](const std::string& line) { return found(line).at(0).message; };
  test_require(said(mad(89,25,24)).starts_with("r89, r25 and r24 collide: 1.68 clocks a pass"),"all three");
  test_require(said(mad(68,4,112)).starts_with("r68 and r4 collide: 0.53 clocks a pass"),"two of three");
  test_require(said(add(2,34,"16")).starts_with("r2 and r34 collide, r3 and r35 collide: 1.54"),"both halves");
  const auto three=loop_of("        mad (8|M0) r20.0<1>:d r4.0<1;0>:d r68.0<1;0>:d r36.0<1>:d\n");
  test_require(three.size()==1 && three[0].message.starts_with("r4, r68 and r36 collide in an integer mad"),"integers too");
  const auto r=scan("L0:\n"+add(4,68)+mad(71,4,112)+mad(70,4,112));
  test_require(r.hits.size()==2 && r.hits[0].line==2 && r.hits[0].first==4 && r.hits[0].second==68 && r.hits[1].line==4 &&
      r.hits[1].first==r.hits[1].second && !r.hits[0].loop,"the lines: a colliding pair, and one parity without a pair");
  const auto loop=scan(add(4,68)+"L1:\n"+mad(70,4,112)+"(W&f0.0) jmpi L1\n"+add(4,36));
  test_require(loop.lost_in_loops==53 && loop.lost_outside==154 && loop.hits[1].loop,"clocks in loops apart");
  // The same as findings of level speed.
  const std::string two=add(4,68)+"L1:\n"+mad(70,4,112)+"(W&f0.0) jmpi L1\n";
  const auto program=test_value(parse_asm(two));
  const auto found=test_value(check_banks(program,AsmInfo{}));
  test_require(found.size()==2 && found[0].rule=="banks" && found[0].level==AsmLevel::speed && found[0].line==1 &&
      found[0].message.starts_with("r4 and r68 collide: 0.77 clocks a pass; ") && found[1].line==3 &&
      found[1].message.starts_with("three registers of one parity, in a loop: 0.53 clocks a pass; "),"the lines as findings");
  return 0;
}

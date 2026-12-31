#include "core/test_support.hpp"
#include "check_renamed.hpp"
#include <string>
using namespace zero;

namespace {
RenameReport scan(const std::string& before, const std::string& after) {
  const auto a=test_value(parse_asm(before)), b=test_value(parse_asm(after));
  return test_value(check_renamed(a,b));
}
size_t errors(const std::string& before, const std::string& after) {
  return size_t(std::ranges::count(scan(before,after).findings,AsmLevel::error,&Finding::level));
}
void same(const std::string& before, const std::string& after, std::string_view what) { test_require(!errors(before,after),what); }
void differs(const std::string& before, const std::string& after, std::string_view what) { test_require(errors(before,after),what); }

std::string mov(uint32_t to, uint32_t from, std::string_view head="(W) ") {
  return std::string(head)+"mov (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(from)+".0<1;1,0>:f\n";
}
std::string imm(uint32_t to, uint32_t value, std::string_view head="(W) ") {
  return std::string(head)+"mov (8|M0) r"+std::to_string(to)+".0<1>:ud "+std::to_string(value)+":ud\n";
}
std::string add(uint32_t to, uint32_t a, uint32_t b, std::string_view head="(W) ") {
  return std::string(head)+"add (8|M0) r"+std::to_string(to)+".0<1>:f r"+std::to_string(a)+".0<1;1,0>:f r"+
      std::to_string(b)+".0<1;1,0>:f\n";
}
std::string load(uint32_t to, uint32_t at) {
  return "(W) send.ugm (1|M0) r"+std::to_string(to)+" r"+std::to_string(at)+" null:0 0x0 0x0210C500 {$1}\nsync.allwr\n";
}
std::string store(uint32_t at, uint32_t data) {
  return "(W) send.slm (8|M0) null r"+std::to_string(at)+" r"+std::to_string(data)+":1 0x0 0x02000504 {$2}\nsync.allwr\n";
}
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";

// Maxima and minima of four registers, r10 to r13, into r20, which is stored.
std::string sel(uint32_t to, uint32_t a, uint32_t b, std::string_view head="(W) ", std::string_view cond="ge", std::string_view mod="") {
  return std::string(head)+"sel (8|M0) ("+std::string(cond)+")f0.0 r"+std::to_string(to)+".0<1>:f "+std::string(mod)+"r"+
      std::to_string(a)+".0<1;1,0>:f "+std::string(mod)+"r"+std::to_string(b)+".0<1;1,0>:f\n";
}
const std::string four=load(10,30)+load(11,31)+load(12,32)+load(13,33);

// Integer adds of whole registers; `b` and `c` may be an immediate with its type, such as "4:w".
std::string term(const std::string& b, const std::string& region) {
  return b.find(':')!=b.npos ? b : b+region+":d";
}
std::string iadd(uint32_t to, uint32_t a, const std::string& b, const std::string& dst="") {
  return "(W) add (8|M0) "+dst+"r"+std::to_string(to)+".0<1>:d r"+std::to_string(a)+".0<1;1,0>:d "+term(b,".0<1;1,0>")+"\n";
}
std::string add3(uint32_t to, uint32_t a, const std::string& b, const std::string& c) {
  return "(W) add3 (8|M0) r"+std::to_string(to)+".0<1>:d r"+std::to_string(a)+".0<1;0>:d "+term(b,".0<1;0>")+" "+
      term(c,".0<1>")+"\n";
}
// `code` over four loaded registers, then the store of r21.
std::string summed(const std::string& code) { return four+code+store(34,21)+end; }

void sums() {
  const auto two=summed(iadd(20,10,"r11")+iadd(21,20,"r12"));
  same(two,summed(add3(21,10,"r11","r12")),"two adds are one add3");
  same(two,summed(add3(21,12,"r10","r11")),"terms in any order");
  differs(two,summed(add3(21,10,"r11","r13")),"another term");
  differs(two,summed(iadd(21,10,"r11")),"a term left out");
  differs(summed(iadd(20,10,"r10")+iadd(21,20,"r11")),summed(add3(21,10,"r11","r11")),"which term comes twice");

  same(summed(iadd(20,10,"64:w")+iadd(21,20,"r11")),summed(add3(21,10,"r11","0x40:uw")),"a constant in an add3");
  same(summed(iadd(20,10,"4:w")+iadd(21,20,"8:w")),summed(iadd(21,10,"12:w")),"two constants are their sum");
  differs(summed(iadd(20,10,"4:w")+iadd(21,20,"8:w")),summed(iadd(21,10,"13:w")),"not their sum");
  same(summed(iadd(21,10,"-4:w")),summed(iadd(21,10,"0xFFFC:w")),"a word constant has a sign");
  differs(summed(iadd(21,10,"-4:w")),summed(iadd(21,10,"0xFFFC:uw")),"an unsigned one none");

  const auto minus=summed(iadd(20,10,"r11")+iadd(21,20,"-r12.0<1;1,0>:d"));
  same(minus,summed(add3(21,10,"r11","-r12.0<1>:d")),"a negated term");
  differs(minus,summed(add3(21,10,"r11","r12")),"the minus lost");

  const auto words=summed(iadd(20,10,"r11.0<1;1,0>:uw")+iadd(21,20,"r12"));
  same(words,summed(add3(21,10,"r11.0<1;0>:uw","r12")),"a word term");
  differs(words,summed(add3(21,10,"r11.0<1;0>:w","r12")),"its sign");

  // What is not a plain sum keeps its own form.
  differs(summed(iadd(20,10,"r11","(sat)")+iadd(21,20,"r12")),summed(add3(21,10,"r11","r12")),"a saturated part");
  differs(summed(add(20,10,11)+store(34,20)+mov(21,20)),summed(add(20,11,10)+store(34,20)+mov(21,20)),"float adds keep order");

  // Around a loop.
  const auto loop=[](const std::string& body) {
    return four+imm(21,0)+"LTop:\n"+body+"(W&f0.0) jmpi LTop\n"+store(34,21)+end;
  };
  same(loop(iadd(21,21,"r10")+iadd(21,21,"r11")),loop(add3(21,21,"r10","r11")),"a sum that goes around");
  differs(loop(iadd(21,21,"r10")+iadd(21,21,"r11")),loop(add3(21,21,"r10","r10")),"another term in the loop");
}
// (a b)(c d), then the two.
std::string tree(uint32_t a, uint32_t b, uint32_t c, uint32_t d, std::string_view cond="ge", std::string_view mod="(abs)") {
  return four+sel(21,a,b,"(W) ",cond,mod)+sel(22,c,d,"(W) ",cond,mod)+sel(20,21,22,"(W) ",cond)+store(34,20)+end;
}
void maxima() {
  // Another way to bracket the same values in the same order gives the same bytes, with any number of instructions.
  const std::string bracketed=four+sel(20,10,11)+sel(20,20,12)+sel(20,20,13)+store(34,20)+end;
  same(tree(10,11,12,13,"ge",""),bracketed,"a tree and a chain");
  same(bracketed,tree(10,11,12,13,"ge",""),"a chain and a tree");
  same(tree(10,11,12,13,"lt",""),four+sel(20,10,11,"(W) ","lt")+sel(20,20,12,"(W) ","lt")+sel(20,20,13,"(W) ","lt")+store(34,20)+end,
      "minima");
  // A sel ranks -0 below +0 and of two NaNs keeps the second (probed on the GPU), so only the last value's place counts.
  same(tree(10,11,12,13,"ge",""),tree(10,12,11,13,"ge",""),"signed values re-paired");
  same(tree(10,11,12,13),tree(10,12,11,13),"magnitudes re-paired");
  same(tree(10,11,12,13),tree(11,10,12,13),"the first value moved");
  differs(tree(10,11,12,13),tree(10,11,13,12),"the last value moved");
  differs(tree(10,11,12,13,"lt",""),tree(10,11,13,12,"lt",""),"the last value of a minimum moved");
  differs(tree(10,11,12,13),tree(10,11,12,12),"a value left out");
  differs(tree(10,11,12,13),tree(10,11,12,13,"lt"),"a minimum for a maximum");
  // Lanes of a wide maximum are the same as narrow ones.
  const std::string wide=load(10,30)+"(W) sel (2|M0) (ge)f0.0 r20.0<1>:f r10.0<1;1,0>:f r10.2<1;1,0>:f\n"
      "(W) sel (1|M0) (ge)f0.0 r22.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f\n"+store(34,22)+end;
  const std::string narrow=load(10,30)+"(W) sel (1|M0) (ge)f0.0 r20.0<1>:f r10.0<0;1,0>:f r10.2<0;1,0>:f\n"
      "(W) sel (1|M0) (ge)f0.0 r21.0<1>:f r20.0<0;1,0>:f r10.1<0;1,0>:f\n"
      "(W) sel (1|M0) (ge)f0.0 r22.0<1>:f r21.0<0;1,0>:f r10.3<0;1,0>:f\n"+store(34,22)+end;
  same(wide,narrow,"two lanes and then one, as a chain");
  const auto chain=[](uint32_t a, uint32_t b, uint32_t c, uint32_t d) {
    return load(10,30)+"(W) sel (1|M0) (ge)f0.0 r20.0<1>:f r10."+std::to_string(a)+"<0;1,0>:f r10."+std::to_string(b)+"<0;1,0>:f\n"
        "(W) sel (1|M0) (ge)f0.0 r21.0<1>:f r20.0<0;1,0>:f r10."+std::to_string(c)+"<0;1,0>:f\n"
        "(W) sel (1|M0) (ge)f0.0 r22.0<1>:f r21.0<0;1,0>:f r10."+std::to_string(d)+"<0;1,0>:f\n"+store(34,22)+end;
  };
  same(wide,chain(0,1,2,3),"the chain in lane order");
  differs(wide,chain(0,2,3,1),"a chain that ends on another value");
  // (abs) of a maximum of magnitudes changes nothing; of a maximum of signed values it does not reach the values.
  const auto again=[](std::string_view mod) {
    return four+sel(14,10,11,"(W) ","ge",mod)+sel(20,14,12,"(W) ","ge","(abs)")+store(34,20)+end;
  };
  const std::string flat=four+sel(20,10,11,"(W) ","ge","(abs)")+sel(20,20,12,"(W) ","ge","(abs)")+store(34,20)+end;
  same(flat,again("(abs)"),"(abs) of a maximum of magnitudes");
  differs(flat,again(""),"(abs) of a maximum of signed values");
  // The q16 kernels pair maxima of (abs) again.
  const auto levels=[](uint32_t b, uint32_t c) {
    return four+sel(14,10,11,"(W) ","ge","(abs)")+sel(15,11,12,"(W) ","ge","(abs)")+sel(16,12,13,"(W) ","ge","(abs)")+
        sel(17,13,10,"(W) ","ge","(abs)")+sel(21,14,b)+sel(22,c,17)+sel(20,21,22)+store(34,20)+end;
  };
  same(levels(15,16),levels(16,15),"maxima paired again");
  same(wide,load(10,30)+"(W) sel (1|M0) (ge)f0.0 r20.0<1>:f r10.0<0;1,0>:f r10.2<0;1,0>:f\n"
      "(W) sel (1|M0) (ge)f0.0 r20.1<1>:f r10.1<0;1,0>:f r10.3<0;1,0>:f\n"
      "(W) sel (1|M0) (ge)f0.0 r22.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f\n"+store(34,22)+end,"two narrow lanes for a wide one");
  // A running maximum over the rounds of a loop.
  const auto running=[](uint32_t peak, uint32_t a, uint32_t b, bool carried=true) {
    return imm(50,0)+"LTop:\n"+load(10,30)+load(11,31)+load(12,32)+load(13,33)+sel(21,a,b,"(W) ","ge","(abs)")+
        sel(22,a==10 && b==11 ? 12 : 11,13,"(W) ","ge","(abs)")+sel(23,21,22)+sel(peak,carried ? peak : 23,23)+
        "(W&f0.1) jmpi LTop\n"+store(34,peak)+end;
  };
  same(running(50,10,11),running(50,10,12),"re-paired inside a loop");
  differs(running(50,10,11),running(50,10,11,false),"a maximum that no longer carries");
}

void other_ways() {
  // Independent instructions may change places.
  same(imm(10,1)+imm(11,2)+add(12,10,10)+add(13,11,11)+store(14,12)+store(14,13)+end,
      imm(11,2)+add(13,11,11)+imm(10,1)+add(12,10,10)+store(14,12)+store(14,13)+end,"independent lines in another order");
  // A predicated sel and a predicated write over the other value are one thing.
  const std::string flag="(W) cmp (8|M0) (gt)f0.1 null<1>:f r10.0<1;1,0>:f 0.0:f\n";
  const std::string times="mul (8|M0) r21.0<1>:f r10.0<1;1,0>:f 32767.0:f\n";
  same(load(10,30)+flag+"(W) "+times+"(W&f0.1) sel (8|M0) r20.0<1>:f r21.0<1;1,0>:f 0.0:f\n"+store(34,20)+end,
      load(10,30)+flag+"(W) mov (8|M0) r21.0<1>:f 0.0:f\n(W&f0.1) "+times+store(34,21)+end,"a select as a predicated write");
  differs(load(10,30)+flag+"(W) "+times+"(W&f0.1) sel (8|M0) r20.0<1>:f r21.0<1;1,0>:f 0.0:f\n"+store(34,20)+end,
      load(10,30)+flag+"(W) mov (8|M0) r21.0<1>:f 0.0:f\n(W&~f0.1) "+times+store(34,21)+end,"the other predicate");
  // A value computed once and copied, and computed twice.
  same(load(10,30)+add(20,10,10)+add(21,10,10)+store(34,20)+store(34,21)+end,
      load(10,30)+add(20,10,10)+store(34,20)+store(34,20)+end,"a second computation dropped");
  // Code that moves out of a loop it must stay in.
  const auto sum=[](bool inside) {
    return imm(10,0)+imm(11,1)+(inside ? "LTop:\n"+add(10,10,11) : add(10,10,11)+"LTop:\n")+"(W&f0.0) jmpi LTop\n"+store(13,10)+end;
  };
  differs(sum(true),sum(false),"an add moved before its loop");
}
}

// A bitwise instruction on dwords; `rest` are the sources as written.
std::string bits(std::string_view op, uint32_t to, std::initializer_list<std::string> rest, std::string_view head="(W) ") {
  std::string out=std::string(head)+std::string(op)+" (8|M0) r"+std::to_string(to)+".0<1>:ud";
  for (const auto& source:rest) out+=" "+source;
  return out+"\n";
}
std::string r(uint32_t reg, std::string_view modifier="") { return std::string(modifier)+"r"+std::to_string(reg)+".0<1;1,0>:ud"; }

// A bfn is the function of its inputs that its number tabulates, src0 as 0xAA, src1 as 0xCC and src2 as 0xF0.
void logic() {
  const std::string three=load(10,30)+load(11,31)+load(12,32);
  const auto made=[&](const std::string& code) { return three+code+store(34,20)+end; };
  const std::string ands=made(bits("and",20,{r(10),r(11)})+bits("and",20,{r(20),r(12)}));
  same(ands,made(bits("bfn.0x80",20,{r(10),r(11),r(12)})),"two ands and a bfn");
  same(made(bits("bfn.0x80",20,{r(10),r(11),r(12)})),ands,"and back");
  same(ands,made(bits("bfn.0x80",20,{r(12),r(10),r(11)})),"a symmetric function takes its inputs in any order");
  same(ands,made(bits("and",20,{r(12),r(11)})+bits("and",20,{r(10),r(20)})),"ands bracketed another way");
  differs(ands,made(bits("bfn.0xFE",20,{r(10),r(11),r(12)})),"the table of an or");
  differs(ands,made(bits("bfn.0x88",20,{r(10),r(11),r(12)})),"a table without the third input");
  const std::string either=made(bits("and",20,{r(10),r(11)})+bits("or",20,{r(20),r(12)}));
  same(either,made(bits("bfn.0xF8",20,{r(10),r(11),r(12)})),"and, then or");
  differs(either,made(bits("bfn.0xF8",20,{r(10),r(12),r(11)})),"the inputs in the wrong places");
  differs(either,made(bits("bfn.0xEA",20,{r(10),r(11),r(12)})),"or, then and");
  // A minus on a logic source is a bitwise not, not a negation.
  const std::string but=made(bits("and",20,{r(10),r(11,"-")}));
  same(but,made(bits("bfn.0x22",20,{r(10),r(11),r(12)})),"and with a not");
  same(but,made(bits("not",20,{r(11)})+bits("and",20,{r(20),r(10)})),"not, then and");
  differs(but,made(bits("bfn.0x44",20,{r(10),r(11),r(12)})),"the other one inverted");
  differs(but,made(bits("and",20,{r(10),r(11)})),"the not left out");
  same(made(bits("xor",20,{r(10),r(11)})+bits("xor",20,{r(20),r(12)})),made(bits("bfn.0x96",20,{r(12),r(11),r(10)})),"xors");
  same(made(bits("xor",20,{r(10),r(11)})+bits("xor",20,{r(20),r(11)})),made(bits("or",20,{r(10),r(10)})),"an xor undone");
  same(made(bits("or",20,{r(10),r(10)})),made(mov(20,10)),"an or of a value with itself copies it");
  // Immediates, taken at the width the destination reads them: a :w keeps its sign.
  const std::string masked=made(bits("and",20,{r(10),"0xFF00:ud"})+bits("or",20,{r(20),r(11)}));
  same(masked,made(bits("bfn.0xEC",20,{r(10),r(11),"0xFF00:uw"})),"a mask as an immediate of a bfn");
  differs(masked,made(bits("bfn.0xEC",20,{r(10),r(11),"0xFF01:uw"})),"another mask");
  same(made(bits("and",20,{r(10),"-16:w"})),made(bits("and",20,{r(10),"0xFFFFFFF0:ud"})),"a negative word");
  differs(made(bits("and",20,{r(10),"-16:w"})),made(bits("and",20,{r(10),"0xFFF0:uw"})),"an unsigned word");
  same(made(bits("and",20,{r(10),"0xFFFFFFFF:ud"})),made(mov(20,10)),"a mask of all ones");
  // A chain over more inputs than one table holds still compares with itself under other names.
  const auto chain=[&](uint32_t sum) {
    std::string code=bits("or",sum,{r(10),r(11)});
    for (uint32_t reg=40;reg<48;++reg) code+=bits("or",sum,{r(sum),r(reg)});
    return made(code+mov(20,sum));
  };
  same(chain(20),chain(21),"a long chain");
  // A predicate keeps the old value in the lanes without it, either way.
  const std::string flag="(W) cmp (8|M0) (gt)f0.1 null<1>:d r10.0<1;1,0>:d 0:w\n";
  const auto guarded=[&](const std::string& code) { return made(flag+mov(20,12)+code); };
  same(guarded(bits("and",20,{r(20),r(10)},"(W&f0.1) ")),guarded(bits("bfn.0x88",20,{r(20),r(10),r(10)},"(W&f0.1) ")),
      "under a predicate");
  differs(guarded(bits("and",20,{r(20),r(10)},"(W&f0.1) ")),guarded(bits("and",20,{r(20),r(10)},"(W&~f0.1) ")),"the other one");
}

// An instruction that nothing in a loop feeds or overwrites may stand before the loop.
void hoisted() {
  // The loop behind a jump past it: moving a line in front of the label makes one more block there.
  const auto loop=[](const std::string& before, const std::string& body) {
    return load(11,31)+imm(10,0)+"(W&f0.1) jmpi LEnd\n"+before+"LTop:\n"+body+"(W&f0.0) jmpi LTop\n"+store(13,10)+
        "(W&f1.0) jmpi LEnd\n"+imm(10,5)+"LEnd:\n"+store(13,10)+end;
  };
  const std::string value=add(12,11,11), sum=add(10,10,12);
  same(loop("",value+sum),loop(value,sum),"a value computed before its loop");
  same(loop("",value+mov(14,11)+sum+store(15,14)),loop(value+mov(14,11),sum+store(15,14)),"two, one of them sent in the loop");
  same(loop("",value+sum),loop(add(22,11,11),add(10,10,22)),"and renamed on the way");
  differs(loop("",value+sum+add(11,11,11)),loop(value,sum+add(11,11,11)),"the loop writes its input");
  differs(loop("",value+sum+mov(12,10)),loop(value,sum+mov(12,10)),"the loop writes its output");
  differs(loop("",sum+value),loop(value,sum),"the loop reads its output before the line");
  differs(loop("",value+sum),loop(add(12,10,11),sum),"another value before the loop");
  // The same in a loop that lanes leave one by one, where a (W) line also reaches the lanes that wait.
  const auto lanes=[](const std::string& before, const std::string& body) {
    return load(11,31)+imm(10,0)+"(f0.1) goto (8|M0) LEnd LEnd\n"+before+"LTop:\n"+body+
        "(f0.0) goto.b (8|M0) LOut LTop\nLOut:\njoin (8|M0) LEnd\nLEnd:\njoin (8|M0) LNext\nLNext:\n"+store(13,10)+end;
  };
  same(lanes("",value+sum),lanes(value,sum),"before a loop of lanes");
  differs(lanes("",value+sum+mov(12,10)),lanes(value,sum+mov(12,10)),"and not where that loop writes its output");
}

int main() {
  sums();
  logic();
  hoisted();
  // A block of one dword, and four lanes of one: the rest of the register keeps what stood there.
  for (const std::string_view message:{"(1|M0) r10 r30 null:0 0x0 0x02108500","(4|M0) r10 r30 null:0 0x0 0x02100500"}) {
    const std::string partial="(W) send.ugm "+std::string(message)+" {$1}\nsync.allwr\n";
    differs(imm(10,1)+partial+store(34,10)+end,imm(10,2)+partial+store(34,10)+end,"behind a short load");
    same(imm(10,1)+partial+store(34,10)+end,imm(11,1)+mov(10,11)+partial+store(34,10)+end,"the same rest by another way");
  }
  const std::string plain=imm(10,1)+imm(11,2)+add(12,10,11)+store(13,12)+end;
  same(plain,plain,"the same file");
  const std::string renamed=imm(20,1)+imm(11,2)+add(22,20,11)+store(13,22)+end;
  same(plain,renamed,"two values under other names");
  const auto report=scan(plain,renamed);
  test_require(report.compared && !report.copies_before && !report.copies_after,"what was counted");
  maxima();
  other_ways();
  differs(plain,imm(20,1)+imm(11,2)+add(22,10,11)+store(13,22)+end,"a source left under the old name");
  differs(plain,imm(10,1)+imm(10,2)+add(12,10,10)+store(13,12)+end,"a value written over one that is still needed");
  const auto wrong=scan(plain,imm(10,1)+imm(11,2)+add(12,10,11)+store(13,11)+end);
  test_require(wrong.findings.size()==1 && wrong.findings[0].line==4 && wrong.findings[0].other==4 &&
      wrong.findings[0].message=="source 2 (r11) has what line 2 wrote; before, what line 3 wrote","the message");

  // Plain copies may go or come.
  const std::string copied=imm(10,1)+add(12,10,10)+mov(30,12)+store(13,30)+end;
  same(copied,imm(10,1)+add(30,10,10)+store(13,30)+end,"a copy dropped");
  same(imm(10,1)+add(30,10,10)+store(13,30)+end,copied,"a copy added");
  test_require(scan(copied,imm(10,1)+add(30,10,10)+store(13,30)+end).copies_before==1,"the copy counted");
  differs(copied,imm(10,1)+add(31,10,10)+store(13,30)+end,"a copy dropped, its source under the wrong name");
  // A converting or predicated mov is no plain copy.
  const std::string convert="(W) mov (8|M0) r30.0<1>:d r12.0<1;1,0>:f\n";
  same(add(12,10,10)+convert+store(13,30)+end,add(14,10,10)+"(W) mov (8|M0) r30.0<1>:d r14.0<1;1,0>:f\n"+store(13,30)+end,
      "a conversion renamed");

  // Messages: the address, the result and the data, each under its own length.
  const std::string read=imm(10,64)+load(20,10)+store(13,20)+end;
  same(read,imm(11,64)+load(21,11)+store(13,21)+end,"a load's address and result");
  differs(read,imm(11,64)+load(21,11)+store(13,20)+end,"a load's result left");
  differs(read,imm(11,64)+load(21,10)+store(13,21)+end,"a load's address left");

  // What the thread starts with keeps its register.
  differs(add(12,2,2)+store(13,12)+end,add(12,3,3)+store(13,12)+end,"another register of the payload");

  // Waits may move.
  same(plain,imm(10,1)+"sync.nop null\n"+imm(11,2)+add(12,10,11)+store(13,12)+end,"a wait added");

  // A loop carries a value around.
  const auto loop=[](uint32_t sum, uint32_t inside) {
    return imm(sum,0)+"LTop:\n"+add(sum,sum,inside)+"(W&f0.0) jmpi LTop\n"+store(13,sum)+end;
  };
  same(loop(10,11),loop(20,11),"a loop's sum renamed");
  differs(loop(10,11),imm(10,0)+"LTop:\n"+add(20,10,11)+"(W&f0.0) jmpi LTop\n"+store(13,20)+end,"a sum that no longer goes around");

  // Labels may change their names, flags their numbers.
  same("(W&f0.0) jmpi LA\n"+imm(10,1)+"LA:\n"+store(13,10)+end,"(W&f0.0) jmpi LB\n"+imm(10,1)+"LB:\n"+store(13,10)+end,"a label");
  const auto flags=[](std::string_view set, std::string_view used) {
    return "(W) cmp (8|M0) (lt)"+std::string(set)+" null<1>:ud r1.0<0;1,0>:ud 0x4:uw\n(W) cmp (8|M0) (gt)f1.1 null<1>:ud r1.1<0;1,0>:ud 0x4:uw\n"
        "("+std::string(used)+") mov (8|M0) r10.0<1>:ud 0x1:ud\n"+store(13,10)+end;
  };
  same(flags("f0.0","f0.0"),flags("f1.0","f1.0"),"a flag renamed");
  differs(flags("f0.0","f0.0"),flags("f1.0","f0.0"),"a flag renamed at its write only");

  // Lanes part at a goto. r60 holds `a`; some lanes write `b` over it. A (W) write between the two runs for all eight
  // lanes, so it must not take r60: the lanes that skipped still need `a` there.
  const auto parted=[](uint32_t temporary) {
    return imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(temporary,7)+store(13,temporary)+imm(60,2,"")+
        "LJoin:\njoin (8|M0) LNext\nLNext:\n"+store(13,60)+end;
  };
  same(parted(70),parted(71),"a temporary in a free register");
  differs(parted(70),parted(60),"a temporary over the value the waiting lanes hold");
  same(imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(61,2,"")+store(13,61)+"LJoin:\n"+end,
      imm(60,1)+"(f0.0) goto (8|M0) LJoin LJoin\n"+imm(62,2,"")+store(13,62)+"LJoin:\n"+end,"inside the stretch only");

  // A constant is one value, whichever instruction wrote it and into whichever part.
  const auto zeros=[](uint32_t second, uint32_t first_sum, uint32_t second_sum) {
    return imm(10,0)+imm(12,second)+add(14,first_sum,2)+add(15,second_sum,2)+store(13,14)+store(13,15)+end;
  };
  same(zeros(0,10,12),zeros(0,12,10),"two registers of zeros swapped");
  differs(zeros(1,10,12),zeros(1,12,10),"two constants swapped");
  const auto wide=[](std::string_view from) {
    return "(W) mov (16|M0) r10.0<1>:f 0.0:f\n(W) mov (16|M0) r12.0<1>:f 0.0:f\n(W) mov (8|M0) r20.0<1>:d "+std::string(from)+
        "<1;1,0>:f\n"+store(13,20)+end;
  };
  same(wide("r10.0"),wide("r13.0"),"the upper half of another block of zeros");

  // A part of the same write under the same line is told apart in words.
  const std::string part="(W) mov (1|M0) r30.0<1>:d r1.7<0;1,0>:d\n"+store(13,30)+end;
  const std::string other_part="(W) mov (1|M0) r30.0<1>:d r1.1<0;1,0>:d\n"+store(13,30)+end;
  const auto swapped=scan(part,other_part);
  test_require(!swapped.findings.empty() &&
      swapped.findings[0].message=="source 2 (r30) has another part of what r1 held at the start than before","another part");

  // Another value is an error at the message that gets it; another set of messages is refused.
  differs(plain,imm(10,1)+imm(11,3)+add(12,10,11)+store(13,12)+end,"another immediate");
  differs(plain,imm(10,1)+add(12,10,10)+store(13,12)+end,"an instruction gone");
  differs(plain,imm(10,1)+imm(11,2)+"(W) mul (8|M0) r12.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f\n"+store(13,12)+end,"another opcode");
  const auto a=test_value(parse_asm(plain));
  const auto twice=test_value(parse_asm(imm(10,1)+imm(11,2)+add(12,10,11)+store(13,12)+store(13,12)+end));
  test_require(!check_renamed(a,twice),"a message more");

  // An accumulator is one more register for FP32: it holds the same 32 bits.
  const auto sum=[](const std::string& at, const std::string& type, std::string_view between="") {
    const std::string source=at+"<1;1,0>:"+type+" ", value="r10.0<1;1,0>:"+type;
    return load(10,30)+"(W) mul (8|M0) "+at+"<1>:"+type+" "+value+" "+value+"\n"+std::string(between)+
        "(W) add (8|M0) r20.0<1>:"+type+" "+source+value+"\n"+store(34,20)+end;
  };
  same(sum("r6.0","f"),sum("acc0.0","f"),"a product kept in an accumulator");
  same(sum("acc1.0","f"),sum("r6.0","f"),"and taken out of one");
  differs(sum("r6.0","d"),sum("acc0.0","d"),"an integer accumulator is wider than a register");
  differs(sum("r6.0","f"),sum("acc0.0","f","(W) addc (8|M0) r40.0<1>:ud r41.0<1;1,0>:ud r42.0<1;1,0>:ud {AccWrEn}\n"),
      "an accumulator written over");

  // What goes through a0 is not followed, and said so.
  const std::string indirect="(W) mov (8|M0) r10.0<1>:ud r[a0.0]<1,0>:ud\n"+store(13,10)+end;
  const auto through=scan(indirect,indirect);
  test_require(through.findings.size()==1 && through.findings[0].level==AsmLevel::warning && through.findings[0].line==1,"a0");
}

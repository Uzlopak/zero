#include "core/test_support.hpp"
#include "check_forms.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(std::string_view text, uint32_t simd=8) {
  // The jumps tried here need their labels.
  const std::string code=std::string(text)+"\nL1:\nL2:\n";
  const auto program=test_value(parse_asm(code));
  AsmInfo info;
  info.simd=simd;
  return test_value(check_forms(program,info));
}
// `bad` gives one finding on its line, `good` none.
void row(std::string_view bad, std::string_view good, std::string_view says, AsmLevel level=AsmLevel::error) {
  const auto hits=scan(bad);
  test_require(hits.size()==1 && hits[0].line==1 && hits[0].rule=="forms" && hits[0].level==level &&
      hits[0].message.find(says)!=std::string::npos,bad);
  test_require(scan(good).empty(),good);
}
}

int main() {
  row("mul (8|M0) r40.0<1>:d r16.0<8;8,1>:d r17.0<8;8,1>:d","mul (8|M0) r40.0<1>:d r16.0<8;8,1>:d r17.0<8;8,1>:w","32-bit");
  row("mul (1|M0) r40.0<1>:d r16.0<0;1,0>:ud 0x10000:ud","mul (1|M0) r40.0<1>:d r16.0<0;1,0>:ud 0x400:uw","32-bit");
  row("mul (8|M0) r40.0<1>:q r16.0<8;8,1>:w r17.0<8;8,1>:w","mul (8|M0) r40.0<1>:d r16.0<8;8,1>:w r17.0<8;8,1>:w","64-bit");
  row("mad (8|M0) r40.0<1>:q r16.0<8;0>:q r17.0<8;0>:w r18.0<2>:w","mad (8|M0) r40.0<1>:d r16.0<8;0>:d r17.0<8;0>:w r18.0<2>:w","64-bit");
  row("and (8|M0) r40.0<1>:q r16.0<8;8,1>:ud 1:ud","and (8|M0) r40.0<1>:ud r16.0<8;8,1>:ud 1:ud","64-bit");
  row("add (4|M0) r40.0<1>:q r16.0<4;4,1>:q r17.0<4;4,1>:q","add (4|M0) r40.0<1>:d r16.0<4;4,1>:d r17.0<4;4,1>:d","64-bit");
  row("mov (1|M0) r28.0<1>:uq r29.0<0;1,0>:uq","mov (1|M0) r28.0<1>:ud r29.0<0;1,0>:ud","64-bit");
  row("send.tgm (8|M0) r40 r24 null:0 a0.0 0x24101502","send.tgm (1|M0) r80 r127 null:0 0x0 0x0210001F","typed");
  row("send.tgm (8|M0) null r24 r21:1 a0.0 0x24001506","send.ugm (8|M0) null r24 r21:1 a0.0 0x24001506","typed");
  row("send.ugm (1|M0) r80 r127 null:0 0x0 0x02100A1F","send.ugm (1|M0) r80 r127 null:0 0x0 0x0210061F","sysrel");
  row("sync.host null","sync.allwr null","hangs");
  row("send.ugm (1|M0) r40 r8 null:0 0x0 0x02800403","send.ugm (1|M0) r40 r8 null:0 0x0 0x02800580","2D block");
  row("send.ugm (1|M0) null r3 r40:8 0x0 0x02000407","send.ugm (1|M0) null r3 r40:8 0x0 0x02000404","2D block");
  row("mad (8|M0) r40.0<1>:f r16.0<1;0>:f r17.0<1;0>:f r18.0<1>:bf","mad (8|M0) r40.0<1>:f r16.0<1;0>:f r17.0<1;0>:bf r18.0<1>:f",
      "third source");
  row("mad (8|M0) r40.0<1>:f r16.0<1;0>:f r17.0<1;0>:hf r18.0<1>:f","mad (8|M0) r40.0<1>:hf r16.0<1;0>:hf r17.0<1;0>:hf r18.0<1>:hf",
      ":hf");
  row("mad (8|M0) r40.0<1>:hf r16.0<1;0>:f r17.0<1;0>:f r18.0<1>:f","mad (8|M0) r40.0<1>:f r16.0<1;0>:f r17.0<1;0>:f r18.0<1>:f",
      ":hf");
  // An unpacked or scalar half-float source beside :f reads right.
  test_require(scan("mad (8|M0) r40.0<1>:f r16.0<1;0>:f r17.0<2;0>:hf r18.3<0>:hf").empty(),"unpacked and scalar :hf");
  row("mov (8|M0) r40.0<1>:f r16.0<2;1,0>:bf","mov (8|M0) r40.0<1>:f r16.0<2;1,0>:hf","whole dword");
  row("(W) mov (16|M0) r40.0<1>:hf r16.0<1;1,0>:f","(W) mov (8|M0) r40.0<1>:hf r16.0<1;1,0>:f","lanes 8-15");
  test_require(scan("mov (16|M0) r40.0<1>:f r16.0<1;1,0>:hf",16).empty(),"the way back is right");
  // A destination of stride 2 fills two registers like dwords do; vae_prep runs it and matches the CPU reference.
  test_require(scan("(W) mov (16|M0) r40.0<2>:hf r16.0<1;1,0>:f").empty(),"a strided destination");
  row("add (8|M0) r40.0<1>:f r16.0<2;1,0>:f 1.0:f","add (8|M0) r40.0<1>:f r16.0<1;1,0>:f 1.0:f","lane for lane");
  row("dpas.4x8 (8|M0) r16:f null:f r32:hf r40.0:hf","dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf","depth");
  row("(f0.0) dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf","(W) dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf","predicated");
  row("dpas.8x8 (8|M0) r16:f null:f r[a0.0]:hf r40.0:hf","dpas.8x8 (8|M0) r16:f r17:f r32:hf r40.0:hf","indirect");
  row("dpas.8x8 (8|M0) r16:f null:f r32:hf r40.4:hf","dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf","subregister");
  row("dpas.8x8 (8|M0) r16.4:f null:f r32:hf r40.0:hf","dpas.8x8 (8|M0) r16.0:f null:f r32:hf r40.0:hf","subregister");
  row("dpasw.8x8 (8|M0) r16:d null:d r32.8:b r40.0:b","dpasw.8x8 (8|M0) r16:d null:d r32.0:b r40.0:b","subregister");
  for (const std::string_view jump:{"brd (8|M0) L1","brc (8|M0) L1 L1","(f0.0) halt (8|M0) L1 L1"}) {
    const auto hits=scan(jump);
    test_require(hits.size()==1 && hits[0].message.find("lanes off")!=std::string::npos,jump);
  }
  test_require(scan("(f0.0) goto (8|M0) L1 L1\njoin (8|M0) L2\n").empty(),"goto and join are right");
  row("add (16|M0) r40.0<1>:uw r16.0<1;1,0>:uw 1:uw","(W) add (16|M0) r40.0<1>:uw r16.0<1;1,0>:uw 1:uw","(W)");
  // What the assembler refuses, and an offset no indirect operand holds.
  for (const std::string_view refused:{"math.idiv (8|M0) r10.0<1>:d r12.0<1;1,0>:d r14.0<1;1,0>:d","math.pow (8|M0) r10.0<1>:f r12.0<1;1,0>:f r14.0<1;1,0>:f",
      "srnd (8|M0) r10.0<1>:f r12.0<1;1,0>:f","madw (8|M0) r10.0<1>:d r12.0<1;0>:d r14.0<1;0>:d r16.0<1>:d","sync.fence null"}) {
    const auto hits=scan(refused);
    test_require(hits.size()==1 && hits[0].level==AsmLevel::error && hits[0].message.find("assembler")!=std::string::npos,refused);
  }
  row("mov (1|M0) r10.0<1>:ud r[a0.0,512]<0;1,0>:ud","mov (1|M0) r10.0<1>:ud r[a0.0,511]<0;1,0>:ud","511");
  row("mov (1|M0) r[a0.2,-516]<1>:ud r10.0<0;1,0>:ud","mov (1|M0) r[a0.2,-512]<1>:ud r10.0<0;1,0>:ud","-512");
  test_require(scan("add (16|M0) r40.0<1>:f r16.0<1;1,0>:f 1.0:f",16).empty(),"a SIMD16 kernel has all its lanes");
  test_require(scan("(f0.0) goto (16|M0) L1 L1\njoin (16|M0) L2\n(f0.1) while (16|M0) L1\n").empty(),"jumps are lane masks");
  const auto two=scan("sync.host null\nbrd (8|M0) L1\n");
  test_require(two.size()==2 && two[1].line==2,"every line is checked");

  // Regions the GPU reads another way (studio/_opcodes/README.md).
  row("add (8|M0) r42.0<1>:d r16.0<8;8,1>:d r17.0<8;8,1>:ub","add (8|M0) r42.0<1>:d r16.0<8;8,1>:ub r17.0<8;8,1>:d","as words");
  row("mov (8|M0) r40.0<1>:f r16.0<8;8,1>:uw","mov (8|M0) r40.0<1>:f r16.0<8;8,1>:ud","dword");
  row("mov (8|M0) r40.0<1>:f r16.0<1;1,0>:ub","mov (8|M0) r40.0<1>:f r16.0<4;1,0>:ub","dword");
  row("mov (8|M0) r40.0<2>:hf r16.1<2;1,0>:uw","mov (8|M0) r40.0<2>:hf r16.0<2;1,0>:uw","dword");
  test_require(scan("mov (8|M0) r40.0<1>:f r16.3<0;1,0>:uw").empty(),"a scalar broadcast");
  row("mov (4|M0) r2.0<1>:ud 0xC080400:uv","mov (8|M0) r7.0<1>:uw 0x10101010:uv","nibble",AsmLevel::warning);
  row("mac (8|M0) r40.0<1>:d r16.0<8;8,1>:d r17.0<8;8,1>:d","mac (8|M0) r40.0<1>:d r16.0<8;8,1>:d r17.0<8;8,1>:w","17");
  row("dp4a (8|M0) r40.0<1>:d r16.0<8;0>:d r17.0<8;0>:b r18.0<1>:b","dp4a (8|M0) r40.0<1>:d r16.0<8;0>:d r17.0<8;0>:d r18.0<1>:d",
      "dp4a");
  row("mad (8|M0) r40.0<1>:d r16.0<8;0>:d r17.0<8;0>:w r18.0<1>:w","mad (8|M0) r40.0<1>:d r16.0<8;0>:d r17.0<8;0>:w r18.0<2>:w",
      "third source");
  row("add3 (8|M0) r40.0<1>:d r16.0<0;0>:d r17.0<1;0>:uw r18.0<1>:uw","add3 (8|M0) r40.0<1>:d r16.0<0;0>:d r17.0<1;0>:uw r18.0<0>:d",
      "third source");
  row("mov (8|M0) r26.0<1>:f r102.0<2;1,0>:f","mov (8|M0) r26.0<1>:ud r102.0<2;1,0>:ud","lane for lane");
  row("mad (8|M0) acc0.0<1>:f r19.0<1;0>:f r26.0<8;2>:f r49.0<1>:f","mad (8|M0) acc0.0<1>:f r19.0<1;0>:f r26.0<1;0>:f r49.0<1>:f",
      "lane for lane");
  row("add (4|M0) r26.0<1>:f r1.0<8;4,2>:f r2.0<4;4,1>:f","add (4|M0) r26.0<1>:f r1.0<4;4,1>:f r2.0<4;4,1>:f","lane for lane");
  row("add (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r40.0<0;4,1>:f","add (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r40.0<0;1,0>:f","lane for lane");
  test_require(scan("mad (8|M0) r40.0<1>:f r16.3<0;0>:f r17.0<1;0>:bf r18.0<1>:f").empty(),"a scalar and a packed :bf");
  test_require(scan("add (4|M0) r40.4<1>:f r16.4<1;1,0>:f r17.4<1;1,0>:f").empty(),"the same places");
  test_require(scan("mov (1|M0) r40.0<1>:f r16.3<1;1,0>:f").empty(),"one lane");
  row("mov (8|M0) r20.0<1>:f r[a0.0]<1,0>:f","mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud","pointer");
  test_require(scan("mov (1|M0) r14.1<1>:f r[a0.12]<0;1,0>:f").empty(),"one pointer");
  row("send.slm (8|M0) r62 r105 r22:1 0x0 0x02100513","send.slm (8|M0) r62 r105 r22:1 0x0 0x02100516","fadd");
  row("send.slm (8|M0) r66 r107 r110:2 0x0 0x0220070C","send.slm (8|M0) r56 r102 r21:1 0x0 0x0210050C","iadd");
  row("dpas.8x8 (16|M0) r16:f null:f r32:hf r40.0:hf","dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf","8 lanes");
  row("dpas.8x8 (8|M0) r16:ud null:ud r32:b r40.0:b","dpas.8x8 (8|M0) r16:d null:d r32:b r40.0:b","signed");

  // Conversions that only `:f` stands on both sides of.
  row("mov (8|M0) r10.0<1>:hf r20.0<1;1,0>:bf","mov (8|M0) r10.0<1>:f r20.0<1;1,0>:bf","raw bits");
  row("mov (8|M0) r11.0<1>:d r20.0<1;1,0>:bf","mov (8|M0) r11.0<1>:bf r20.0<1;1,0>:bf","raw bits");
  row("mov (8|M0) r12.0<1>:bf r20.0<1;1,0>:hf","mov (8|M0) r12.0<1>:bf r20.0<1;1,0>:f","garbage");
  row("mov (8|M0) r13.0<1>:bf r20.0<1;1,0>:d","mov (8|M0) r13.0<1>:ud r20.0<1;1,0>:uw","garbage");
  row("mad (8|M0) r14.0<1>:hf r23.0<1;0>:hf r21.0<1;0>:bf r22.0<1>:hf","mad (8|M0) r14.0<1>:hf r23.0<1;0>:hf r21.0<1;0>:hf r22.0<1>:hf",
      ":bf source");
  row("(W) mov (16|M0) r15.0<1>:hf r20.0<1;8,2>:hf","(W) mov (16|M0) r15.0<1>:uw r20.0<1;8,2>:uw","unchanged");
  row("add (8|M0) r16.0<1>:f r24.4<1;1,0>:f r25.0<1;1,0>:f","add (8|M0) r16.0<1>:f r24.4<0;1,0>:f r25.0<1;1,0>:f","lane for lane");
  row("mul (8|M0) r16.0<1>:f r25.0<1;1,0>:f r24.2<1;1,0>:f","mov (4|M0) r16.0<1>:ud r24.4<1;1,0>:ud","lane for lane");
  row("add (8|M0) r16.0<1>:hf r24.4<1;1,0>:hf r25.0<1;1,0>:hf","add (8|M0) r16.0<1>:hf r24.0<1;1,0>:hf r25.0<1;1,0>:hf",".0");
  test_require(scan("mov (8|M0) r16.0<1>:f r24.8<1;1,0>:hf").empty(),"the upper half of packed :hf");
  // A flag read as a register: the shape that once read a stale bit.
  row("(W) or (1|M0) f1.0<1>:uw f1.0<0;1,0>:uw f1.1<0;1,0>:uw","(W) and (1|M0) f0.0<1>:uw f0.0<0;1,0>:uw r14.2<0;1,0>:uw",
      "stale");

  // Waits the assembler refuses: probed one line each with iga64 for the Arc 140T.
  const std::string alu="add (8|M0) r10.0<1>:f r11.0<1;1,0>:f r12.0<1;1,0>:f ";
  const std::string send="send.slm (8|M0) r10 r11 null:0 0x0 0x02100500 ";
  const std::string math="math.inv (8|M0) r10.0<1>:f r11.0<8;8,1>:f ";
  const std::string matrix="dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf ";
  for (const std::string& line:{alu+"{M@1}",alu+"{@1,@2}",alu+"{F@1,I@1}",send+"{$1,$2}",send+"{$1,$2.dst}",alu+"{$1.dst,$2.dst}",
      send+"{@1,$1}",send+"{F@1,$1}",send+"{A@1,$1.dst}",math+"{A@1,$1}",math+"{@1,$1.dst}",matrix+"{A@1,$1}",matrix+"{@1,$1.src}",
      alu+"{@1,$1}",alu+"{A@1,$1.dst}",alu+"{F@1,$1.dst}",alu+"{@1,$1.src}"}) {
    const auto hits=scan(line);
    test_require(hits.size()==1 && hits[0].level==AsmLevel::error && hits[0].message.find("wait")!=std::string::npos,line);
  }
  for (const std::string& line:{alu+"{A@1}",alu+"{F@1,Compacted}",alu+"{$1.dst}",alu+"{@1,$1.dst}",send+"{A@1,$1}",
      send+"{$1}",math+"{@2,$3}",matrix+"{@1,$2}",std::string("sync.nop null {@1,$1.dst}"),
      std::string("(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {A@1,$1,EOT}")})
    test_require(scan(line).empty(),line);

  // A compressed instruction runs lanes 0-7 and then 8-15: the second half must not read what the first one wrote.
  const auto overlap=[](std::string_view bad, std::string_view good) { row(bad,good,"second half",AsmLevel::warning); };
  overlap("(W) math.exp (16|M0) r80.0<1>:f r79.0<1;1,0>:f","(W) math.exp (16|M0) r80.0<1>:f r80.0<1;1,0>:f");
  // A source one register above the destination is read before anything writes it.
  overlap("(W) add (16|M0) r40.0<1>:f r20.0<1;1,0>:f r39.0<1;1,0>:f","(W) add (16|M0) r40.0<1>:f r20.0<1;1,0>:f r41.0<1;1,0>:f");
  overlap("(W) add (16|M0) r40.0<1>:f r40.3<0;1,0>:f r20.0<1;1,0>:f","(W) add (16|M0) r40.0<1>:f r41.3<0;1,0>:f r20.0<1;1,0>:f");
  // Widening: lanes 8-15 of the source are the upper half of one register.
  overlap("(W) mov (16|M0) r40.0<1>:f r40.0<1;1,0>:hf","(W) mov (16|M0) r40.0<1>:f r41.0<1;1,0>:hf");
  // Narrowing: the destination is one register, but the instruction still runs in two halves.
  overlap("(W) mov (16|M0) r41.0<1>:uw r40.0<1;1,0>:ud","(W) mov (16|M0) r40.0<1>:uw r40.0<1;1,0>:ud");
  overlap("(W) mov (8|M0) r40.0<2>:ud r40.0<1;1,0>:ud","(W) mov (8|M0) r40.0<2>:ud r41.0<1;1,0>:ud");
  overlap("(W) add (32|M0) r40.0<1>:uw r39.0<1;1,0>:uw 1:uw","(W) add (32|M0) r40.0<1>:uw r40.0<1;1,0>:uw 1:uw");
  for (const std::string_view fine:{
      "(W) add (16|M0) r40.0<1>:f r40.0<1;1,0>:f r42.0<1;1,0>:f",                       // in place
      "(W) mad (16|M0) r40.0<1>:f r40.0<1;0>:f r42.0<1;0>:f r44.0<1>:f",
      "(W) add (16|M0) r40.0<1>:uw r40.0<0;1,0>:uw 1:uw",                               // words: one native instruction
      "(W) add (16|M0) r40.0<1>:uw r40.1<1;1,0>:uw 1:uw",
      "add (8|M0) r40.0<1>:f r40.3<0;1,0>:f r39.0<1;1,0>:f",                            // 8 lanes: one register
      "(W) add (16|M0) r40.0<1>:f r[a0.0]<1;1,0>:f r20.0<1;1,0>:f",                     // no register number to compare
      "(W) add (16|M0) r[a0.0]<1>:f r40.0<1;1,0>:f r20.0<1;1,0>:f",
      "(W) cmp (16|M0) (lt)f0.0 null<1>:f r40.0<0;1,0>:f r20.0<1;1,0>:f",
      "dpas.8x8 (8|M0) r40:f r40:f r48:hf r56.0:hf"})
    test_require(scan(fine).empty(),fine);

  // A response over the message's own payload: of the address, of the data, and in a later register of a long one.
  const auto response=[](std::string_view bad, std::string_view good) { row(bad,good,"own payload",AsmLevel::warning); };
  response("send.ugm (8|M0) r75 r74 null:0 0x0 0x04100580","send.ugm (8|M0) r76 r74 null:0 0x0 0x04100580");
  response("send.slm (8|M0) r21 r8 r20:2 0x0 0x0210050C","send.slm (8|M0) r22 r8 r20:2 0x0 0x0210050C");
  response("send.slm (1|M0) r40 r47 null:0 0x0 0x0280F500","send.slm (1|M0) r40 r48 null:0 0x0 0x0280F500");
  response("(W) send.ugm (16|M0) r40 r39 null:0 0x0 0x04200580","(W) send.ugm (16|M0) r40 r38 null:0 0x0 0x04200580");
  // A store answers nothing.
  test_require(scan("send.ugm (8|M0) null r74 r74:1 0x0 0x04000504").empty(),"a store from its address register");

  // A macro: the first dpas has {Atomic} and no token, the next one of the same kind follows.
  const std::string_view pair="dpas.8x8 (8|M0) r16:f r16:f r32:hf r40.0:hf {Atomic}\n";
  test_require(scan(std::string(pair)+"dpas.8x8 (8|M0) r17:f r17:f r32:hf r48.0:hf {$1}\n").empty(),"a macro");
  for (const std::string_view next:{"add (8|M0) r1.0<1>:d r2.0<1;1,0>:d 1:w\n","dpasw.8x8 (8|M0) r17:f r17:f r32:hf r48.0:hf {$1}\n",""}) {
    const auto hits=scan(std::string(pair)+std::string(next));
    test_require(hits.size()==1 && hits[0].line==1 && hits[0].message.find("Atomic")!=std::string::npos,"a broken macro");
  }
  test_require(scan("add (8|M0) r1.0<1>:d r2.0<1;1,0>:d 1:w {Atomic}\nadd (8|M0) r3.0<1>:d r2.0<1;1,0>:d 1:w\n").size()==1,
      "only dpas forms a macro");

  // What the kernel's .ze_info rules out.
  const auto kernel=[](std::string_view text, const AsmInfo& info) {
    const auto program=test_value(parse_asm(text));
    return test_value(check_forms(program,info));
  };
  const std::string_view shared="dpasw.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf";
  AsmInfo info;
  info.group={16,1,1};
  info.simd=8;
  test_require(kernel(shared,info).empty(),"two threads to a pair");
  info.group={24,1,1};
  test_require(kernel(shared,info).size()==1,"three threads");
  info.group={16,1,1};
  info.eufusion_off=true;
  test_require(kernel(shared,info).size()==1,"fusion off");
  info.eufusion_off=false;
  info.barriers=2;
  test_require(kernel("sync.bar null\nsync.bar null\n",info).size()==1,"two barriers");
  return 0;
}

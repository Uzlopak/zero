#include "core/test_support.hpp"
#include "check_map.hpp"
#include <string>
using namespace zero;

namespace {
RegisterMap scan(const std::string& text, size_t first, size_t last) {
  const auto program=test_value(parse_asm(text));
  return test_value(register_map(program,128,first,last));
}
// The states of the named registers on one line.
std::string at(const std::string& text, size_t line, std::initializer_list<uint32_t> registers) {
  const auto map=scan(text,line,line);
  std::string out;
  for (const uint32_t r:registers) out+=map.state[r];
  return out;
}
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
}

int main() {
  const std::string text=
      "(W) mov (8|M0) r10.0<1>:ud 0x1:ud\n"                                  // 1
      "(W) send.slm (1|M0) r20 r10 null:0 0x0 0x0210C500 {$1}\n"             // 2
      "(W) mov (8|M0) r30.0<1>:ud 0x0:ud\n"                                  // 3
      "sync.nop null {$1.dst}\n"                                             // 4
      "(W) mov (8|M0) r40.0<1>:ud r20.0<1;1,0>:ud\n"                         // 5
      "(W) mov (8|M0) r41.0<1>:ud r30.0<1;1,0>:ud\n"                         // 6
      "(W) send.slm (1|M0) null r40 r41:1 0x0 0x02000504 {$4}\n"+end;        // 7, 8
  test_require(at(text,1,{10,20,30,127,50})=="u..v.","before the load");
  test_require(at(text,3,{10,20,30,40})=="slu.","the load under way");
  test_require(at(text,5,{10,20,30,40})==".uvu","after the wait");
  const auto map=scan(text,2,3);
  test_require(map.state.size()==128 && map.open.size()==1 && map.open[0]==std::pair<uint32_t,uint32_t>{20,1},"what is open");
  test_require(map.state[20]=='l' && map.state[10]=='s' && map.state[30]=='u',"the worst over the lines");
  const auto text2=describe_map(map);
  test_require(text2.find("lines 2-3")!=std::string::npos && text2.find("$1: r20\n")!=std::string::npos &&
      text2.find("r21(10)")!=std::string::npos && text2.find(" r20(")==std::string::npos,"the text");
  // Registers next to each other under one token are one range.
  const RegisterMap many{1,1,std::string(16,'l'),{{3,2},{4,2},{5,2},{9,2},{4,7}},{}};
  test_require(describe_map(many).find("$2: r3-5 r9\n")!=std::string::npos && describe_map(many).find("$7: r4\n")!=std::string::npos,
      "ranges by token");

  // A loop keeps what it needs in the next round.
  const std::string loop="(W) mov (8|M0) r10.0<1>:f 0.0:f\nLTop:\n(W) mov (8|M0) r11.0<1>:f 0.0:f\n"
      "(W) add (8|M0) r10.0<1>:f r10.0<1;1,0>:f r11.0<1;1,0>:f\n(W&f0.0) jmpi LTop\n"+end;
  test_require(at(loop,3,{10,11,12})=="vu.","a sum carried around");

  // Lanes that skipped the stretch still hold r60, though the thread writes it again there before the next read.
  const std::string parted="(W) mov (8|M0) r60.0<1>:ud 0x1:ud\n"             // 1
      "(f0.0) goto (8|M0) LJoin LJoin\n"                                     // 2
      "(W) mov (8|M0) r70.0<1>:ud 0x7:ud\n"                                  // 3
      "mov (8|M0) r60.0<1>:ud 0x2:ud\n"                                      // 4
      "LJoin:\njoin (8|M0) LNext\nLNext:\n"                                  // 5..
      "(W) mov (8|M0) r80.0<1>:ud r60.0<1;1,0>:ud\n"+end;
  test_require(at(parted,3,{60,70,71})=="vu.","a value the waiting lanes keep");

  // Math is waited for by token like a load. A range with no instruction is an error.
  const std::string math="math.exp (8|M0) r40.0<1>:f r41.0<1;1,0>:f {$2}\n(W) mov (8|M0) r42.0<1>:f 0.0:f\nsync.allwr\n"+end;
  test_require(at(math,2,{40,41,42})=="lsu","math under way");
  const auto program=test_value(parse_asm(text));
  test_require(!register_map(program,128,100,200),"lines without an instruction");

  // A value only a0 reads is not free: r30 has no line that names it again, but the read of line 3 reaches it.
  const std::string table="(W) mov (8|M0) r30.0<1>:ud 0x1:ud\n"              // 1
      "(W) mov (1|M0) a0.4<1>:uw 960:uw\n"                                   // 2
      "(W) mov (8|M0) r10.0<1>:ud r[a0.4]<1;1,0>:ud\n"                       // 3
      "(W) mov (8|M0) r11.0<1>:ud r10.0<1;1,0>:ud\n"+end;                    // 4
  test_require(at(table,2,{30,31})=="a.","read through a0 later; r31 is out of its reach");
  test_require(at(table,4,{30})==".","and free behind the last read");
  const auto read=describe_map(scan(table,2,2));
  const size_t own=read.find("only a0 may use them");
  test_require(own!=std::string::npos && read.find("r30(15)",own)!=std::string::npos &&
      read.substr(0,own).find("r30(")==std::string::npos,"not on the free list, on its own one");
  test_require(read.find("r30: 3\n")!=std::string::npos,"the line that reads it");
  // A register nothing has written holds nothing, however far a0 reaches.
  const std::string far="(W) mov (8|M0) r30.0<1>:ud 0x1:ud\n(W) mov (1|M0) a0.4<1>:uw r5.0<0;1,0>:uw\n"
      "(W) mov (8|M0) r10.0<1>:ud r[a0.4]<1;1,0>:ud\n"+end;
  test_require(at(far,2,{30,31})=="a.","an unknown address");
  // A value put where a0 writes would be lost.
  const std::string into="(W) mov (1|M0) a0.4<1>:uw 960:uw\n(W) mov (8|M0) r[a0.4]<1>:ud r20.0<1;1,0>:ud\n"+end;
  test_require(at(into,2,{30,31})=="a.","written through a0");
  // A name beats a0.
  const std::string both="(W) mov (8|M0) r30.0<1>:ud 0x1:ud\n(W) mov (1|M0) a0.4<1>:uw 960:uw\n"
      "(W) mov (8|M0) r10.0<1>:ud r[a0.4]<1;1,0>:ud\n(W) mov (8|M0) r11.0<1>:ud r30.0<1;1,0>:ud\n"+end;
  test_require(at(both,2,{30})=="v","a value a line names later");
  // A message whose length is in a register is not counted, and the map says which lines.
  const auto unknown=scan("(W) send.ugm (8|M0) r10 r11 null:0 a0.2 a0.0 {$0}\nsync.nop null {$0.dst}\n"+end,1,1);
  test_require(unknown.unknown==std::vector<size_t>{1},"an unknown length");
  test_require(scan(far,2,2).unknown.empty(),"an indirect operand is no message");
}

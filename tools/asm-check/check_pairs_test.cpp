#include "core/test_support.hpp"
#include "check_pairs.hpp"
#include <string>
using namespace zero;

namespace {
AsmInfo group(uint32_t items) {
  AsmInfo info;
  info.simd=8;
  info.group={items,1,1};
  return info;
}
std::vector<Finding> scan(std::string_view text, const AsmInfo& info=group(16)) {
  const auto program=test_value(parse_asm(text));
  return test_value(check_pairs(program,info));
}
bool says(const Finding& f, std::string_view what) { return f.message.find(what)!=std::string::npos; }

// r5 holds a bit of the thread number, f0.0 compares it.
const std::string head="(W) and (1|M0) r5.0<1>:ud r0.2<0;1,0>:ud 0x1:ud\n(W) cmp (1|M0) (eq)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:uw\n";
const std::string dpasw="dpasw.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf\n";
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
void one(const std::string& text, size_t line, bool matrix, std::string_view what) {
  const auto found=scan(text);
  test_require(found.size()==1 && found[0].line==line && found[0].rule=="pairs" && found[0].level==AsmLevel::warning &&
      says(found[0],"dpasw")==matrix,what);
}
const std::string on_group="(W) cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud 4:uw\n(W&f0.0) jmpi LEnd\n"+dpasw+"LEnd:\n"+end;
}

int main() {
  one(head+"(W&f0.0) jmpi LEnd\n"+dpasw+"LEnd:\n"+end,3,true,"a dpasw behind a split jmpi");
  one(head+"(~f0.0) goto (8|M0) L1 L2\nnop\nL1:\n"+dpasw+"L2:\njoin (8|M0) L3\nL3:\n"+end,3,true,"a dpasw inside a split goto");
  one(head+"(W&f0.0) jmpi LMeet\nnop\nLMeet:\n"+dpasw+end,3,false,"a jmpi before the threads meet again is still not allowed");
  test_require(scan(head+"(~f0.0) goto (8|M0) L1 L1\nL1:\n"+dpasw+end).empty(),"a goto with no dpasw behind it");
  // The other thread of the pair may run a goto's region with its lanes off, and there its (W) messages still go out.
  const auto region=[](std::string_view guard) {
    return head+"(~f0.0) goto (8|M0) L1 L1\n"+std::string(guard)+
        "send.ugm (8|M0) r80 r127 null:0 0x0 0x02100500\nL1:\njoin (8|M0) L2\nL2:\n"+end;
  };
  const auto sent=scan(region("(W) "));
  test_require(sent.size()==1 && sent[0].line==4 && sent[0].other==3 && sent[0].level==AsmLevel::report && says(sent[0],"(W)"),
      "a (W) message behind a split goto");
  test_require(scan(region("")).empty() && scan(region("(W&f0.1) ")).empty(),"a message the lanes guard");
  // Sent by (W) as well: local memory read for nothing cannot fault and changes nothing another thread sees.
  const auto local=[&](std::string_view message) {
    return scan(head+"(~f0.0) goto (8|M0) L1 L1\n"+std::string(message)+"\nL1:\njoin (8|M0) L2\nL2:\n"+end);
  };
  test_require(local("(W) send.slm (1|M0) r80 r127 null:0 0x0 0x0210C500").empty(),"a (W) load of local memory");
  test_require(local("(W) send.slm (1|M0) null r127 r80:1 0x0 0x0200E504").size()==1,"a (W) store to local memory");
  test_require(scan("(W) cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud 4:uw\n(~f0.0) goto (8|M0) L1 L1\n"
      "(W) send.ugm (8|M0) r80 r127 null:0 0x0 0x02100500\nL1:\njoin (8|M0) L2\nL2:\n"+end).empty(),"a goto the pair takes together");
  one("(W) shl (1|M0) r6.0<1>:ud r0.2<0;1,0>:ud 7:uw\n(W) send.ugm (1|M0) r7 r6 null:0 0x0 0x02100500\n"
      "(W) cmp (1|M0) (eq)f0.1 null<1>:ud r7.0<0;1,0>:ud 0:uw\n(W&f0.1) jmpi LEnd\n"+dpasw+"LEnd:\n"+end,4,true,
      "a jump on a load from a thread address");
  // The group number is the same in a pair only when a group has an even number of threads.
  test_require(scan(on_group,group(16)).empty(),"two threads a group");
  test_require(scan(on_group,group(8)).size()==1,"one thread a group");
  AsmInfo host;
  test_require(scan(on_group,host).size()==1,"a group the host picks");
  AsmInfo apart=group(8);
  apart.eufusion_off=true;
  test_require(scan(on_group,apart).empty(),"without EU fusion every thread jumps on its own");
  // Local ids come from the payload, unless the kernel loads them itself from an address with the thread number.
  const std::string on_id="(W) cmp (1|M0) (lt)f0.0 null<1>:ud r1.0<0;1,0>:ud 4:uw\n(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end;
  AsmInfo ids=group(16);
  ids.local_ids=true;
  test_require(scan(on_id,ids).size()==1 && scan(on_id,group(16)).empty(),"local ids in r1");
  test_require(scan("(W) mov (1|M0) r9.0<1>:uw r127.0<0;0>:uw\n"+on_id,ids).empty(),"a kernel that loads its ids");
  // A read through a0 is the same in both threads when the address is and the registers it can reach are.
  const auto through=[](std::string_view setup, std::string_view read="r[a0.4,32]<0;1,0>:ud") {
    return std::string(setup)+"(W) mov (1|M0) r8.0<1>:ud "+std::string(read)+"\n"
        "(W) cmp (1|M0) (eq)f0.0 null<1>:ud r8.0<0;1,0>:ud 0:uw\n(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end;
  };
  const std::string fixed="(W) mov (1|M0) a0.4<1>:uw 672:uw\n";
  // The pair's bit is masked out of the address.
  const std::string paired_address="(W) and (1|M0) r9.0<1>:ud r0.2<0;1,0>:ud 0xE:ud\n(W) shl (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 1:w\n"
      "(W) add (1|M0) a0.4<1>:uw r9.0<0;1,0>:uw 672:uw\n";
  const std::string split_address="(W) and (1|M0) r9.0<1>:ud r0.2<0;1,0>:ud 0x1:ud\n(W) shl (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 5:w\n"
      "(W) add (1|M0) a0.4<1>:uw r9.0<0;1,0>:uw 672:uw\n";
  test_require(scan(through(fixed)).empty() && scan(through(paired_address)).empty(),"the same registers in both threads");
  test_require(scan(through(split_address)).size()==1,"an address that differs");
  test_require(scan(through("(W) mov (1|M0) r22.0<1>:ud r0.2<0;1,0>:ud\n"+fixed)).size()==1,"a register in reach that differs");
  test_require(scan(through("(W) mov (1|M0) r20.0<1>:ud r0.2<0;1,0>:ud\n"+fixed)).empty(),"a register below the address");
  test_require(scan(through(fixed+"(W) mov (1|M0) r[a0.4,32]<1>:ud r0.2<0;1,0>:ud\n")).size()==1,"after a differing write through a0");
  test_require(scan(through(fixed+"(W) mov (1|M0) r[a0.4,32]<1>:ud 0x0:ud\n")).empty(),"after an equal write through a0");
  test_require(scan(through(fixed+"(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 64:uw\n")).empty(),"an address advanced by a constant");
  test_require(scan(through("(W) mov (1|M0) r40.0<1>:ud r0.2<0;1,0>:ud\n(W) mov (1|M0) a0.4<1>:uw r10.0<0;1,0>:uw\n",
      "r[a0.4,0]<0;1,0>:ud")).size()==1,"an address of unknown value");
  // A predicated write of an even value stays thread-dependent; a full one clears it.
  test_require(scan(head+"(W) mov (1|M0) r5.0<1>:ud 0x0:ud\n(W) cmp (1|M0) (eq)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:uw\n"
      "(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end).empty(),"overwritten");
  test_require(scan(head+"(f0.0) mov (1|M0) r5.0<1>:ud 0x0:ud\n(W) cmp (1|M0) (eq)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:uw\n"
      "(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end).size()==1,"overwritten only in some lanes");
  // Lane i of a packed dword operation depends on lane i of its sources alone.
  test_require(scan("(W) mov (8|M0) r8.0<1>:ud r0.0<1;1,0>:ud\n(W) cmp (1|M0) (eq)f0.0 null<1>:ud r8.3<0;1,0>:ud 0:uw\n"
      "(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end).empty(),"r0.3 is the same in a pair");
  // Which bits differ. `t` is the thread number; a jump is silent only when both threads are proven to take it alike.
  const std::string number="(W) and (1|M0) r5.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud\n";
  const auto jump=[&](const std::string& value, std::string_view compare) {
    return number+value+"(W) cmp (1|M0) "+std::string(compare)+"\n(W&f0.0) jmpi LEnd\nnop\nLEnd:\n"+end;
  };
  const auto quiet=[&](const std::string& value, std::string_view compare, const AsmInfo& info, std::string_view what) {
    test_require(scan(jump(value,compare),info).empty(),what);
  };
  const auto loud=[&](const std::string& value, std::string_view compare, const AsmInfo& info, std::string_view what) {
    test_require(scan(jump(value,compare),info).size()==1,what);
  };
  const std::string six="(gt)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:w", low="(lt)f0.0 null<1>:ud r6.0<0;1,0>:ud ";
  quiet("(W) shr (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 1:w\n",six,group(128),"t >> 1");
  quiet("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0xFE:uw\n",six,group(128),"t & ~1");
  quiet("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0x3:ud\n",low+"2:ud",group(128),"t & 3 < 2");
  loud("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0x3:ud\n",low+"1:ud",group(128),"t & 3 < 1");
  // A bit that a constant sets is the same in both.
  quiet("(W) or (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 1:ud\n",low+"3:ud",group(128),"t | 1 < 3");
  loud("(W) xor (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 1:ud\n",low+"1:ud",group(128),"t ^ 1 < 1");
  loud("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0x3:ud\n",low+"r7.0<0;1,0>:ud",group(128),"a bound of unknown evenness");
  quiet("(W) and (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 0x1:ud\n(W) shl (1|M0) r7.0<1>:ud r2.0<0;1,0>:ud 3:w\n",
      "(ge)f0.0 null<1>:ud r6.0<0;1,0>:ud r7.0<0;1,0>:ud",group(128),"a bound shifted to be even");
  // A multiple of 8 that is the same in both adds nothing to what differs; any other number may carry it upwards.
  quiet("(W) shl (1|M0) r7.0<1>:ud r2.0<0;1,0>:ud 3:w\n(W) add (1|M0) r6.0<1>:ud r7.0<0;1,0>:ud r5.0<0;1,0>:ud\n"
      "(W) shr (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1:w\n",six,group(128),"t plus a multiple of 8");
  loud("(W) add (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud r2.0<0;1,0>:ud\n(W) shr (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 1:w\n",
      six,group(128),"t plus any number");
  // 16 threads a group: t << 3 stays below group << 7, so neither add carries into the other.
  const std::string grid="(W) shl (1|M0) r7.0<1>:d r0.1<0;1,0>:d 7:w\n(W) shl (1|M0) r7.1<1>:d r0.8<0;1,0>:ub 3:w\n"
      " mov (8|M0) r8.0<1>:d 0x76543210:v\n add3 (8|M0) r9.0<1>:d r7.0<0;0>:d r7.1<0;0>:d r8.0<1>:d\n";
  quiet(grid,"(lt)f0.0 null<1>:ud r9.0<1;1,0>:ud 0x480:uw",group(128),"nine groups of 128 rows");
  loud(grid,"(lt)f0.0 null<1>:ud r9.0<1;1,0>:ud 0x484:uw",group(128),"a bound inside a pair's block");
  auto tight=grid;
  tight.replace(tight.find("7:w"),3,"2:w");
  loud(tight,"(lt)f0.0 null<1>:ud r9.0<1;1,0>:ud 0x480:uw",group(128),"a row base that t << 3 runs into");
  // a0 is sixteen words: a thread's address in one leaves a counter in another alone.
  const std::string parts="(W) mov (1|M0) a0.4<1>:uw r5.0<0;1,0>:uw\n(W) mov (1|M0) a0.8<1>:uw 0:uw\n"
      "(W) add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 64:uw\n";
  quiet(parts,"(lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 1536:uw",group(128),"the counter");
  loud(parts,"(lt)f0.0 null<1>:uw a0.4<0;1,0>:uw 3:uw",group(128),"the thread number against an odd bound");
  // Local ids from the hardware: lanes of thread t are 8t + lane, so a pair differs in bit 3 of x.
  AsmInfo wide=group(256);
  wide.local_ids=true;
  const std::string x=" mov (8|M0) r8.0<1>:d r1.0<1;1,0>:uw\n";
  quiet(x+"(W) shr (1|M0) r6.0<1>:ud r8.0<0;1,0>:ud 4:w\n",six,wide,"x >> 4");
  loud(x+"(W) shr (1|M0) r6.0<1>:ud r8.0<0;1,0>:ud 3:w\n",six,wide,"x >> 3");
  // The same ids when the kernel loads them: three registers a thread, at thread * 0x60.
  const std::string load="(W) and (1|M0) r127.0<1>:uw r0.4<0;1,0>:uw 0xFF:uw\n"
      "(W) mad (1|M0) r127.2<1>:ud r0.0<0;0>:ud r127.0<0;0>:uw 0x60:uw\n"
      "(W) send.dc0 (8|M0) r1 r127 null:0 0x0 0x022843FD\n"+x;
  quiet(load+"(W) shr (1|M0) r6.0<1>:ud r8.0<0;1,0>:ud 4:w\n",six,wide,"loaded x >> 4");
  loud(load+"(W) shr (1|M0) r6.0<1>:ud r8.0<0;1,0>:ud 3:w\n",six,wide,"loaded x >> 3");
  // The explanation follows the compare that reaches the jump, not the first one.
  const auto why=scan(head+dpasw+"(W) cmp (1|M0) (ge)f0.0 null<1>:ud r0.2<0;1,0>:ud 2:uw\n(W&f0.0) jmpi LEnd\nLEnd:\n"+end);
  test_require(why.size()==1 && why[0].line==5 && why[0].other==4 && says(why[0],"r0.2") && says(why[0],"line 4") &&
      !says(why[0],"2,") && !says(why[0],"line 1"),"why");
  return 0;
}

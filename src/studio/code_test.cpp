#include "core/test_support.hpp"
#include "studio/code.hpp"

int main() {
  using namespace zero;
  const auto code=count_studio_code(R"(// a header comment with send.ugm in it
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0
(W)     send.ugm (1|M0)          r13      r12     null:0  a0.0        0x22100500           {$3} // load.ugm
        sync.nop                             null                             {Compacted,$3.dst}
(W&f0.0) sync.allwr                          null
        send.slm (8|M0)          null     r11     r16:1   0x0         0x22000504
        send.ugm (8|M0)          null     r11     r16:1   a0.0        0x22000504
        send.gtwy (1|M0)         null     r125    null:0  0x0         0x02000004           {$1}
(W)     sync.bar                             null
(f1.0)  add (8|M0)               r16.0<1>:f    r13.0<1;1,0>:f    r15.0<1;1,0>:f
        nop
        dpas.8x8 (8|M0)          r20      r21     r22     r23
        mov (8|M0)               r24.0<1>:f    r20.0<1;1,0>:f
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
L568:
(W)     mov (16|M0)              null<1>:ud    0x8A2043B5:ud
        illegal
)");
  test_require(code.instructions==13,"instructions: "+std::to_string(code.instructions));
  test_require(code.loads==1 && code.stores==2,"memory messages");
  test_require(code.other_sends==3,"payload, barrier signal and end of thread");
  test_require(code.syncs==2 && code.barriers==1,"waits");
  test_require(code.moves==2 && code.dpas==1,"moves and matrix instructions; the trailer's mov is not one");
  return 0;
}

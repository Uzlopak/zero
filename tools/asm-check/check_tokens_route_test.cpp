#include "core/test_support.hpp"
#include "check_tokens_route.hpp"
#include <string>
using namespace zero;

namespace {
// Lines by what they are: `send` is the message, `use` touches its registers, `sync.allrd` waits.
bool waited(const std::string& text) {
  const auto program=test_value(parse_asm(text));
  size_t send=0, use=0;
  for (size_t i=0; i<program.code.size(); ++i) {
    if (program.code[i].base=="send") send=i;
    if (program.code[i].base=="mov") use=i;
  }
  return AsmRoutes(program).waited(send,use,[&](size_t at) { return !program.code[at].source_waits.empty(); });
}
const std::string send="(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n";
const std::string guarded="(W&f1.0) send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n";
const std::string use="(W) mov (8|M0) r10.0<1>:ud 0x0:ud\n";
const std::string wait="sync.allrd\n";
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
}

int main() {
  test_require(!waited(send+use),"straight code");
  test_require(waited(send+wait+use),"a wait between");
  test_require(waited(send+"(W&f0.0) jmpi Lskip\n"+wait+"Lskip:\n"+use),"a wait on one of two routes");
  test_require(!waited(send+"(W&f0.0) jmpi Lskip\nLskip:\n"+use+wait),"a wait behind the use");
  // The loop's next round reaches the use before the wait does.
  test_require(!waited("Ltop:\n"+use+wait+send+"(W&f0.0) jmpi Ltop\n"),"a jump back");
  // A loop with two jumps back to its top: the route through the later one waits.
  test_require(waited("Ltop:\n"+use+send+"(W&f0.0) jmpi Ltop\n"+wait+"(W) jmpi Ltop\n"),"two jumps back");
  // Routes that leave the inner loop may wait, the inner loop's own round does not.
  test_require(!waited("Louter:\n"+wait+"Linner:\n"+use+send+"(W&f0.0) jmpi Linner\n(W&f0.1) jmpi Louter\n"),
      "a wait in the outer loop only");
  // A predicated message that does not run is passed: the wait of the round after is on a route to the use.
  const std::string rounds="(W&f0.0) jmpi Lsend\n"+wait+"Lsend:\n";
  test_require(waited("Ltop:\n"+rounds+guarded+"(W&f0.1) jmpi Ltop\n"+use),"a predicated message passed");
  test_require(!waited("Ltop:\n"+rounds+send+"(W&f0.1) jmpi Ltop\n"+use),"a message that always runs");
  test_require(!waited(send+"(W&f0.0) jmpi Luse\n"+wait+end+"Luse:\n"+use),"nothing runs past the end");
  return 0;
}

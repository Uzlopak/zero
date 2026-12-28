#include "core/test_support.hpp"
#include "asm_message.hpp"
#include <string>
using namespace zero;

namespace {
std::optional<AsmMessage> message(const std::string& line) {
  const auto program=test_value(parse_asm(line));
  return asm_message(program.code.front());
}
}

int main() {
  const auto gather=message("send.ugm (8|M0) r19 r20 null:0 0x0 0x04100580 {$5}");
  test_require(gather && gather->memory==AsmMemory::ugm && gather->load() && !gather->store() && !gather->atomic() &&
      !gather->transposed && gather->address_bytes==8 && gather->element_bytes==4 && gather->count==1 &&
      gather->payload==2 && gather->response==1 && gather->data==0,"a d32 gather");
  const auto block=message("send.ugm (1|M0) r20 r10 null:0 0x0 0x0220D580 {$1}");
  test_require(block && block->transposed && block->count==16 && block->response==2 && block->payload==1,"a d32x16t load");
  const auto store=message("send.slm (8|M0) null r30 r40:4 0x0 0x02001504");
  test_require(store && store->memory==AsmMemory::slm && store->store() && store->address_bytes==4 && store->count==2 &&
      store->data==4,"a d32x2 store to SLM");
  const auto quad=message("send.ugm (8|M0) r19 r20 null:0 0x0 0x04407582 {$2}");
  test_require(quad && quad->load() && quad->count==3,"a load_quad of three channels");
  const auto atomic=message("send.ugm (8|M0) null r20 r22:1 0x0 0x0400058C");
  test_require(atomic && atomic->atomic() && !atomic->load(),"an atomic add");
  test_require(!message("send.gtwy (1|M0) null r0 r1:1 0x0 0x02000000") && !message("add (8|M0) r1:f r2:f r3:f") &&
      !message("send.ugm (1|M0) r20 r10 null:0 0x0 a0.0 {$1}"),"no LSC descriptor to read");
  return 0;
}

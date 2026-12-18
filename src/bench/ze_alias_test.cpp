// Opt-in device probe. A successful map alone does not establish that the GPU sees the right storage.
#include "bench/ze_alias.hpp"
#include <iostream>

namespace zero::alias {
namespace {
Status check(const char* path,Mode mode) {
  ZERO_ASSIGN(ctx,ZeContext::create(false));
  ZERO_ASSIGN(module,ZeModule::load(*ctx,path));
  ZERO_ASSIGN(add,module.kernel("add"));
  ZERO_ASSIGN(parent,Range::create(*ctx,mode==Mode::contiguous?4:1,mode));
  ZERO_ASSIGN(child,Range::create(*ctx,mode==Mode::contiguous?4:1,mode));
  ZERO_ASSIGN(sibling,Range::create(*ctx,mode==Mode::contiguous?4:1,mode));
  ZERO_ASSIGN(other,Range::create(*ctx,mode==Mode::contiguous?4:1,mode));
  const bool dma=mode==Mode::dma;
  const size_t page=parent->chunk();
  std::cout<<ctx->name()<<" device "<<std::hex<<ctx->device_id()<<std::dec<<" mapping bytes "<<page<<std::endl;
  ZERO_CHECK(parent->allocate());
  ZERO_CHECK(other->allocate());
  ZERO_CHECK(write_pattern(*ctx,*parent,1));
  ZERO_CHECK(write_pattern(*ctx,*other,3));
  ZERO_CHECK(parent->protect());
  std::cout<<(dma?"DMA-BUF import":"same physical handle")<<std::endl;
  ZERO_CHECK(child->attach(*parent));
  ZERO_CHECK(sibling->attach(*parent));
  ZERO_CHECK(child->check_readonly());
  ZERO_CHECK(sibling->check_readonly());
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,page,ZeMemory::device));
  ZERO_ASSIGN(peer_out,ZeBuffer::create(*ctx,page,ZeMemory::device));
  {
    ZERO_ASSIGN(peer,record(*ctx,add,*sibling,peer_out));
    {
      ZERO_ASSIGN(reader,record(*ctx,add,*child,out));
      ZERO_CHECK(reader.run());
      ZERO_CHECK(validate(*ctx,out,1));
      ZERO_CHECK(peer.run());
      ZERO_CHECK(validate(*ctx,peer_out,1));
      ZERO_CHECK(parent->protect(false));
      ZERO_CHECK(write_pattern(*ctx,*parent,2));
      ZERO_CHECK(parent->protect());
      ZERO_CHECK(reader.run());
      ZERO_CHECK(validate(*ctx,out,2));
      ZERO_CHECK(parent->detach());
      ZERO_CHECK(reader.run());
      ZERO_CHECK(validate(*ctx,out,2));
    }
    ZERO_CHECK(child->detach());
    for (int i=0;i<8;++i) {
      if(i%2) { ZERO_CHECK(child->attach(*other)); }
      else {
        ZERO_CHECK(child->allocate());
        ZERO_CHECK(write_pattern(*ctx,*child,10+i));
      }
      {
        ZERO_ASSIGN(reader,record(*ctx,add,*child,out));
        ZERO_CHECK(reader.run());
        ZERO_CHECK(validate(*ctx,out,i%2?3:10+i));
        ZERO_CHECK(peer.run());
        ZERO_CHECK(validate(*ctx,peer_out,2));
      }
      ZERO_CHECK(child->detach());
    }
  }
  if(!dma) {
    // Reuse a list across different physical pages while both backing handles stay live.
    ZERO_CHECK(child->attach(*other));
    {
      ZERO_ASSIGN(replay,record(*ctx,add,*child,out));
      ZERO_CHECK(replay.run());
      ZERO_CHECK(validate(*ctx,out,3));
      ZERO_CHECK(child->detach());
      ZERO_CHECK(child->attach(*sibling));
      ZERO_CHECK(replay.run());
      ZERO_CHECK(validate(*ctx,out,2));
    }
    ZERO_CHECK(child->detach());
    std::cout<<"PASS command replay after direct remap with both backings retained\n";
  }
  ZERO_CHECK(sibling->detach());
  ZERO_CHECK(other->detach());
  std::cout<<"PASS two aliases, writer visibility, owner release, remap with fresh lists and stable GPU replay\n";
  return {};
}
}
}
int main(int argc,char** argv) {
  auto mode=zero::alias::parse_mode(argc,argv);
  if(!mode) {std::cerr<<mode.error().message<<'\n';return 2;}
  const auto status=zero::alias::check(argv[1],*mode);
  if(!status) {std::cerr<<status.error().message<<'\n';return 1;}
}

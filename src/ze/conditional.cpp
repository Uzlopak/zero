#include "ze/conditional.hpp"
#include <limits>
#include <type_traits>

namespace zero {
// Minimal ABI from Intel compute-runtime's zex_mutable_cmdlist_control_flow_ext.h
// and ze_stypes.h (Copyright 2025 Intel Corporation, MIT). Only streaming requires it.
struct ZeConditional::LabelDesc {
  uint32_t type=0x30002;
  const void* next{};
  const char* name{};
  uint32_t alignment{};
};
struct ZeConditional::Operand {
  uint32_t type=0x30003;
  const void* next{};
  void* memory{};
  size_t offset{};
  uint32_t size=4,flags=0;
};
namespace {
struct Control {
  uint32_t request;
  alignas(64) uint32_t abort;
};
[[nodiscard]] Status lookup(ZeContext& ctx,const char* name,auto& target) {
  void* function{};
  if (zeDriverGetExtensionFunctionAddress(ctx.driver(),name,&function)!=ZE_RESULT_SUCCESS || !function)
    return failure(std::string("conditional command lists require driver support for ")+name,ErrorCode::unsupported);
  target=reinterpret_cast<std::remove_reference_t<decltype(target)>>(function);
  return {};
}
}

Result<std::unique_ptr<ZeConditional>> ZeConditional::create(ZeContext& ctx) {
  std::unique_ptr<ZeConditional> service(new ZeConditional);
  ZERO_CHECK(lookup(ctx,"zexCommandListGetLabel",service->get_));
  ZERO_CHECK(lookup(ctx,"zexCommandListSetLabel",service->set_));
  ZERO_CHECK(lookup(ctx,"zexCommandListAppendJump",service->jump_));
  ZERO_ASSIGN(control,ZeBuffer::create(ctx,sizeof(Control)));
  service->control_=std::move(control);
  ze_device_handle_t device=ctx.device();
  ze_event_pool_desc_t pool{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
  pool.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE;
  pool.count=2;
  ZERO_CHECK(ze_check(zeEventPoolCreate(ctx.context(),&pool,1,&device,&service->pool_),"zeEventPoolCreate"));
  ze_event_desc_t desc{ZE_STRUCTURE_TYPE_EVENT_DESC};
  desc.signal=desc.wait=ZE_EVENT_SCOPE_FLAG_HOST;
  ZERO_CHECK(ze_check(zeEventCreate(service->pool_,&desc,&service->request_),"zeEventCreate"));
  desc.index=1;
  ZERO_CHECK(ze_check(zeEventCreate(service->pool_,&desc,&service->reply_),"zeEventCreate"));
  return service;
}

ZeConditional::~ZeConditional() {
  if (request_) ze_release(zeEventDestroy,request_);
  if (reply_) ze_release(zeEventDestroy,reply_);
  if (pool_) ze_release(zeEventPoolDestroy,pool_);
}

Result<ZeConditional::Label*> ZeConditional::label(ze_command_list_handle_t list,const std::string& name) {
  LabelDesc desc{.name=name.c_str()};
  Label* handle{};
  ZERO_CHECK(ze_check(get_(list,&desc,&handle),"zexCommandListGetLabel"));
  return handle;
}

Status ZeConditional::jump_if(ze_command_list_handle_t list,const std::string& name,const ZeBuffer& hit) {
  ZERO_ASSIGN(target,label(list,name));
  Operand predicate{.memory=hit.mapped()};
  return ze_check(jump_(list,target,&predicate),"zexCommandListAppendJump");
}

Status ZeConditional::request(ze_command_list_handle_t plain,ze_command_list_handle_t timed,
                              const ZeBuffer& hit,std::function<Status()> service,
                              std::function<bool()> needs_idle) {
  if (services_.size()>=UINT32_MAX) return failure("too many conditional branches");
  services_.push_back({std::move(service),std::move(needs_idle),0});
  const uint32_t id=uint32_t(services_.size());
  auto& control=*control_.data<Control>();
  const std::string name="hit"+std::to_string(id);
  for (auto list:{plain,timed}) {
    ZERO_CHECK(jump_if(list,name,hit));
    // Only misses publish their id and mailbox.
    ZERO_CHECK(ze_check(zeCommandListAppendMemoryFill(list,&control.request,&id,4,4,nullptr,0,nullptr),
                        "zeCommandListAppendMemoryFill"));
    ZERO_CHECK(ze_check(zeCommandListAppendBarrier(list,request_,0,nullptr),"zeCommandListAppendBarrier"));
    ZERO_ASSIGN(skip,label(list,name));
    ZERO_CHECK(ze_check(set_(list,skip),"zexCommandListSetLabel"));
  }
  return {};
}

Status ZeConditional::await(ze_command_list_handle_t plain,ze_command_list_handle_t timed,
                            const ZeBuffer& hit,size_t next_list) {
  if (services_.empty()) return failure("no conditional request to wait for");
  services_.back().next_list=next_list;
  const std::string name="warm"+std::to_string(services_.size());
  for (auto list:{plain,timed}) {
    ZERO_CHECK(jump_if(list,name,hit));
    // Block until the host has filled the missing data.
    ZERO_CHECK(ze_check(zeCommandListAppendWaitOnEvents(list,1,&reply_),"zeCommandListAppendWaitOnEvents"));
    ZERO_CHECK(ze_check(zeCommandListAppendEventReset(list,reply_),"zeCommandListAppendEventReset"));
    ZERO_CHECK(guard(list));
    ZERO_ASSIGN(warm,label(list,name));
    ZERO_CHECK(ze_check(set_(list,warm),"zexCommandListSetLabel"));
  }
  return {};
}

Status ZeConditional::skip(ze_command_list_handle_t plain,ze_command_list_handle_t timed,const ZeBuffer& hit) {
  const std::string name="miss"+std::to_string(++skips_);
  for (auto list:{plain,timed}) ZERO_CHECK(jump_if(list,name,hit));
  return {};
}

Status ZeConditional::land(ze_command_list_handle_t plain,ze_command_list_handle_t timed) {
  const std::string name="miss"+std::to_string(skips_);
  for (auto list:{plain,timed}) {
    ZERO_ASSIGN(target,label(list,name));
    ZERO_CHECK(ze_check(set_(list,target),"zexCommandListSetLabel"));
  }
  return {};
}

Status ZeConditional::guard(ze_command_list_handle_t list) {
  if (services_.empty()) return {};
  ZERO_ASSIGN(done,label(list,"done"));
  Operand abort{.memory=&control_.data<Control>()->abort};
  return ze_check(jump_(list,done,&abort),"zexCommandListAppendJump");
}

Status ZeConditional::close(ze_command_list_handle_t list,bool last) {
  ZERO_ASSIGN(done,label(list,"done"));
  // A signal without a request ends the host loop even when every lookup hit.
  // On abort the host has left that loop and the request may still be signalled.
  ZERO_CHECK(ze_check(zeCommandListAppendBarrier(list,last?request_:nullptr,0,nullptr),"zeCommandListAppendBarrier"));
  return ze_check(set_(list,done),"zexCommandListSetLabel");
}

Status ZeConditional::reset() {
  ZERO_CHECK(ze_check(zeEventHostReset(request_),"zeEventHostReset"));
  ZERO_CHECK(ze_check(zeEventHostReset(reply_),"zeEventHostReset"));
  *control_.data<Control>()={};
  result_={};
  deferred_=nullptr;
  active_=true;
  return {};
}

Status ZeConditional::process() {
  for (;;) {
    ZERO_CHECK(ze_check(zeEventHostSynchronize(request_,std::numeric_limits<uint64_t>::max()),
                        "zeEventHostSynchronize"));
    const auto id=std::exchange(control_.data<Control>()->request,0u);
    if (!id) return {};
    if (id>services_.size()) return failure("invalid GPU service request",ErrorCode::validation);
    const auto& service=services_[id-1];
    if (service.needs_idle && service.needs_idle()) {
      deferred_=&service;
      return {};
    }
    ZERO_CHECK(service.run());
    ZERO_CHECK(ze_check(zeEventHostReset(request_),"zeEventHostReset"));
    ZERO_CHECK(ze_check(zeEventHostSignal(reply_),"zeEventHostSignal"));
  }
}

Status ZeConditional::cancel() {
  if (!active_) return {};
  control_.data<Control>()->abort=1;
  ZERO_CHECK(ze_check(zeEventHostSignal(reply_),"zeEventHostSignal"));
  active_=false;
  return {};
}

Status ZeConditional::serve() {
  if (!active_) return {};
  if (result_ && !deferred_) result_=process();
  if (!result_ || deferred_) return cancel();
  active_=false;
  return {};
}

Result<size_t> ZeConditional::resume() {
  ZERO_CHECK(result_);
  if (!deferred_) return 0;
  ZERO_CHECK(deferred_->run());
  return deferred_->next_list;
}
}

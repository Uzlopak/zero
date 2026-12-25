#pragma once
#include "ze/buffer.hpp"
#include <functional>
#include <memory>
#include <vector>

namespace zero {
// One pair of host-visible events for the whole list. At most one request can be outstanding.
class ZeConditional {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ZeConditional>> create(ZeContext&);
  ~ZeConditional();
  // Jumps over the request when `hit` is 1. What follows runs while the host serves, until await() waits for
  // the reply, jumping the same way. A service that needs a drained queue continues at next_list.
  [[nodiscard]] Status request(ze_command_list_handle_t plain, ze_command_list_handle_t timed,
                               const ZeBuffer& hit, std::function<Status()> service,
                               std::function<bool()> needs_idle);
  [[nodiscard]] Status await(ze_command_list_handle_t plain, ze_command_list_handle_t timed,
                             const ZeBuffer& hit, size_t next_list);
  // Jumps over what follows, until land(), when `hit` is 1.
  [[nodiscard]] Status skip(ze_command_list_handle_t plain, ze_command_list_handle_t timed, const ZeBuffer& hit);
  [[nodiscard]] Status land(ze_command_list_handle_t plain, ze_command_list_handle_t timed);
  [[nodiscard]] Status guard(ze_command_list_handle_t list);
  [[nodiscard]] Status close(ze_command_list_handle_t list,bool last);
  [[nodiscard]] Status reset();
  // GPU waits must be released before synchronizing the queue. Report a callback
  // failure only after synchronization, preserving it if the queue wait is retried.
  [[nodiscard]] Status serve();
  [[nodiscard]] Status cancel();
  // After queue completion, perform deferred work. Zero means no continuation.
  [[nodiscard]] Result<size_t> resume();

 private:
  ZeConditional() = default;
  struct Label;
  struct LabelDesc;
  struct Operand;
  ze_result_t (ZE_APICALL *get_)(ze_command_list_handle_t,const LabelDesc*,Label**){};
  ze_result_t (ZE_APICALL *set_)(ze_command_list_handle_t,Label*){};
  ze_result_t (ZE_APICALL *jump_)(ze_command_list_handle_t,Label*,Operand*){};
  [[nodiscard]] Result<Label*> label(ze_command_list_handle_t, const std::string& name);
  [[nodiscard]] Status process();
  [[nodiscard]] Status jump_if(ze_command_list_handle_t, const std::string& name, const ZeBuffer& hit);
  uint32_t skips_=0;
  struct Service {
    std::function<Status()> run;
    std::function<bool()> needs_idle;
    size_t next_list;
  };
  std::vector<Service> services_;
  const Service* deferred_=nullptr;
  ze_event_pool_handle_t pool_{};
  ze_event_handle_t request_{},reply_{};
  ZeBuffer control_;
  bool active_=false;
  Status result_;
};
}

#include "gpu_submission_diagnostics.hpp"
#include "test_support.hpp"

int main() {
  using namespace zero;
  test_ok(submission_status("vkWaitForFences",VK_SUCCESS,12));
  auto timeout=submission_status("vkWaitForFences",VK_TIMEOUT,5032);
  test_require(!timeout && timeout.error().code==ErrorCode::vulkan &&
      timeout.error().message.contains("VK_TIMEOUT") && timeout.error().message.contains("5032 ms") &&
      timeout.error().message.contains("not cancelled") && !timeout.error().message.contains("device lost"),
      "wait expiration was confused with device loss or cancellation");
  auto lost=submission_status("vkWaitForFences",VK_ERROR_DEVICE_LOST,5047);
  test_require(!lost && lost.error().message.contains("VK_ERROR_DEVICE_LOST") &&
      lost.error().message.contains("possible") && lost.error().message.contains("kernel journal") &&
      lost.error().message.contains("recreate"),"device loss omitted recovery or claimed a confirmed watchdog");
  auto labeled=submission_context(std::move(lost),768,570,12);
  test_require(!labeled && labeled.error().message.contains("M=768 active_tokens=570 context=12..582") &&
      labeled.error().message.contains("5047 ms"),"model context obscured the original Vulkan failure");
  auto other=submission_context(failure("submission failed",ErrorCode::vulkan),8,1,UINT32_MAX);
  test_require(!other && other.error().code==ErrorCode::vulkan &&
      other.error().message.contains("4294967295..4294967296") && other.error().message.contains("submission failed"),
      "submission context overflowed or replaced the original error");
  auto callback=submission_context(failure("callback failed",ErrorCode::io),8,1,0);
  test_require(!callback && callback.error().code==ErrorCode::io && callback.error().message=="callback failed",
      "non-Vulkan callback failure changed its message or code");
  test_ok(submission_context({},256,200,0));
  test_require(labeled.error().native_code==VK_ERROR_DEVICE_LOST,
      "submission context lost the typed Vulkan result");
  test_require(prefill_retry_batch(labeled.error(),256)==128u &&
      prefill_retry_batch(labeled.error(),128)==64u &&
      prefill_retry_batch(labeled.error(),768)==384u &&
      !prefill_retry_batch(labeled.error(),64),"prefill retry is not bounded by the minimum batch");
  test_require(!prefill_retry_batch(timeout.error(),256) &&
      !prefill_retry_batch(callback.error(),256),"host wait or callback failure retried live GPU work");
  auto allocation=submission_status("vkQueueSubmit",VK_ERROR_OUT_OF_DEVICE_MEMORY,3);
  test_require(!allocation && allocation.error().message.contains("vkQueueSubmit") &&
      allocation.error().message.contains("VK_ERROR_OUT_OF_DEVICE_MEMORY"),"submission lost its original result");
}

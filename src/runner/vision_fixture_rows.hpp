#pragma once
#include "core/test_support.hpp"
#include "model/vision.hpp"
#include "ze/buffer.hpp"

namespace zero {
// Only the independent row comparisons and cross-context decoder tests need host rows.
inline VisionPrompt readback_vision(VisionPrompt plan) {
  if (!plan.device) return plan;
  for (const auto& buffer:plan.device->buffers) {
    const size_t offset=plan.embeddings.size();
    plan.embeddings.resize(offset+buffer->size()/sizeof(float));
    test_ok(plan.device->context->copy(plan.embeddings.data()+offset,buffer->mapped(),buffer->size()));
  }
  plan.device.reset();
  return plan;
}
}

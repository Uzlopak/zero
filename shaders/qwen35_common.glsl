// Shared by the Qwen3.5 kernels. Specialization IDs come from the host header.
#extension GL_GOOGLE_include_directive : require
#extension GL_KHR_shader_subgroup_basic : require
#extension GL_KHR_shader_subgroup_arithmetic : require
#include "specialization_ids.hpp"
#ifndef QWEN35_WORKGROUP_SPEC
layout(local_size_x = 128) in;
#endif
layout(constant_id = SPEC_ID_BATCH_M) const uint M = 1u;
layout(constant_id = SPEC_ID_HIDDEN_DIM) const uint WIDTH = 128u;
layout(constant_id = SPEC_ID_MOE_INTERMEDIATE_DIM) const uint N = 1u;
layout(constant_id = SPEC_ID_NUM_EXPERTS) const uint EXTRA = 1u;
layout(constant_id = SPEC_ID_WEIGHT_FORMAT) const uint FLAGS = 0u;
layout(std430, binding = 10) readonly buffer Step { uint position; uint tokens; float epsilon; float rope_base; };
float silu(float x) { return x / (1.0 + exp(-x)); }
float sigmoid(float x) { return 1.0 / (1.0 + exp(-x)); }

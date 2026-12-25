// ze-options:
// The tokens' rows of the Q8_0 embedding as FP32 [tokens][width]: a block of 32 values is an FP16 scale and 32
// bytes, 34 bytes in all. Grid (tokens, width / 32), lane l values 4l..4l+3. Stateful addressing.
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void text_embed(global const uint* restrict tokens, global const uchar* restrict table, global float* restrict y,
                       uint width) {
  const uint t = get_group_id(0), block = get_group_id(1), lane = get_sub_group_local_id();
  global const uchar* from = table + ((size_t)tokens[t] * (width / 32) + block) * 34;
  const float scale = vload_half(0, (global const half*)from);
  const float4 values = convert_float4(vload4(0, (global const char*)from + 2 + lane * 4));
  vstore4(values * scale, 0, y + (size_t)t * width + block * 32 + lane * 4);
}

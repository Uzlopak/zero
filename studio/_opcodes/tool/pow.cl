// pow() as the compiler builds it, its fast form and the bare math instructions: 4 floats a pair. ../tool/pow.hpp.
__attribute__((reqd_work_group_size(8, 1, 1))) __attribute__((intel_reqd_sub_group_size(8)))
kernel void opcodes_pow(global const float* a, global const float* b, global float* c) {
  size_t i = get_global_id(0);
  float x = a[i], y = b[i];
  c[4 * i + 0] = pow(x, y);
  c[4 * i + 1] = powr(x, y);
  c[4 * i + 2] = native_powr(x, y);
  c[4 * i + 3] = native_exp2(y * native_log2(x));
}

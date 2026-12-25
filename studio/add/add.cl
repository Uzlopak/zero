// Bootstrap source for shaders/common/add: the Level Zero test kernel c[i] = a[i] + b[i].
// It was compiled once with `ocloc compile -device arl-h` and disassembled with
// `ocloc disasm`; the commented assembly in shaders/common/add/ is now the source of truth
// and is never regenerated from a binary. Kept only to show where the baseline came from.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void add(global const float* a, global const float* b, global float* c) {
  size_t i = get_global_id(0);
  c[i] = a[i] + b[i];
}

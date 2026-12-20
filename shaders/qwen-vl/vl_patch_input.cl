#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL FP_CONTRACT OFF

// Two workgroups cover a 16x16 patch. Consecutive lanes read adjacent
// RGB triples and write contiguous values within each channel plane.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void vl_patch_input(global const uchar* restrict rgb, global half* restrict packed,
                           uint grid_width) {
    const uint pixel = (uint)get_global_id(0);
    const uint column = (uint)get_group_id(1);
    const uint tile_y = (uint)get_group_id(2);
    const uint x = (column >> 2)*32 + (column & 1)*16 + (pixel & 15);
    const uint y = tile_y*32 + (column & 2)*8 + (pixel >> 4);
    const uint row = tile_y*grid_width*4 + column;
    const float3 value = convert_float3(vload3(y*grid_width*32+x, rgb));
    const half3 normalized = convert_half3_rte((value/255.0f - 0.5f)/0.5f);
    const uint offset = row*768 + pixel;
    packed[offset] = normalized.s0;
    packed[offset+256] = normalized.s1;
    packed[offset+512] = normalized.s2;
}

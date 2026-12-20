// ze-options:
#pragma OPENCL FP_CONTRACT OFF
// Preserve the fused evaluation order in the pinned mtmd SYCL SPIR-V; changing
// the algebraic association changes FP32 results even for the same positions.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128,1,1)))
kernel void vl_patch_position_ir(global const float* weight, global float* output,
                              uint grid_w, uint grid_h, float sx, float sy) {
  const uint i=get_global_id(0), rows=grid_w*grid_h*4;
  if (i>=rows*1152) return;
  const uint c=i%1152, row=i/1152, tile=row/4, dy=(row%4)/2, dx=row%2;
  const uint x=(tile%grid_w)*2+dx, y=(tile/grid_w)*2+dy;
  const float xf=(float)x/sx, yf=(float)y/sy;
  const uint x0=min((uint)floor(xf),47u), x1=min(x0+1,47u);
  const uint y0=min((uint)floor(yf),47u), y1=min(y0+1,47u);
  const float fx=clamp(xf-(float)x0,0.0f,1.0f), fy=clamp(yf-(float)y0,0.0f,1.0f);
  const float a=weight[(y0*48+x0)*1152+c], b=weight[(y0*48+x1)*1152+c];
  const float d=weight[(y1*48+x1)*1152+c], cc=weight[(y1*48+x0)*1152+c];
  float top=fma(a,1.0f-fx,b*fx); float t=fma(cc,1.0f-fx,-top); output[i]=fma(d*fx,fy,fma(fy,t,top));
}

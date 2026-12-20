// ze-options: -cl-mad-enable
// Q and K share the same position and frequency. Compute each angle once.
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void vl_vision_rope_joint(global float* qkv,uint grid_w,uint rows,float theta_scale) {
  const uint id=get_global_id(0), pair=id%36, head=(id/36)%16, row=id/(36*16);
  if(row>=rows) return;
  const uint tile=row/4, dy=(row%4)/2, dx=row%2;
  const uint y=(tile/grid_w)*2+dy, x=(tile%grid_w)*2+dx;
  const uint coord=pair<18?y:x, freq=pair%18;
  const float theta=(float)coord*pow(theta_scale,(float)freq), c=cos(theta),s=sin(theta);
  const uint i=row*3456+head*72+pair;
  const float a=qkv[i],b=qkv[i+36],ka=qkv[i+1152],kb=qkv[i+1188];
  qkv[i]=a*c-b*s; qkv[i+36]=a*s+b*c;
  qkv[i+1152]=ka*c-kb*s; qkv[i+1188]=ka*s+kb*c;
}

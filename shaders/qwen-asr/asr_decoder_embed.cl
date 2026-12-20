// ze-options:
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(128,1,1)))
kernel void asr_decoder_embed(global const uint* ids,global const uint* embedding,global const uint* audio,
                              global uint* hidden,uint offset,uint count,uint mode,uint token) {
  uint r=get_group_id(0),i=get_local_id(0);
  // Direct placement skips all pad rows, leaving the projected device data intact.
  if(mode==0 && r>=offset) r+=count;
  if(mode==2) r=offset;
  global const uint* src;
  if(mode==1 && r>=offset && r-offset<count) src=audio+(r-offset)*512;
  else src=embedding+(mode==2?token:ids[r])*512;
  vstore4(vload4(i,src),i,hidden+r*512);
}

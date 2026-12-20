// ze-options:
__attribute__((intel_reqd_sub_group_size(8),reqd_work_group_size(256,1,1)))
kernel void asr_decoder_argmax(global const ushort* output,global uint* selected,uint tiled,uint index) {
  uint i=get_local_id(0),id=0xffffffffu;
  float best=-INFINITY;
  for(uint j=i;j<(tiled?151936/16:151936);j+=256) {
    uint2 pair=tiled?((global const uint2*)output)[j]:(uint2)(output[j],j);
    float v=as_float(pair.x<<16);
    if(v>best || (v==best && pair.y<id)) { best=v; id=pair.y; }
  }
  local float scores[256]; local uint ids[256];
  scores[i]=best; ids[i]=id;
  for(uint stride=128;stride;stride>>=1) {
    barrier(CLK_LOCAL_MEM_FENCE);
    if(i<stride && (scores[i+stride]>scores[i] ||
       (scores[i+stride]==scores[i] && ids[i+stride]<ids[i]))) {
      scores[i]=scores[i+stride]; ids[i]=ids[i+stride];
    }
  }
  if(!i) selected[index]=ids[0];
}

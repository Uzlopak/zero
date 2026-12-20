#include "qwen-vl/projection_batch_overlay.hpp"
#include "qwen-vl/merger_fused.hpp"
#include "core/status.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <optional>
#include <vector>
namespace {
using namespace zero;
using namespace zero::vl;
using Clock=std::chrono::steady_clock;
ProjectionKey key(uint8_t id) { return std::make_shared<const ImageBytes>(ImageBytes{id}); }
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture "+path);
  std::vector<T> values(count); if(!in.seekg(0).read(reinterpret_cast<char*>(values.data()),std::streamsize(values.size()*sizeof(T)))) return failure("capture read failed"); return values;
}
[[nodiscard]] Result<ZeBuffer> weight(ZeContext& ctx,const GgufFile& file,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
  if(it==file.tensors().end() || it->type!=type || it->shape!=shape) return failure("invalid projector weight");
  std::vector<uint8_t> data(it->byte_size); ZERO_CHECK(file.read_into(it->byte_offset,data));
  ZERO_ASSIGN(buffer,ZeBuffer::create(ctx,data.size(),ZeMemory::device_unfilled)); ZERO_CHECK(ctx.copy(buffer.mapped(),data.data(),data.size())); return buffer;
}
struct Counts { size_t readback=0,upload=0,position_upload=0,output_fill=0,producer_recordings=0,cache_allocations=0,staging_allocations=0,overlay_allocations=0,peak_working=0; };
struct Producer {
  ZeContext& ctx; VisionGrid grid; MergerFusedKernels kernels; MergerWeights weights;
  const ZeBuffer &input,&scratch0,&scratch1,&host_output,&flag;
  ZeBatch& host_batch;
  [[nodiscard]] Result<ProjectionLease> project(ProjectionCache& cache,ProjectionKey image,bool device,Counts& counts) {
    if(device) {
      ZERO_ASSIGN(write,cache.make_device(std::move(image),grid)); ++counts.cache_allocations; ZERO_ASSIGN(batch,ZeBatch::create(ctx,6));
      ZERO_CHECK(write.retain(ctx,batch)); ZERO_CHECK(record_merger_fused(ctx,batch,grid,kernels,weights,input,scratch0,scratch1,*write.buffer(),flag));
      ZERO_CHECK(batch.prepare()); ++counts.producer_recordings; ZERO_CHECK(batch.run()); return std::move(write).seal(*flag.data<uint32_t>());
    }
    ZERO_ASSIGN(write,cache.make_host_write(std::move(image),grid)); ++counts.cache_allocations; ZERO_CHECK(host_batch.run());
    if(*flag.data<uint32_t>()!=1) return failure("producer returned nonfinite rows");
    ZERO_CHECK(ctx.copy(write.rows().data(),host_output.mapped(),host_output.size())); counts.readback+=host_output.size();
    return std::move(write).seal_after_gpu(*flag.data<uint32_t>());
  }
};
[[nodiscard]] Result<ProjectionBatch> prepare(ProjectionCache& cache,Producer& producer,std::span<const ProjectionKey> images,
                                               bool device,bool encode,Counts& counts) {
  std::vector<int32_t> input; for(size_t i=0;i<images.size();++i) input.insert(input.end(),{90,91,92});
  auto decode=[&](size_t)->Result<VisionGrid>{return producer.grid;};
  auto project=[&](size_t i,VisionGrid)->Result<ProjectionLease>{return producer.project(cache,images[i],device,counts);};
  const uint32_t context=uint32_t(images.size()*(uint64_t(producer.grid.width)*producer.grid.height+3)+8);
  return project_image_ranges(cache,input,{90,91,92},images,context,encode,decode,project);
}
[[nodiscard]] Result<ZeBuffer> overlay(ZeContext& ctx,ProjectionCache& cache,ProjectionBatch& plan,const ZeKernel& embed,
                                       const ZeBuffer& step,Counts& counts) {
  std::vector<ProjectionLease> staging;
  for(size_t i=0;i<plan.ranges.size();++i) {
    auto& lease=plan.ranges[i].lease; if(lease.device_rows()) continue;
    bool found=false;
    for(size_t j=0;j<i;++j) if(*plan.ranges[j].lease.key()==*lease.key()) { lease=plan.ranges[j].lease; found=true; break; }
    if(found) continue;
    ZERO_ASSIGN(write,cache.make_device(lease.key(),lease.grid()));
    ZERO_CHECK(ctx.copy(write.buffer()->mapped(),lease.host_rows().data(),lease.host_rows().size_bytes()));
    counts.upload+=lease.host_rows().size_bytes(); ++counts.staging_allocations;
    ZERO_ASSIGN(device,std::move(write).seal(1)); lease=device; staging.push_back(std::move(device));
  }
  ZERO_ASSIGN(positions,ZeBuffer::create(ctx,plan.overlay_positions.size()*sizeof(VisionPosition),ZeMemory::device_unfilled));
  ++counts.overlay_allocations;
  ZERO_CHECK(ctx.copy(positions.mapped(),plan.overlay_positions.data(),positions.size())); counts.position_upload+=positions.size();
  ZERO_ASSIGN(residual,ZeBuffer::create(ctx,plan.prompt.tokens.size()*2048*4,ZeMemory::device_unfilled));
  ++counts.overlay_allocations; counts.output_fill+=residual.size();
  counts.peak_working=std::max(counts.peak_working,cache.memory()->live_bytes()+positions.size()+residual.size());
  ZERO_CHECK(ctx.fill_zero(residual.mapped(),residual.size())); ZERO_ASSIGN(batch,ZeBatch::create(ctx,uint32_t(plan.ranges.size())));
  ZERO_CHECK(record_projection_overlay(ctx,batch,embed,plan,positions,step,residual,1)); ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  return residual;
}
[[nodiscard]] Status verify(const ProjectionBatch& plan,std::span<const float> expected,std::span<const float> actual) {
  if(actual.size()!=plan.prompt.tokens.size()*2048) return failure("overlay size mismatch");
  for(size_t token=0;token<plan.prompt.tokens.size();++token) {
    const uint32_t row=plan.prompt.positions[token].row;
    for(size_t col=0;col<2048;++col) {
      float want=row?expected[((row-1)%(expected.size()/2048))*2048+col]:0.0f;
      if(std::bit_cast<uint32_t>(actual[token*2048+col])!=std::bit_cast<uint32_t>(want)) return failure("overlay mismatch");
    }
  }
  return {};
}
struct Sample {
  double us=0,setup_us=0; Counts counts,setup; size_t resident=0,live_after=0,after_reset=0,live_peak=0;
};
[[nodiscard]] Result<Sample> sample(Producer& producer,const ZeKernel& embed,const ZeBuffer& step,
                                     std::span<const float> expected,std::string_view scenario,bool device) {
  const bool eviction=scenario=="queued" || scenario=="evicted";
  ZERO_ASSIGN(cache,ProjectionCache::create(&producer.ctx));
  auto k1=key(1),k2=key(2); Counts setup,counts;
  const auto setup_begin=Clock::now();
  if(scenario=="repeated" || scenario=="mixed" || eviction) {
    const std::array<ProjectionKey,1> one{k1}; ZERO_ASSIGN(prepared,prepare(cache,producer,one,device,true,setup));
  }
  std::optional<ProjectionBatch> queued;
  if(scenario=="queued") {
    const std::array<ProjectionKey,1> one{k1}; ZERO_ASSIGN(prepared,prepare(cache,producer,one,device,true,setup)); queued.emplace(std::move(prepared));
  }
  if(eviction) {
    for(uint8_t id=2;id<=17 && cache.lookup(*k1);++id) {
      const std::array<ProjectionKey,1> other{key(id)}; ZERO_ASSIGN(prepared,prepare(cache,producer,other,device,true,setup));
    }
    if(cache.lookup(*k1)) return failure("expected cache eviction");
  }
  const double setup_us=std::chrono::duration<double,std::micro>(Clock::now()-setup_begin).count();
  std::vector<ProjectionKey> images;
  if(scenario=="repeated") images={k1,k1,k1};
  else if(scenario=="mixed") images={k1,k2,k1};
  else if(scenario=="count") images={k1,k1,k2};
  else images={k1};
  const auto begin=Clock::now();
  ProjectionBatch plan;
  if(queued) plan=std::move(*queued);
  else { ZERO_ASSIGN(prepared,prepare(cache,producer,images,device,scenario!="count",counts)); plan=std::move(prepared); }
  if(scenario=="count") {
    const auto end=Clock::now();
    if(cache.stats().resident_entries || counts.readback || counts.upload) return failure("count-only request touched cache rows");
    return Sample{std::chrono::duration<double,std::micro>(end-begin).count(),setup_us,counts,setup,0,0,0,cache.memory()->peak_bytes()};
  }
  ZERO_ASSIGN(result,overlay(producer.ctx,cache,plan,embed,step,counts));
  const auto end=Clock::now();
  std::vector<float> actual(result.size()/4); ZERO_CHECK(producer.ctx.copy(actual.data(),result.mapped(),result.size()));
  ZERO_CHECK(verify(plan,expected,actual));
  const size_t resident=cache.stats().resident_bytes,peak=cache.memory()->peak_bytes();
  plan={}; queued.reset(); const size_t live_after=cache.memory()->live_bytes();
  cache.clear(); const size_t after_reset=cache.memory()->live_bytes();
  return Sample{std::chrono::duration<double,std::micro>(end-begin).count(),setup_us,counts,setup,resident,live_after,after_reset,peak};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=6) return failure("usage: vision_projection_cache KERNELS MMPROJ PREFIX GRID_W GRID_H");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  if(!w || !h || uint64_t(w)*h>1024) return failure("invalid grid");
  const size_t rows=size_t(w)*h;
  ZERO_ASSIGN(input,read<float>(std::string(argv[3])+".residual.f32",rows*4608));
  ZERO_ASSIGN(expected,read<float>(std::string(argv[3])+".output.f32",rows*2048));
  ZERO_ASSIGN(file,GgufFile::open(argv[2])); ZERO_ASSIGN(ctx,ZeContext::create());
  ZERO_ASSIGN(nw,weight(*ctx,file,"v.post_ln.weight",GgufType::F32,{1152})); ZERO_ASSIGN(nb,weight(*ctx,file,"v.post_ln.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(uw,weight(*ctx,file,"mm.0.weight",GgufType::F16,{4608,4608})); ZERO_ASSIGN(ub,weight(*ctx,file,"mm.0.bias",GgufType::F32,{4608}));
  ZERO_ASSIGN(dw,weight(*ctx,file,"mm.2.weight",GgufType::F16,{4608,2048})); ZERO_ASSIGN(db,weight(*ctx,file,"mm.2.bias",GgufType::F32,{2048}));
  ZERO_ASSIGN(norm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8")); ZERO_ASSIGN(pack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_pack"));
  ZERO_ASSIGN(mm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul_slm")); ZERO_ASSIGN(init,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_input_pack_init"));
  ZERO_ASSIGN(final,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_bias_finite")); ZERO_ASSIGN(embed,Qwen4ZeKernel::load(*ctx,argv[1],"vision_embed"));
  for(const ZeKernel* k:{&norm.kernel,&pack.kernel,&mm.kernel,&init.kernel,&final.kernel,&embed.kernel}) if(k->info().spill_bytes) return failure("benchmark kernel spills");
  ZERO_ASSIGN(x,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled)); ZERO_CHECK(ctx->copy(x.mapped(),input.data(),x.size()));
  ZERO_ASSIGN(a,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled)); ZERO_ASSIGN(b,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled)); ZERO_ASSIGN(flag,ZeBuffer::create(*ctx,4,ZeMemory::shared));
  ZERO_ASSIGN(step,ZeBuffer::create(*ctx,4,ZeMemory::shared)); *step.data<uint32_t>()=0;
  MergerFusedKernels kernels{norm.kernel,pack.kernel,mm.kernel,init.kernel,final.kernel}; MergerWeights weights{nw,nb,uw,ub,dw,db};
  ZERO_ASSIGN(host_batch,ZeBatch::create(*ctx,6)); ZERO_CHECK(record_merger_fused(*ctx,host_batch,{w,h},kernels,weights,x,a,b,out,flag)); ZERO_CHECK(host_batch.prepare());
  Producer producer{*ctx,{w,h},kernels,weights,x,a,b,out,flag,host_batch};
  const size_t fixed=nw.size()+nb.size()+uw.size()+ub.size()+dw.size()+db.size()+x.size()+a.size()+b.size()+out.size()+flag.size()+step.size();
  const std::array<std::string_view,6> cases{"fresh","repeated","mixed","queued","evicted","count"};
  const bool reverse=std::getenv("ZERO_PROJECTION_REVERSE")!=nullptr;
  std::cout << "scenario,sample,mode,microseconds,setup_us,row_readback,row_upload,position_upload,output_fill,producer_recordings,cache_allocations,staging_allocations,overlay_allocations,setup_readback,setup_recordings,setup_allocations,resident_bytes,live_after,after_reset,cache_live_peak,working_peak,fixed_bytes\n";
  for(auto scenario:cases) for(int round=0;round<6;++round) for(int turn=0;turn<2;++turn) {
    const bool device=(round+turn+(reverse?1:0))%2; ZERO_ASSIGN(result,sample(producer,embed.kernel,step,expected,scenario,device));
    const auto& c=result.counts;
    std::cout << scenario << ',' << round << ',' << (device?"device":"host") << ',' << result.us << ',' << result.setup_us << ',' << c.readback << ',' << c.upload << ','
              << c.position_upload << ',' << c.output_fill << ',' << c.producer_recordings << ',' << c.cache_allocations << ',' << c.staging_allocations << ',' << c.overlay_allocations << ','
              << result.setup.readback << ',' << result.setup.producer_recordings << ',' << result.setup.cache_allocations << ','
              << result.resident << ',' << result.live_after << ',' << result.after_reset << ','
              << result.live_peak << ',' << std::max(c.peak_working,result.live_peak)+fixed << ',' << fixed << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }

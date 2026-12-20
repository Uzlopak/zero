#include "model/projector.hpp"
#include "model/config.hpp"
#include "qwen-vl/count.hpp"
#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/projection_batch.hpp"
#include "qwen-vl/weights.hpp"
#include "ze/kernels.hpp"
#include <array>
#include <format>
#include <mutex>
#include <optional>

namespace zero {
namespace {
class NativeProjector final : public Projector {
 public:
  NativeProjector(std::shared_ptr<ZeContext> gpu, vl::ProjectorWeights weights,
                  vl::ProjectionCache cache, uint32_t context)
      : Projector(weights.config().tokens, uint32_t(weights.config().tokens.pad),
                  vl::ProjectorConfig::output_width, context),
        gpu_(std::move(gpu)), weights_(std::move(weights)), cache_(std::move(cache)) {}

  [[nodiscard]] Status initialize(const std::string& directory) {
    ZERO_ASSIGN(pipeline,vl::Pipeline::create(*gpu_,weights_,directory));
    pipeline_.emplace(std::move(pipeline));
    return {};
  }

  Counters counters() const override {
    const std::lock_guard lock(mutex_);
    return counts_;
  }

  Result<VisionPrompt> prepare(std::span<const int32_t> tokens,std::span<const ImageBytes> images,
                               bool encode) override {
    if (images.empty() || images.size()>max_images) return failure("expected one to eight images");
    VisionKeys keys;
    // Borrow through lookup. Only a miss that will be published needs ownership.
    for (const auto& image:images) keys.emplace_back(std::shared_ptr<const ImageBytes>{},&image);
    return prepare_keys(tokens,keys,encode,true);
  }

  Result<VisionCacheLease> prepare_lease(std::span<const int32_t> tokens,std::vector<ImageBytes>&& images) override {
    if (images.empty() || images.size()>max_images) return failure("expected one to eight images");
    auto keys=vision_keys(std::move(images));
    ZERO_ASSIGN(plan,prepare_keys(tokens,keys,true));
    ZERO_ASSIGN(entry,VisionCacheEntry::create_shared(scope_,std::move(plan),std::move(keys)));
    return std::move(entry).release();
  }

 private:
  Result<VisionPrompt> prepare_keys(std::span<const int32_t> tokens,VisionKeys& keys,bool encode,bool borrowed=false) {
    // All slots share the tower's recording cache and its mutable scratch.
    const std::lock_guard lock(mutex_);
    const auto context=scope_->context;
    vl::DecodeWorkspace workspace;
    auto inspect=[&](size_t i)->Result<VisionGrid> {
      if (!encode) {
        ++counts_.decodes;
        return vl::count_image(*keys[i],context,workspace);
      }
      // Plan from headers first. The pipeline decodes and validates the complete
      // image exactly once per unique miss before any cache entry is published.
      ZERO_ASSIGN(header,vl::inspect_image(*keys[i]));
      return vl::image_grid(header.width,header.height,context);
    };
    auto project=[&](std::span<vl::ProjectionMiss> misses)->Status {
      while(!misses.empty()) {
        const auto group=misses.first(vl::projection_group_size(misses));
        std::array<vl::ProjectionDeviceWrite,max_images> writes;
        std::array<vl::PipelineImage,max_images> images{};
        std::optional<DispatchTrace::Scope> scope;
        auto* trace=DispatchTrace::current();
        std::string label;
        for(size_t j=0;j<group.size();++j) {
          const auto i=group[j].index;
          const auto grid=group[j].grid;
          if(trace) label+=std::format("{}image {} | grid {}x{}",j?", ":"",i+1,grid.width,grid.height);
          if(borrowed) keys[i]=std::make_shared<const ImageBytes>(*keys[i]);
          ZERO_ASSIGN(write,cache_.make_device(keys[i],grid));
          writes[j]=std::move(write);
          images[j]={*keys[i],grid,writes[j].buffer()};
        }
        if(trace) scope.emplace(*trace,label);
        counts_.decodes+=group.size();
        counts_.projections+=group.size();
        ++counts_.tower_runs;
        ZERO_CHECK(pipeline_->encode_group(std::span(images).first(group.size()),context));
        for(size_t j=0;j<group.size();++j) {
          ZERO_ASSIGN(lease,std::move(writes[j]).seal(1));
          group[j].lease=std::move(lease);
        }
        misses=misses.subspan(group.size());
      }
      return {};
    };
    ZERO_ASSIGN(batch,vl::project_image_groups(cache_,tokens,scope_->markers,keys,context,encode,inspect,project,false));
    if (encode) {
      auto rows=std::make_shared<VisionDeviceRows>();
      rows->context=gpu_;
      for (size_t i=0;i<batch.ranges.size();++i) {
        const auto& lease=batch.ranges[i].lease;
        keys[i]=lease.key();
        rows->buffers.push_back(lease.share_device_rows());
      }
      batch.prompt.device=std::move(rows);
    }
    return std::move(batch.prompt);
  }

  std::shared_ptr<ZeContext> gpu_;
  vl::ProjectorWeights weights_;
  vl::ProjectionCache cache_;
  std::optional<vl::Pipeline> pipeline_;
  mutable std::mutex mutex_;
  Counters counts_;
};
}

Result<std::shared_ptr<Projector>> Projector::open_device(const std::string& path,const GgufFile& file,
    const Qwen4Config& c,const Tokenizer& tokenizer,uint32_t context,std::shared_ptr<ZeContext> gpu,
    const std::string& directory) {
  if (!gpu || !context) return failure("missing projector context");
  ZERO_ASSIGN(proj,GgufFile::open(path));
  ZERO_ASSIGN(weights,vl::ProjectorWeights::load(*gpu,proj,file,c,tokenizer,3u<<20));
  ZERO_ASSIGN(cache,vl::ProjectionCache::create(gpu.get()));
  auto projector=std::make_shared<NativeProjector>(std::move(gpu),std::move(weights),std::move(cache),context);
  ZERO_CHECK(projector->initialize(directory));
  return projector;
}

Result<std::shared_ptr<Projector>> Projector::open(const std::string& path,
    const GgufFile& file,const Qwen4Config& c,const Tokenizer& tokenizer,uint32_t context,const std::string& directory) {
  ZERO_ASSIGN(gpu,ZeContext::create());
  return open_device(path,file,c,tokenizer,context,std::move(gpu),directory.empty()?ze_kernel_directory():directory);
}
}

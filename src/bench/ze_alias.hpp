#pragma once
#include "ze/batch.hpp"
#include "ze/paged.hpp"

namespace zero::alias {
enum class Mode { direct,contiguous,dma };
[[nodiscard]] Result<Mode> parse_mode(int argc,char** argv);

// Probe only. ZePagedMemory owns the address reservation, Range owns the mappings.
class Range {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Range>> create(ZeContext& ctx,size_t pages,Mode mode);
  ~Range();
  Range(const Range&)=delete;
  Range& operator=(const Range&)=delete;
  [[nodiscard]] Status allocate();
  [[nodiscard]] Status attach(const Range& source);
  [[nodiscard]] Status detach();
  [[nodiscard]] Status protect(bool readonly=true);
  [[nodiscard]] Status check_readonly() const;
  size_t chunk() const { return mode_==Mode::contiguous?buffer().size():reservation_->page_size(); }
  const ZeBuffer& buffer() const { return reservation_->buffer(); }
 private:
  explicit Range(ZeContext& ctx):ctx_(ctx) {}
  [[nodiscard]] Status bind(const Range* source);
  ZeContext& ctx_;
  std::unique_ptr<ZePagedMemory> reservation_;
  using Handles=std::vector<ze_physical_mem_handle_t>;
  std::shared_ptr<Handles> handles_;
  Mode mode_=Mode::direct;
  std::vector<int> exports_;
  size_t mapped_=0;
};

[[nodiscard]] Status write_pattern(ZeContext&,const Range&,int pattern);
[[nodiscard]] Result<ZeBatch> record(ZeContext&,const ZeKernel&,const Range&,const ZeBuffer& output);
[[nodiscard]] Status validate(ZeContext&,const ZeBuffer& output,int pattern);
}

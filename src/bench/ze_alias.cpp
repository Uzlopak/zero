#include "bench/ze_alias.hpp"
#include <fcntl.h>
#include <unistd.h>

namespace zero::alias {
Result<Mode> parse_mode(int argc,char** argv) {
  if(argc==2) return Mode::direct;
  if(argc==3 && std::string_view(argv[2])=="--contiguous") return Mode::contiguous;
  if(argc==3 && std::string_view(argv[2])=="--dma-buf") return Mode::dma;
  return failure("expected add.bin [--contiguous|--dma-buf]");
}

Result<std::unique_ptr<Range>> Range::create(ZeContext& ctx,size_t pages,Mode mode) {
  size_t page=0;
  ZERO_CHECK(ze_check(zeVirtualMemQueryPageSize(ctx.context(),ctx.device(),2u<<20,&page),"query page size"));
  if(!page || !pages || pages>SIZE_MAX/page) return failure("invalid page count");
  auto range=std::unique_ptr<Range>(new Range(ctx));
  ZERO_ASSIGN(reservation,ZePagedMemory::create(ctx,pages*page));
  range->reservation_=std::move(reservation);
  range->mode_=mode;
  range->exports_.reserve(pages);
  return range;
}
Range::~Range() {
  if(handles_) (void)detach();
}

Status Range::allocate() { return bind(nullptr); }
Status Range::attach(const Range& source) { return bind(&source); }

Status Range::bind(const Range* source) {
  const bool dma=mode_==Mode::dma;
  const size_t count=buffer().size()/chunk();
  if(handles_ || (source && (&source->ctx_!=&ctx_ || source->mapped_!=count || source->mode_!=mode_ ||
                             (dma && source->exports_.size()!=count))))
    return failure("unexpected mapping state");
  // Keep the original handle alive until the last direct mapping has been retired.
  const bool direct=source && !dma;
  handles_=direct?source->handles_:std::make_shared<Handles>();
  if(!direct) handles_->reserve(count);
  for(size_t i=0;i<count;++i) {
    if(direct) {
      ZERO_CHECK(ze_check(zeVirtualMemMap(ctx_.context(),buffer().data<char>()+i*chunk(),chunk(),(*handles_)[i],0,
                                          ZE_MEMORY_ACCESS_ATTRIBUTE_READONLY),"map same physical handle"));
      ++mapped_;
      continue;
    }
    ze_external_memory_export_desc_t export_desc{ZE_STRUCTURE_TYPE_EXTERNAL_MEMORY_EXPORT_DESC,nullptr,
                                                 ZE_EXTERNAL_MEMORY_TYPE_FLAG_DMA_BUF};
    ze_external_memory_import_fd_t import_desc{ZE_STRUCTURE_TYPE_EXTERNAL_MEMORY_IMPORT_FD,nullptr,
                                               ZE_EXTERNAL_MEMORY_TYPE_FLAG_DMA_BUF,-1};
    ze_physical_mem_desc_t desc{ZE_STRUCTURE_TYPE_PHYSICAL_MEM_DESC,dma?&export_desc:nullptr,
                                 ZE_PHYSICAL_MEM_FLAG_ALLOCATE_ON_DEVICE,chunk()};
    if(source) {
      // This driver reuses the export fd and closes each imported fd when destroying its handle.
      import_desc.fd=fcntl(source->exports_[i],F_DUPFD_CLOEXEC,0);
      if(import_desc.fd<0) return failure("cannot duplicate DMA-BUF");
      desc.pNext=&import_desc;
    }
    ze_physical_mem_handle_t handle{};
    const auto rc=zePhysicalMemCreate(ctx_.context(),ctx_.device(),&desc,&handle);
    if(rc!=ZE_RESULT_SUCCESS && import_desc.fd>=0) close(import_desc.fd);
    ZERO_CHECK(ze_check(rc,"create physical allocation"));
    handles_->push_back(handle);
    if(!source && dma) {
      ze_external_memory_export_fd_t out{ZE_STRUCTURE_TYPE_EXTERNAL_MEMORY_EXPORT_FD,nullptr,
                                         ZE_EXTERNAL_MEMORY_TYPE_FLAG_DMA_BUF,-1};
      ze_physical_mem_properties_t props{};
      props.stype=ZE_STRUCTURE_TYPE_PHYSICAL_MEM_PROPERTIES;
      props.pNext=&out;
      ZERO_CHECK(ze_check(zePhysicalMemGetProperties(ctx_.context(),handle,&props),"export DMA-BUF"));
      if(out.fd<0) return failure("missing DMA-BUF");
      exports_.push_back(out.fd);
      if(props.size<chunk()) return failure("undersized DMA-BUF");
    }
    const auto access=source?ZE_MEMORY_ACCESS_ATTRIBUTE_READONLY:ZE_MEMORY_ACCESS_ATTRIBUTE_READWRITE;
    ZERO_CHECK(ze_check(zeVirtualMemMap(ctx_.context(),buffer().data<char>()+i*chunk(),chunk(),handle,0,access),
                        "map physical page"));
    ++mapped_;
  }
  return {};
}
Status Range::detach() {
  while(mapped_) {
    ZERO_CHECK(ze_check(zeVirtualMemUnmap(ctx_.context(),buffer().data<char>()+(mapped_-1)*chunk(),chunk()),
                        "unmap page"));
    --mapped_;
  }
  while(handles_ && handles_.use_count()==1 && !handles_->empty()) {
    ZERO_CHECK(ze_check(zePhysicalMemDestroy(ctx_.context(),handles_->back()),"destroy physical allocation"));
    handles_->pop_back();
  }
  handles_.reset();
  for(int fd:exports_) close(fd);
  exports_.clear();
  return {};
}

Status Range::protect(bool readonly) {
  const auto access=readonly?ZE_MEMORY_ACCESS_ATTRIBUTE_READONLY:ZE_MEMORY_ACCESS_ATTRIBUTE_READWRITE;
  for(size_t i=0;i<mapped_;++i)
    ZERO_CHECK(ze_check(zeVirtualMemSetAccessAttribute(ctx_.context(),buffer().data<char>()+i*chunk(),chunk(),access),
                        "set access"));
  if(readonly) return check_readonly();
  return {};
}
Status Range::check_readonly() const {
  if(!mapped_) return failure("missing mapping");
  for(size_t i=0;i<mapped_;++i) {
    ze_memory_access_attribute_t access{};
    size_t bytes=0;
    ZERO_CHECK(ze_check(zeVirtualMemGetAccessAttribute(ctx_.context(),buffer().data<char>()+i*chunk(),chunk(),
                                                     &access,&bytes),"query access"));
    if(access!=ZE_MEMORY_ACCESS_ATTRIBUTE_READONLY || bytes<chunk()) return failure("missing read-only attribute");
  }
  return {};
}

namespace {
float value(size_t i,int pattern) {
  return float((i*37+i/1024)%16381)+float(pattern*16384);
}
}
Status write_pattern(ZeContext& ctx,const Range& range,int pattern) {
  std::vector<float> input(range.buffer().size()/sizeof(float));
  for(size_t i=0;i<input.size();++i) input[i]=value(i,pattern);
  return ctx.copy(range.buffer().mapped(),input.data(),range.buffer().size());
}
Result<ZeBatch> record(ZeContext& ctx,const ZeKernel& add,const Range& source,const ZeBuffer& output) {
  const size_t bytes=source.buffer().size();
  if(bytes%32 || bytes/32>UINT32_MAX) return failure("invalid dispatch size");
  if(output.size()!=bytes) return failure("invalid readback size");
  ZERO_ASSIGN(batch,ZeBatch::create(ctx,1));
  ZERO_CHECK(batch.add("read alias",add,{uint32_t(bytes/32),1,1},{8,1,1},{source.buffer(),source.buffer(),output}));
  ZERO_CHECK(batch.prepare());
  return batch;
}
Status validate(ZeContext& ctx,const ZeBuffer& output,int pattern) {
  std::vector<float> values(output.size()/sizeof(float));
  ZERO_CHECK(ctx.copy(values.data(),output.mapped(),output.size()));
  for(size_t i=0;i<values.size();++i)
    if(values[i]!=2*value(i,pattern)) return failure("wrong GPU result at float "+std::to_string(i));
  return {};
}
}

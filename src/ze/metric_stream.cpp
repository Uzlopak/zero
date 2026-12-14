#include "ze/metric_stream_state.hpp"
#include <chrono>
#include <thread>
namespace zero {
ZeMetricStream::ZeMetricStream()=default;
ZeMetricStream::~ZeMetricStream()=default;
ZeMetricStream::State::~State(){
  if(live){stop=true;(void)pthread_join(thread,nullptr);}
  if(stream)zetMetricStreamerClose(stream);
  if(active)zetContextActivateMetricGroups(ctx->context(),ctx->device(),0,nullptr);
}
Result<std::unique_ptr<ZeMetricStream>> ZeMetricStream::create(uint32_t period_ns){
  if(!period_ns)return failure("metric sampling period must be positive");
  auto self=std::unique_ptr<ZeMetricStream>(new ZeMetricStream);
  self->state_=std::make_unique<State>();auto& s=*self->state_;
  ZERO_ASSIGN(ctx,ZeContext::create(false));s.ctx=std::move(ctx);
  uint32_t count=0;
  ZERO_CHECK(ze_check(zetMetricGroupGet(s.ctx->device(),&count,nullptr),"zetMetricGroupGet"));
  std::vector<zet_metric_group_handle_t> groups(count);
  ZERO_CHECK(ze_check(zetMetricGroupGet(s.ctx->device(),&count,groups.data()),"zetMetricGroupGet"));
  for(const auto group:groups){
    zet_metric_group_properties_t p{ZET_STRUCTURE_TYPE_METRIC_GROUP_PROPERTIES};
    ZERO_CHECK(ze_check(zetMetricGroupGetProperties(group,&p),"zetMetricGroupGetProperties"));
    if(std::string_view(p.name)=="ComputeBasic" && (p.samplingType&ZET_METRIC_GROUP_SAMPLING_TYPE_FLAG_TIME_BASED))s.group=group;
  }
  if(!s.group)return failure("no time-based ComputeBasic metrics (set ZET_ENABLE_METRICS=1 before startup)",ErrorCode::unsupported);
  count=0;
  ZERO_CHECK(ze_check(zetMetricGet(s.group,&count,nullptr),"zetMetricGet"));
  std::vector<zet_metric_handle_t> metrics(count);
  ZERO_CHECK(ze_check(zetMetricGet(s.group,&count,metrics.data()),"zetMetricGet"));
  for(const auto metric:metrics){
    zet_metric_properties_t p{ZET_STRUCTURE_TYPE_METRIC_PROPERTIES};
    ZERO_CHECK(ze_check(zetMetricGetProperties(metric,&p),"zetMetricGetProperties"));s.names.emplace_back(p.name);
  }
  if(s.names.empty())return failure("ComputeBasic has no metrics",ErrorCode::unsupported);
  ze_device_properties_t properties{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES_1_2};
  ZERO_CHECK(ze_check(zeDeviceGetProperties(s.ctx->device(),&properties),"zeDeviceGetProperties"));
  s.device_hz=properties.timerResolution;
  if(!s.device_hz)return failure("device has no timestamp frequency",ErrorCode::unsupported);
  ZERO_CHECK(ze_check(zetContextActivateMetricGroups(s.ctx->context(),s.ctx->device(),1,&s.group),"zetContextActivateMetricGroups"));
  s.active=true;s.period=period_ns;
  // Bounded capture storage avoids file I/O and allocations in the workload interval. Overflow invalidates capture.
  s.raw.resize(128u<<20);s.scratch.resize(1u<<20);s.chunks.reserve(20000);
  return self;
}
Status ZeMetricStream::start(){
  auto& s=*state_;
  if(s.stream)return failure("metric stream already running");
  s.used=0;s.chunks.clear();s.stop=false;s.worker_code=ZE_RESULT_SUCCESS;
  zet_metric_streamer_desc_t d{ZET_STRUCTURE_TYPE_METRIC_STREAMER_DESC,nullptr,4096,s.period};
  ZERO_CHECK(ze_check(zetMetricStreamerOpen(s.ctx->context(),s.ctx->device(),s.group,&d,nullptr,&s.stream),"zetMetricStreamerOpen"));
  s.actual_period=d.samplingPeriod;
  const int error=pthread_create(&s.thread,nullptr,State::run,&s);
  if(error)return failure("cannot start metric reader: "+std::to_string(error),ErrorCode::io);
  s.live=true;
  return ze_check(zeDeviceGetGlobalTimestamps(s.ctx->device(),&s.start_host,&s.start_gpu),"metric start timestamps");
}
Status ZeMetricStream::finish(std::ostream& out){
  auto& s=*state_;
  if(!s.stream || !s.live)return failure("metric stream is not running");
  const Status clocks=ze_check(zeDeviceGetGlobalTimestamps(s.ctx->device(),&s.end_host,&s.end_gpu),"metric end timestamps");
  // The final periodic report must reach the reader. Both this drain and decoding its values are outside timing.
  std::this_thread::sleep_for(std::chrono::milliseconds(5));s.stop=true;
  const int joined=pthread_join(s.thread,nullptr);
  if(joined)return failure("cannot join metric reader: "+std::to_string(joined),ErrorCode::io);
  s.live=false;
  const Status closed=ze_check(zetMetricStreamerClose(s.stream),"zetMetricStreamerClose");
  if(closed)s.stream=nullptr;
  ZERO_CHECK(clocks);ZERO_CHECK(closed);ZERO_CHECK(ze_check(s.worker_code,"metric stream read (capture incomplete)"));
  return s.write(out);
}
void* ZeMetricStream::State::run(void* data){
  auto& s=*static_cast<State*>(data);
  while(!s.stop){s.drain();std::this_thread::sleep_for(std::chrono::milliseconds(5));}
  s.drain();return nullptr;
}
}

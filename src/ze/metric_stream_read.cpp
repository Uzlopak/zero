#include "ze/metric_stream_state.hpp"
#include "ze/metric_window.hpp"
#include <algorithm>
#include <cstring>
#include <iomanip>
namespace zero {
void ZeMetricStream::State::drain(){
  if(worker_code!=ZE_RESULT_SUCCESS)return;
  for(;;){
    size_t bytes=scratch.size();
    const auto code=zetMetricStreamerReadData(stream,4096,&bytes,scratch.data());
    if(code!=ZE_RESULT_SUCCESS && code!=ZE_RESULT_NOT_READY){worker_code=code;return;}
    if(!bytes || code==ZE_RESULT_NOT_READY)return;
    if(bytes>raw.size()-used || chunks.size()==chunks.capacity()){
      worker_code=ZE_RESULT_ERROR_OUT_OF_HOST_MEMORY;return;
    }
    std::memcpy(raw.data()+used,scratch.data(),bytes);chunks.emplace_back(used,bytes);used+=bytes;
    if(bytes<scratch.size()/2)return;
  }
}
Status ZeMetricStream::State::write(std::ostream& out) const {
  const auto index=[&](const char* name){return size_t(std::ranges::find(names,name)-names.begin());};
  const auto time=index("QueryBeginTime"),duration=index("GpuTime"),read=index("GtiReadThroughput"),write=index("GtiWriteThroughput");
  if(time==names.size() || duration==names.size() || read==names.size() || write==names.size())
    return failure("ComputeBasic has no timestamp or memory-traffic counters",ErrorCode::unsupported);
  const auto number=[](const zet_typed_value_t& v)->double {
    switch(v.type){
      case ZET_VALUE_TYPE_UINT32:return double(v.value.ui32);
      case ZET_VALUE_TYPE_UINT64:return double(v.value.ui64);
      case ZET_VALUE_TYPE_FLOAT32:return double(v.value.fp32);
      case ZET_VALUE_TYPE_FLOAT64:return v.value.fp64;
      case ZET_VALUE_TYPE_BOOL8:return v.value.b8?1:0;
      default:return -1;
    }
  };
  MetricWindow window{double(start_gpu)/double(device_hz)*1e9,double(end_gpu)/double(device_hz)*1e9};
  out<<"# device_hz="<<device_hz<<",period_ns="<<actual_period<<",host_start="<<start_host
     <<",host_end="<<end_host<<",gpu_start="<<start_gpu<<",gpu_end="<<end_gpu<<'\n';
  for(size_t j=0;j<names.size();++j)out<<(j?",":"")<<names[j];
  out<<'\n';
  size_t rows=0;
  out<<std::setprecision(17);
  for(const auto& [offset,size]:chunks){
    uint32_t count=0;constexpr auto kind=ZET_METRIC_GROUP_CALCULATION_TYPE_METRIC_VALUES;
    ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group,kind,size,raw.data()+offset,&count,nullptr),"metric value count"));
    std::vector<zet_typed_value_t> values(count);
    ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group,kind,size,raw.data()+offset,&count,values.data()),"metric values"));
    if(count%names.size())return failure("incomplete metric row");
    rows+=count/names.size();
    for(size_t j=0;j<count;j+=names.size())
      // GTI reports a quarter of Arc 140T traffic; calibrated with a known-size streaming read.
      ZERO_CHECK(window.add(number(values[j+time]),number(values[j+duration]),
          4*number(values[j+read]),4*number(values[j+write])));
    for(size_t j=0;j<count;++j){
      if(j%names.size())out<<',';
      const auto& v=values[j];
      switch(v.type){
        case ZET_VALUE_TYPE_UINT32:out<<v.value.ui32;break;
        case ZET_VALUE_TYPE_UINT64:out<<v.value.ui64;break;
        case ZET_VALUE_TYPE_FLOAT32:out<<v.value.fp32;break;
        case ZET_VALUE_TYPE_FLOAT64:out<<v.value.fp64;break;
        case ZET_VALUE_TYPE_BOOL8:out<<unsigned(v.value.b8);break;
        default:return failure("unsupported metric value type");
      }
      if(j%names.size()+1==names.size())out<<'\n';
    }
  }
  out<<"# read_bytes="<<window.read_bytes<<",write_bytes="<<window.write_bytes
     <<",sample_coverage="<<window.sample_ns/(window.end_ns-window.start_ns)<<'\n'
     <<"# average_rw_gbs="<<(window.read_bytes+window.write_bytes)/double(end_host-start_host)<<'\n';
  if(!out)return failure("failed to write metric stream",ErrorCode::io);
  if(!rows)return failure("metric stream returned no samples",ErrorCode::unsupported);
  return {};
}
}

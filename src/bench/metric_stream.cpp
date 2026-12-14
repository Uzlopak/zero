#include "bench/metric_stream.hpp"
#include "ze/metric_stream.hpp"
#include <cstdlib>
#include <fstream>
namespace zero {
namespace {
class Capture final:public InferenceBenchObserver {
 public:
  Capture(std::unique_ptr<ZeMetricStream> stream,std::string prefix):stream_(std::move(stream)),prefix_(std::move(prefix)){}
  [[nodiscard]] Status begin(const InferenceBenchCase& test,uint32_t repetition) override {
    out_.open(prefix_+"-"+test.name()+"-"+std::to_string(repetition)+".csv");
    if(!out_)return failure("cannot open metric stream output",ErrorCode::io);
    return stream_->start();
  }
  [[nodiscard]] Status end() override {
    const Status captured=stream_->finish(out_);out_.close();ZERO_CHECK(captured);
    if(!out_)return failure("cannot close metric stream output",ErrorCode::io);
    return {};
  }
 private:
  std::unique_ptr<ZeMetricStream> stream_;
  std::string prefix_;
  std::ofstream out_;
};
}
Result<std::unique_ptr<InferenceBenchObserver>> inference_bench_metric_stream(InferenceBenchMetadata& m){
  const char* prefix=std::getenv("ZERO_ZE_METRIC_STREAM");
  if(!prefix || !*prefix)return std::unique_ptr<InferenceBenchObserver>{};
  const char* enabled=std::getenv("ZET_ENABLE_METRICS");
  if(!enabled || std::string_view(enabled)!="1")return failure("metric streaming needs ZET_ENABLE_METRICS=1 before startup");
  const char* requested=std::getenv("ZERO_ZE_METRIC_PERIOD_NS");
  ZERO_ASSIGN(period,parse_number<uint32_t>(requested?requested:"250000","ZERO_ZE_METRIC_PERIOD_NS"));
  ZERO_ASSIGN(stream,ZeMetricStream::create(period));
  m.profiling=true;
  m.settings.emplace_back("ZERO_ZE_METRIC_STREAM",prefix);
  m.settings.emplace_back("ZERO_ZE_METRIC_PERIOD_NS",std::to_string(period));
  return std::unique_ptr<InferenceBenchObserver>(new Capture(std::move(stream),prefix));
}
}

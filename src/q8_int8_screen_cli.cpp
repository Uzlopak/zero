#include "q8_int8_screen.hpp"
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
Status run(int argc,char** argv) {
  if (argc<3) return failure("usage: q8_int8_screen MODEL CAPTURE [CAPTURE...]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(weights,q8_head_weights(file));
  std::cerr<<"scope=CPU integer-dot numerical simulation; GPU INT8 execution and performance are unmeasured\n";
  std::cout<<"capture,context,token,planes,max_activation_abs,max_quantization_abs,max_gpu_abs,reference_gpu_abs,greedy_match,quantization_2e-5,gpu_2e-5\n"<<std::setprecision(10);
  for (int i=2;i<argc;++i) {
    ZERO_ASSIGN(row,read_head_capture(argv[i]));
    ZERO_ASSIGN(results,screen_q8_int8(weights,row));
    for (uint32_t p=0;p<4;++p) {
      const auto& r=results[p];
      std::cout<<argv[i]<<','<<row.context_begin<<','<<row.token<<','<<p+1<<','
          <<r.activation_error<<','<<r.quantization_error<<','<<r.gpu_error<<','<<r.reference_gpu_error<<','
          <<(r.candidate_token==r.gpu_token)<<','<<(r.quantization_error<=2e-5)<<','<<(r.gpu_error<=2e-5)<<'\n';
    }
    if (!std::cout.flush()) return failure("writing Q8 INT8 screen report failed",ErrorCode::io);
  }
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto status=zero::run(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}

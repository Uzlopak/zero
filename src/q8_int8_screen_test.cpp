#include "q8_int8_screen.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cmath>
#include <limits>

int main() {
  using namespace zero;
  std::vector<uint8_t> raw(68);
  raw[1]=0x34;raw[35]=0x38; // independent FP16 scales 0.25 and 0.5
  ModelHeadCapture row{200,17,7,std::vector<float>(32),std::vector<float>(2)};
  for (uint32_t j=0;j<32;++j) {
    row.input[j]=float(int((j*7)%41)-20)/127.f;
    raw[2+j]=uint8_t(int8_t(int(j%7)-3));
    raw[36+j]=uint8_t(int8_t(3-int(j%5)));
  }
  for (uint32_t r=0;r<2;++r) {
    double sum=0;
    for (uint32_t j=0;j<32;++j) {
      const int q=r?3-int(j%5):int(j%7)-3;
      sum+=double(row.input[j])*q*(r?0.5:0.25);
    }
    row.logits[r]=float(2*std::tanh(sum/2));
  }
  const Q8HeadWeights w{32,2,2,2,raw,7};
  const auto screen=test_value(screen_q8_int8(w,row));
  test_require(screen[0].quantization_error>screen[2].quantization_error,"INT8 residual planes did not improve accuracy");
  test_require(screen[3].activation_error==0 && screen[3].quantization_error<1e-12 && screen[3].gpu_error<2e-5,
      "exact four-plane fixture failed projection/softcap reconstruction");
  const uint32_t expected=row.logits[1]>row.logits[0]?1:0;
  test_require(screen[3].gpu_token==expected && screen[3].candidate_token==expected &&
      screen[3].reference_token==expected,"integer screen changed the greedy winner");
  for (uint32_t fault=0;fault<4;++fault) {
    auto invalid=row;
    if (!fault) invalid.weight_identity=8;
    if (fault==1) invalid.input.pop_back();
    if (fault==2) invalid.logits.pop_back();
    if (fault==3) invalid.input[0]=std::numeric_limits<float>::quiet_NaN();
    test_require(!screen_q8_int8(w,invalid),"invalid capture accepted by integer screen");
  }
}

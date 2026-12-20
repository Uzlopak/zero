#include "qwen-asr/resample_features_harness.hpp"
#include "core/test_support.hpp"
int main(int argc,char** argv) {
  test_ok(zero::asr::run_resample_features_harness(argc,argv,true));
}

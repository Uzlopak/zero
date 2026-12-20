#include "qwen-asr/resample_features_harness.hpp"
#include <cstdio>
int main(int argc,char** argv) {
  auto result=zero::asr::run_resample_features_harness(argc,argv,false);
  if(!result) { std::fprintf(stderr,"%s\n",result.error().message.c_str()); return 1; }
  return 0;
}

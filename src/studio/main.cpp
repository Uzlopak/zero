// Runs a studio case: checks each variant's output against the shipped kernel and, with --repeat, times them.
// usage: ze_studio CASE.yaml [--kernels DIR] [--variants DIR] [--repeat N] [--results FILE]
#include "core/file_read.hpp"
#include "studio/run.hpp"
#include <cstdio>
#include <ctime>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Status studio(int argc, char** argv) {
  if (argc<2) return failure("usage: ze_studio CASE.yaml [--kernels DIR] [--variants DIR] [--repeat N] [--results FILE]");
  StudioOptions options;
  std::string results_path;
  for (int i=2;i<argc;i+=2) {
    const std::string_view flag=argv[i];
    if (i+1>=argc) return failure("missing value of "+std::string(flag));
    if (flag=="--kernels") options.kernels=argv[i+1];
    else if (flag=="--variants") options.variants=argv[i+1];
    else if (flag=="--results") results_path=argv[i+1];
    else if (flag=="--repeat") { ZERO_ASSIGN(n,parse_number<uint32_t>(argv[i+1],"--repeat")); options.repeat=n; }
    else return failure("unknown option "+std::string(flag));
  }
  std::ifstream file(argv[1]);
  if (!file) return failure(std::string("cannot open ")+argv[1],ErrorCode::io);
  ZERO_ASSIGN(text,read_text(file,argv[1]));
  ZERO_ASSIGN(spec,parse_studio_case(text));
  ZERO_ASSIGN(results,run_studio_case(spec,options));
  std::printf("%-12s %-20s %-9s %4s %4s %6s","kernel","variant","output","simd","grf","spill");
  if (options.repeat) std::printf(" %9s %9s %9s %7s","median ms","min","max","GB/s");
  std::printf("\n");
  bool identical=true;
  for (const auto& r:results) {
    identical&=r.identical;
    std::printf("%-12s %-20s %-9s %4u %4u %6u",r.kernel.c_str(),r.variant.c_str(),r.identical?"ok":"WRONG",
                r.subgroup,r.registers,r.spill_bytes);
    if (!r.ms.empty()) {
      const double median=r.ms[r.ms.size()/2];
      std::printf(" %9.3f %9.3f %9.3f %7.1f",median,r.ms.front(),r.ms.back(),double(r.bytes)/median/1e6);
    }
    std::printf("\n");
  }
  if (!results_path.empty() && options.repeat) {
    std::ofstream out(results_path,std::ios::app);
    for (const auto& r:results)
      out<<"{\"time\":"<<std::time(nullptr)<<",\"case\":\""<<spec.name<<"\",\"kernel\":\""<<r.kernel<<"\",\"variant\":\""
         <<r.variant<<"\",\"identical\":"<<(r.identical?"true":"false")<<",\"median_ms\":"<<r.ms[r.ms.size()/2]
         <<",\"min_ms\":"<<r.ms.front()<<",\"max_ms\":"<<r.ms.back()<<",\"bytes\":"<<r.bytes<<"}\n";
    if (!out.flush()) return failure("cannot write "+results_path,ErrorCode::io);
  }
  if (!identical) return failure("a kernel's output is wrong");
  return {};
}
}
}

int main(int argc, char** argv) {
  const auto status=zero::studio(argc,argv);
  if (status) return 0;
  std::cerr<<"ze_studio: "<<status.error().message<<'\n';
  return 1;
}

// Runs a studio case: checks each variant's output against the shipped kernel and, with --repeat, times them.
// usage: ze_studio CASE.yaml [--kernels DIR] [--variants DIR] [--repeat N] [--plain CALLS] [--boundary 1] [--results FILE] [--label TEXT]
#include "core/file_read.hpp"
#include "studio/report.hpp"
#include "studio/run.hpp"
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Status studio(int argc, char** argv) {
  if (argc<2) return failure("usage: ze_studio CASE.yaml [--kernels DIR] [--variants DIR] [--repeat N] [--plain CALLS] [--boundary 1] [--results FILE] [--label TEXT]");
  StudioOptions options;
  std::string results_path, label;
  for (int i=2;i<argc;i+=2) {
    const std::string_view flag=argv[i];
    if (i+1>=argc) return failure("missing value of "+std::string(flag));
    if (flag=="--kernels") options.kernels=argv[i+1];
    else if (flag=="--variants") options.variants=argv[i+1];
    else if (flag=="--results") results_path=argv[i+1];
    else if (flag=="--label") label=argv[i+1];
    else if (flag=="--boundary") options.boundary=std::string_view(argv[i+1])!="0";
    else if (flag=="--repeat") { ZERO_ASSIGN(n,parse_number<uint32_t>(argv[i+1],"--repeat")); options.repeat=n; }
    else if (flag=="--plain") { ZERO_ASSIGN(n,parse_number<uint32_t>(argv[i+1],"--plain")); options.plain=n; }
    else return failure("unknown option "+std::string(flag));
  }
  std::ifstream file(argv[1]);
  if (!file) return failure(std::string("cannot open ")+argv[1],ErrorCode::io);
  ZERO_ASSIGN(text,read_text(file,argv[1]));
  ZERO_ASSIGN(spec,parse_studio_case(text));
  ZERO_ASSIGN(results,run_studio_case(spec,options));
  print_studio_results(results);
  if (options.boundary) std::cout<<"checked across a 4 GiB address boundary\n";
  for (const auto& r:results)
    if (!r.boundary.empty()) std::cout<<r.kernel<<'/'<<r.variant<<" goes wrong across a 4 GiB address boundary: "<<r.boundary<<'\n';
  if (!spec.loose.empty())
    std::cout<<"loose by choice (tolerance "<<spec.tolerance<<", absolute "<<spec.absolute<<"): "<<spec.loose<<'\n';
  if (!results_path.empty() && options.repeat) ZERO_CHECK(append_studio_results(results_path,spec.name,label,results));
  for (const auto& r:results)
    if (!r.passed) return failure("a kernel's output is wrong");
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

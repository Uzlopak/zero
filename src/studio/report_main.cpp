// Writes one HTML page from the results the studio has kept.
// usage: ze_studio_report [STUDIO_DIR] [OUT.html]   (defaults: studio, build/studio/report.html)
#include "studio/results.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
namespace fs=std::filesystem;
Status report(const fs::path& studio, const fs::path& out) {
  std::vector<fs::path> files;
  std::error_code error;
  for (fs::recursive_directory_iterator it(studio,error),end;!error && it!=end;it.increment(error))
    if (it->path().extension()==".jsonl") files.push_back(it->path());
  if (error) return failure("cannot list "+studio.string(),ErrorCode::io);
  std::ranges::sort(files);
  std::vector<StudioRecord> records;
  for (const auto& file:files) {
    std::ifstream in(file);
    if (!in) return failure("cannot open "+file.string(),ErrorCode::io);
    size_t number=0;
    for (std::string line;std::getline(in,line);) {
      ++number;
      if (line.empty()) continue;
      auto record=parse_studio_record(line);
      if (!record) return failure(file.string()+":"+std::to_string(number)+": "+record.error().message);
      records.push_back(std::move(*record));
    }
  }
  const auto entries=studio_entries(records);
  if (entries.empty()) return failure("no results under "+studio.string()+"; run scripts/studio_bench.sh first");
  if (const auto folder=out.parent_path();!folder.empty()) fs::create_directories(folder,error);
  std::ofstream page(out);
  page<<studio_html(entries);
  if (!page.flush()) return failure("cannot write "+out.string(),ErrorCode::io);
  std::cout<<out.string()<<": "<<entries.size()<<" variants from "<<files.size()<<" result files\n";
  return {};
}
}
}

int main(int argc, char** argv) {
  const auto status=zero::report(argc>1?argv[1]:"studio",argc>2?argv[2]:"build/studio/report.html");
  if (status) return 0;
  std::cerr<<"ze_studio_report: "<<status.error().message<<'\n';
  return 1;
}

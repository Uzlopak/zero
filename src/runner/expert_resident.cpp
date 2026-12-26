#include "runner/expert_resident.hpp"
#include <charconv>
#include <cstdio>
#include <fstream>
#include <iomanip>

namespace zero {
namespace {
constexpr std::string_view magic="zero-experts 1 ";
template <typename T>
[[nodiscard]] bool take(std::string_view& line,T& value) {
  const auto [end,error]=std::from_chars(line.data(),line.data()+line.size(),value);
  if (error!=std::errc{}) return false;
  line.remove_prefix(size_t(end-line.data()));
  if (!line.empty() && line.front()==' ') line.remove_prefix(1);
  return true;
}
}

Status write_residents(const std::string& path,uint32_t layers,uint32_t experts,std::span<const ResidentExpert> held) {
  // Written beside the list and moved over it, so a reader never sees half a list.
  const std::string next=path+".tmp";
  {
    std::ofstream out(next,std::ios::trunc);
    out<<magic<<layers<<' '<<experts<<'\n'<<std::setprecision(9);
    for (const auto& e:held) out<<e.layer<<' '<<e.expert<<' '<<e.score<<'\n';
    out.flush();
    if (!out) return failure("cannot write "+next,ErrorCode::io);
  }
  if (std::rename(next.c_str(),path.c_str())) return failure("cannot replace "+path,ErrorCode::io);
  return {};
}

Result<std::vector<ResidentExpert>> read_residents(const std::string& path,uint32_t layers,uint32_t experts) {
  std::ifstream in(path);
  std::string text;
  if (!std::getline(in,text) || !text.starts_with(magic)) return failure("no expert list in "+path,ErrorCode::io);
  std::string_view header=std::string_view(text).substr(magic.size());
  uint32_t listed_layers=0,listed_experts=0;
  if (!take(header,listed_layers) || !take(header,listed_experts) || !header.empty() ||
      listed_layers!=layers || listed_experts!=experts)
    return failure("expert list of another model: "+path,ErrorCode::validation);
  std::vector<ResidentExpert> held;
  std::vector<bool> seen(size_t(layers)*experts);
  while (std::getline(in,text)) {
    std::string_view line=text;
    ResidentExpert e{};
    if (!take(line,e.layer) || !take(line,e.expert) || !take(line,e.score) || !line.empty() || e.layer>=layers ||
        e.expert>=experts || seen[size_t(e.layer)*experts+e.expert])
      return failure("broken expert list: "+path,ErrorCode::validation);
    seen[size_t(e.layer)*experts+e.expert]=true;
    held.push_back(e);
  }
  return held;
}
}

#include "studio/results.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
// The lines are written by append_studio_results, flat and with these four strings, so no JSON library is needed.
Result<StudioRecord> parse_studio_record(std::string_view line) {
  StudioRecord out;
  if (line.size()<2 || line.front()!='{' || line.back()!='}') return failure("studio: not a result line");
  line=line.substr(1,line.size()-2);
  while (!line.empty()) {
    if (line.front()!='"') return failure("studio: a result line's key is not quoted");
    const size_t key_end=line.find('"',1);
    if (key_end==std::string_view::npos || key_end+1>=line.size() || line[key_end+1]!=':')
      return failure("studio: a result line's key has no value");
    const std::string key(line.substr(1,key_end-1));
    line.remove_prefix(key_end+2);
    if (!line.empty() && line.front()=='"') {
      const size_t end=line.find('"',1);
      if (end==std::string_view::npos) return failure("studio: a result line's text does not end");
      const std::string text(line.substr(1,end-1));
      if (key=="kernel") out.kernel=text;
      else if (key=="case") out.case_name=text;
      else if (key=="variant") out.variant=text;
      else if (key=="label") out.label=text;
      line.remove_prefix(end+1);
    } else {
      const std::string_view word=line.substr(0,line.find(','));
      double value=0;
      if (word=="true") value=1;
      else if (word!="false") {
        const auto parsed=std::from_chars(word.data(),word.data()+word.size(),value);
        if (parsed.ec!=std::errc() || parsed.ptr!=word.data()+word.size()) return failure("studio: bad number for "+key);
      }
      out.values[key]=value;
      line.remove_prefix(word.size());
    }
    if (!line.empty()) {
      if (line.front()!=',') return failure("studio: a result line lacks a comma");
      line.remove_prefix(1);
    }
  }
  if (out.kernel.empty() || out.variant.empty()) return failure("studio: a result line names no kernel");
  return out;
}

std::vector<StudioEntry> studio_entries(const std::vector<StudioRecord>& records) {
  const auto counters=[](const StudioRecord& r) { return r.label.ends_with(" counters"); };
  std::map<std::pair<std::string,std::string>,double> latest;  // (kernel, case) -> time of its last timed run
  for (const auto& r:records) if (!counters(r)) latest[{r.kernel,r.case_name}]=r.value("time");
  // "shipped" sorts before every other variant through the false in the key.
  std::map<std::tuple<std::string,std::string,bool,std::string>,StudioEntry> entries;
  for (const auto& r:records) {
    StudioEntry& entry=entries[{r.kernel,r.case_name,r.variant!="shipped",r.variant}];
    if (counters(r)) { entry.counters=r; continue; }
    if (!entry.timed.kernel.empty()) entry.history.emplace_back(entry.timed.label,entry.timed.value("speedup"));
    entry.timed=r;
  }
  std::vector<StudioEntry> out;
  for (auto& [key,entry]:entries)
    if (!entry.timed.kernel.empty() && entry.timed.value("time")==latest[{entry.timed.kernel,entry.timed.case_name}])
      out.push_back(std::move(entry));
  return out;
}
}

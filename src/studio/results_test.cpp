#include "core/test_support.hpp"
#include "studio/results.hpp"

int main() {
  using namespace zero;
  const auto line=[](const char* variant, const char* label, int time, double speedup, bool correct, bool same) {
    return std::string("{\"time\":")+std::to_string(time)+",\"case\":\"c\",\"label\":\""+label+"\",\"kernel\":\"add\",\"variant\":\""+
           variant+"\",\"correct\":"+(correct?"true":"false")+",\"same_as_shipped\":"+(same?"true":"false")+
           ",\"error\":inf,\"median_ms\":2.5,\"speedup\":"+std::to_string(speedup)+"}";
  };
  const auto first=test_value(parse_studio_record(line("shipped","abc",1,1,true,true)));
  test_require(first.kernel=="add" && first.variant=="shipped" && first.label=="abc" && first.case_name=="c","names");
  test_require(first.value("median_ms")==2.5 && first.value("correct")==1 && !first.has("stall"),"values");
  test_require(!parse_studio_record("{\"kernel\":"),"accepted a broken line");
  test_require(!parse_studio_record("{\"case\":\"c\"}"),"accepted a line without a kernel");
  std::vector<StudioRecord> records;
  for (const auto& text:{line("shipped","a",1,1,true,true),line("gone","a",1,3,true,true),line("wide","a",1,1.5,true,true),
                         line("shipped","b",2,1,true,true),line("wide","b",2,2,false,false),
                         line("wide","b counters",3,9,true,true)})
    records.push_back(test_value(parse_studio_record(text)));
  const auto entries=studio_entries(records);
  test_require(entries.size()==2 && entries[0].timed.variant=="shipped" && entries[1].timed.variant=="wide","latest run only, shipped first");
  test_require(entries[1].timed.value("speedup")==2,"counter runs do not set the time");
  test_require(entries[1].counters.value("speedup")==9,"counter runs are kept beside it");
  test_require(entries[1].history.size()==1 && entries[1].history[0].first=="a" && entries[1].history[0].second==1.5,"history");
  test_require(entries[0].usable() && !entries[1].usable(),"a wrong variant cannot win");
  const std::string page=studio_html(entries);
  test_require(page.find("<!DOCTYPE html>")==0 && page.find("wide")!=std::string::npos,"page");
  test_require(page.find("WRONG")!=std::string::npos,"a wrong variant is marked");
  auto odd=entries;
  odd[1].timed.label="<b>";
  odd[1].history={{"<script>",1}};
  test_require(studio_html(odd).find("<script>")==std::string::npos,"text is escaped");
  return 0;
}

#include "mtp_graph_options.hpp"
#include "test_support.hpp"
#include <array>

int main() {
  using namespace zero;
  const std::array<std::string_view,4> base{"model","draft","prompt","output"};
  const auto options=test_value(parse_mtp_graph_options(base));
  test_require(options.samples==2 && options.output=="output","MTP graph capture defaults");
  test_require(options.cache_counters && options.rows==0,"MTP export must measure counters for all variants by default");
  for (const auto row:{"1","2","4","8"}) {
    const std::array<std::string_view,7> selected{"m","d","p","o","2","--rows",row};
    test_require(test_value(parse_mtp_graph_options(selected)).rows==test_value(parse_number<uint32_t>(row,"row")),
        "single-variant capture rejected");
  }
  for (const auto row:{"0","3","5","9","-1","bad"}) {
    const std::array<std::string_view,7> selected{"m","d","p","o","2","--rows",row};
    test_require(!parse_mtp_graph_options(selected),"unsupported capture variant accepted");
  }
  const std::array<std::string_view,6> timestamp_only{"m","d","p","o","2","--no-cache-counters"};
  test_require(!test_value(parse_mtp_graph_options(timestamp_only)).cache_counters,"counter opt-out ignored");
  const std::array<std::string_view,6> truncated{"m","d","p","o","2","--rows"};
  test_require(!parse_mtp_graph_options(truncated),"missing active rows accepted");
  const std::array<std::string_view,6> unknown{"m","d","p","o","2","--unknown"};
  test_require(!parse_mtp_graph_options(unknown),"unknown capture option accepted");
  const std::array<std::string_view,8> combined{"m","d","p","o","--no-cache-counters","--rows","2","4"};
  const auto custom=test_value(parse_mtp_graph_options(combined));
  test_require(custom.samples==4 && custom.rows==2 && !custom.cache_counters,"combined capture overrides lost");
  test_require(!parse_mtp_graph_options({}),"missing capture paths accepted");
  for (size_t field=0;field<base.size();++field) {
    auto invalid=base;invalid[field]="";
    test_require(!parse_mtp_graph_options(invalid),"empty capture path accepted");
  }
  for (const auto value:{"0","1","17","-1","bad"}) {
    const std::array<std::string_view,5> invalid{"m","d","p","o",value};
    test_require(!parse_mtp_graph_options(invalid),"invalid sample count accepted");
  }
  const std::array<std::string_view,5> extra{"m","d","p","o","4"};
  test_require(test_value(parse_mtp_graph_options(extra)).samples==4,"sample override ignored");
  for (uint32_t active=1;active<=8;++active)
    test_require(test_value(mtp_graph_capacity(active))==(active==1?1u:active<=4?4u:8u),"target row/capacity mapping");
  test_require(!mtp_graph_capacity(0) && !mtp_graph_capacity(9),"invalid active shape accepted");
}

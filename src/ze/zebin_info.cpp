#include "ze/zebin_info.hpp"
#include <charconv>

namespace zero {
uint32_t zebin_grf_count(std::string_view binary, std::string_view kernel) {
  // .ze_info is YAML text, stored as is: a kernel's entry runs from its "- name:" line to the next one.
  constexpr std::string_view entry="\n  - name:", key="grf_count:";
  for (size_t at=binary.find(entry); at!=std::string_view::npos; at=binary.find(entry,at+1)) {
    std::string_view rest=binary.substr(at+entry.size());
    rest=rest.substr(0,rest.find(entry));
    const size_t first=rest.find_first_not_of(' '), end=rest.find('\n');
    if (first==std::string_view::npos || end==std::string_view::npos || rest.substr(first,end-first)!=kernel) continue;
    const size_t found=rest.find(key);
    if (found==std::string_view::npos) return 0;
    const size_t digits=rest.find_first_not_of(' ',found+key.size());
    if (digits==std::string_view::npos) return 0;
    uint32_t count=0;
    const auto parsed=std::from_chars(rest.data()+digits,rest.data()+rest.size(),count);
    return parsed.ec==std::errc{} ? count : 0;
  }
  return 0;
}
}

#include "jinja_template_time.hpp"

#include <algorithm>
#include <cstdio>
#include <ctime>

namespace zero {
namespace {
[[nodiscard]] Result<std::string> format_part(std::string_view part, const std::tm& local,
                                              std::string_view microseconds) {
  // The leading literal distinguishes a successful empty expansion from strftime's
  // buffer-too-small return. Skip it when returning the formatted text.
  std::string format(1, '!');
  for (size_t i = 0; i < part.size(); ++i) {
    if (part[i] != '%' || i + 1 == part.size()) {
      format += part[i];
      continue;
    }
    // Transformers uses datetime.now() without tzinfo. Its timezone fields
    // expand to empty strings even though the calendar fields use local time.
    const char directive = part[++i];
    if (directive == 'f') format += microseconds;
    else if (directive == ':' && part.substr(i + 1).starts_with('z')) ++i;
    else if (directive != 'z' && directive != 'Z') {
      format += '%';
      format += directive;
    }
  }
  std::string output(std::max(size_t{128}, format.size() + 1), '\0');
  for (;;) {
    const size_t written = std::strftime(output.data(), output.size(), format.c_str(), &local);
    if (written) return output.substr(1, written - 1);
    // Like CPython's time.strftime, bound retries for oversized field widths.
    if (output.size() / 256 >= format.size() || output.size() > output.max_size() / 2)
      return failure("strftime_now: formatted time is too large");
    output.resize(output.size() * 2);
  }
}
}

Result<std::string> jinja_strftime_now(std::string_view format) {
  timespec now{};
  std::tm local{};
  if (::clock_gettime(CLOCK_REALTIME, &now) != 0 || !::localtime_r(&now.tv_sec, &local))
    return failure("strftime_now: cannot read local time", ErrorCode::internal);
  char microseconds[7];
  std::snprintf(microseconds, sizeof(microseconds), "%06d", static_cast<int>(now.tv_nsec / 1000));

  // A Jinja string may contain NUL. Format each C string separately while
  // retaining the same timestamp for every directive in this call.
  std::string result;
  for (;;) {
    const auto nul = format.find('\0');
    ZERO_ASSIGN(part, format_part(format.substr(0, nul), local, microseconds));
    result += part;
    if (nul == format.npos) return result;
    result += '\0';
    format.remove_prefix(nul + 1);
  }
}
}

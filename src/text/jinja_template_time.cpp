#include "text/jinja_template_time.hpp"

#include <algorithm>
#include <cstdio>
#include <ctime>

namespace zero {
namespace {
using Clock = std::chrono::system_clock;
thread_local const Clock::time_point* render_instant = nullptr;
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

// All render passes for one application observe the same clock, including masks
// and token provenance. Independent and nested renders have their own snapshot.
JinjaRenderClock::JinjaRenderClock() : instant_(Clock::now()), previous_(render_instant) {
  render_instant = &instant_;
}

JinjaRenderClock::~JinjaRenderClock() { render_instant = previous_; }

Result<std::string> jinja_strftime_now(std::string_view format) {
  const auto now = render_instant ? *render_instant : Clock::now();
  const auto seconds = std::chrono::floor<std::chrono::seconds>(now);
  const auto epoch = Clock::to_time_t(seconds);
  std::tm local{};
#ifdef _WIN32
  if (localtime_s(&local, &epoch) != 0)
#else
  if (!localtime_r(&epoch, &local))
#endif
    return failure("strftime_now: cannot read local time", ErrorCode::internal);
  char microseconds[7];
  const auto fraction = std::chrono::duration_cast<std::chrono::microseconds>(now - seconds).count();
  std::snprintf(microseconds, sizeof(microseconds), "%06d", static_cast<int>(fraction));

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

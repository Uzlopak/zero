#pragma once
#include <charconv>
#include <cstdint>
#include <expected>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <system_error>
#include <utility>

namespace zero {
enum class ErrorCode { invalid_argument, io, unsupported, vulkan, level_zero, validation, internal };
struct Error {
  ErrorCode code;
  std::string message;
  std::optional<int32_t> native_code;
};
template<class T> using Result = std::expected<T, Error>;
using Status = Result<void>;

inline std::unexpected<Error> failure(std::string message,
                                    ErrorCode code = ErrorCode::invalid_argument,
                                    std::optional<int32_t> native_code = {}) {
  return std::unexpected(Error{code,std::move(message),native_code});
}

template<class T> [[nodiscard]] Result<T> parse_number(std::string_view text, std::string_view name) {
  T value{};
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (text.empty() || error!=std::errc{} || end!=text.data()+text.size())
    return failure("invalid "+std::string(name)+": "+std::string(text));
  return value;
}

template<class Range> [[nodiscard]] auto checked_at(Range& range, size_t index)
    -> Result<decltype(std::addressof(range[index]))> {
  if (index>=range.size()) return failure("index outside container bounds");
  return std::addressof(range[index]);
}
}

// Explicit propagation retains normal C++ lifetimes on every failed operation.
// These macros belong only in Status/Result-returning functions.
#define ZERO_CHECK(expression) ZERO_CHECK_IMPL(expression, __COUNTER__)
#define ZERO_CHECK_IMPL(expression, id) ZERO_CHECK_NAMED(expression, id)
#define ZERO_CHECK_NAMED(expression, id) do { \
  auto zero_status_##id=(expression); \
  if (!zero_status_##id) return std::unexpected(std::move(zero_status_##id.error())); \
} while (false)
#define ZERO_ASSIGN(name, expression) \
  auto zero_result_##name=(expression); \
  if (!zero_result_##name) return std::unexpected(std::move(zero_result_##name.error())); \
  auto name=*std::move(zero_result_##name)

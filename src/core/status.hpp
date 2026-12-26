#pragma once
#include <charconv>
#include <cmath>
#include <cstdint>
#include <expected>
#include <optional>
#include <string>
#include <string_view>
#include <system_error>
#include <type_traits>
#include <utility>

namespace zero {
enum class ErrorCode { invalid_argument, io, unsupported, level_zero, validation, internal };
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
  bool valid=!text.empty() && error==std::errc{} && end==text.data()+text.size();
  // from_chars also reads "nan" and "inf", which no setting takes.
  if constexpr (std::is_floating_point_v<T>) valid=valid && std::isfinite(value);
  if (!valid) return failure("invalid "+std::string(name)+": "+std::string(text));
  return value;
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

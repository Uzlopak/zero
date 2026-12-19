#include "serve/session_id.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cerrno>
#include <sys/random.h>

namespace {
enum class RandomRead { normal, interrupted, partial, denied, empty };
RandomRead mode{};
}

extern "C" {
extern decltype(getrandom) __real_getrandom;
ssize_t __wrap_getrandom(void* buffer, size_t count, unsigned flags) {
  if (mode == RandomRead::normal) return __real_getrandom(buffer, count, flags);
  if (mode == RandomRead::empty) return 0;
  if (mode == RandomRead::denied) {
    errno = EACCES;
    return -1;
  }
  if (mode == RandomRead::interrupted) {
    mode = RandomRead::partial;
    errno = EINTR;
    return -1;
  }
  const size_t n = std::min(count, size_t{3});
  std::fill_n(static_cast<uint8_t*>(buffer), n, uint8_t{0xff});
  return static_cast<ssize_t>(n);
}
}

namespace {
using namespace zero;
using namespace zero::serve;

constexpr std::string_view kLower = "98765432-10fe-4dcb-a987-0123456789ab";
constexpr std::string_view kUpper = "98765432-10FE-4DCB-A987-0123456789AB";

void check_absence_and_case() {
  test_require(!test_value(parse_session_id(std::nullopt)).has_value(), "omitting a session ID preserves absence");
  const auto empty = parse_session_id(std::string_view{});
  test_require(!empty && empty.error().code == ErrorCode::invalid_argument, "a supplied empty session ID is invalid");
  test_require(test_value(parse_session_id(kLower)) == kLower, "canonical session ID");
  test_require(test_value(parse_session_id(kUpper)) == kLower, "uppercase session ID normalizes to lowercase");

  for (const char variant : std::string_view("89abAB")) {
    std::string id(kLower);
    id[19] = variant;
    const auto parsed = test_value(parse_session_id(id));
    test_require(parsed && parsed->size() == kLower.size() && std::string_view("89ab").contains((*parsed)[19]), "accepted RFC UUID variant");
  }
}

void check_invalid() {
  const auto reject = [](std::string_view id) {
    const auto result = parse_session_id(id);
    test_require(!result && result.error().code == ErrorCode::invalid_argument, "malformed session ID was accepted");
  };
  reject(kLower.substr(0, kLower.size() - 1));
  reject(std::string(kLower) + "0");
  reject(std::string(kLower) + '\0');
  reject(std::string(kLower) + " ");
  reject(" " + std::string(kLower));
  reject("{" + std::string(kLower) + "}");
  reject("urn:uuid:" + std::string(kLower));
  reject("9876543210fe4dcba9870123456789ab");
  reject("00000000-0000-0000-0000-000000000000");

  for (size_t i = 0; i < kLower.size(); ++i) {
    std::string id(kLower);
    id[i] = id[i] == '-' ? '0' : '-';
    reject(id);
  }

  for (const char version : std::string_view("012356789abcdef")) {
    std::string id(kLower);
    id[14] = version;
    reject(id);
  }
  for (const char variant : std::string_view("01234567cdefCDEF")) {
    std::string id(kLower);
    id[19] = variant;
    reject(id);
  }

  for (const char character : {'g', 'Z', '\t', '\n', '\0', static_cast<char>(0xff)}) {
    std::string id(kLower);
    id[25] = character;
    reject(id);
  }
}

void check_generated() {
  const auto id = test_value(generate_session_id());
  test_require(id.size() == 36, "generated UUID has 36 ASCII bytes");
  for (size_t i = 0; i < id.size(); ++i) {
    const bool separator = i == 8 || i == 13 || i == 18 || i == 23;
    test_require(separator ? id[i] == '-' : std::string_view("0123456789abcdef").contains(id[i]),
                 "generated lowercase hexadecimal groups and separators");
  }
  test_require(id[14] == '4', "generated UUID version mask");
  test_require(std::string_view("89ab").contains(id[19]), "generated RFC variant mask");
  test_require(test_value(parse_session_id(id)) == id, "generated ID round trips as canonical");
  mode = RandomRead::interrupted;
  test_require(test_value(generate_session_id()) == "ffffffff-ffff-4fff-bfff-ffffffffffff",
               "retry interrupted and short reads before applying the UUID masks");
  mode = RandomRead::denied;
  const auto error = generate_session_id();
  test_require(!error && error.error().code == ErrorCode::io && error.error().native_code == EACCES,
               "propagate random source failure");
  mode = RandomRead::empty;
  test_require(!generate_session_id(), "zero-length read must stop generation");
}
}

int main() {
  check_absence_and_case();
  check_invalid();
  check_generated();
}

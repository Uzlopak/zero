#pragma once
#include "core/status.hpp"

namespace zero {
class SafeTensorsFile;
namespace asr {
// Compare the checkpoint's two vocabulary matrices before sharing storage.
[[nodiscard]] Result<bool> vocabulary_payloads_equal(const SafeTensorsFile& file);
}
}

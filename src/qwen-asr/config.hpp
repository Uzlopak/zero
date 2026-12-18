#pragma once
#include "core/status.hpp"

namespace zero {
class SafeTensorsFile;
namespace asr {
[[nodiscard]] Status validate_config(std::string_view model, std::string_view generation,
                                     std::string_view preprocessor);
[[nodiscard]] Status validate_weights(const SafeTensorsFile& file);
[[nodiscard]] Result<uint32_t> encoder_rows(uint32_t mel_frames);
}
}

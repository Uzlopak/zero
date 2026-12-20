#pragma once
#include "qwen-asr/stream_features.hpp"
#include "qwen-asr/stream_pcm.hpp"

namespace zero::asr {
// Audio continuity survives decoder KV replacement. A stream cut resets both.
struct StreamFrontend {
  StreamPcm pcm;
  StreamFeatures features;
};
} // namespace zero::asr

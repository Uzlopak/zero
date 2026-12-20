#pragma once
#include "core/status.hpp"
namespace zero::asr {
// Optional independent-reference harness; check_only performs no timing loops.
[[nodiscard]] Status run_resample_features_harness(int argc,char** argv,bool check_only);
}

#pragma once

namespace zero {
// megakernel_bench --bench-mtp: draft and verify rounds of the DSpark speculator
// through the production runner, with per-kernel GPU time. Exit 2 reports
// invalid options.
int run_mtp_bench_cli(int argc, char** argv);
}

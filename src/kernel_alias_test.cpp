#include "kernel_alias.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "startup_trace.hpp"
#include "vk_buffer_arena.hpp"

#include <algorithm>
#include <array>
#include <iostream>

namespace zero {
namespace {
using Plan = std::unordered_map<uint32_t, uint32_t>;
using Graph = std::vector<std::vector<AliasUse>>;

void check_planner() {
  // A chain: buffer 3 may take buffer 1's memory, since its last reader is the
  // dispatch before; buffer 2 may not, as that dispatch still reads 1.
  const Graph chain{{{1, true}}, {{1, false}, {2, true}}, {{2, false}, {3, true}}, {{3, false}, {4, true}}};
  const std::unordered_map<uint32_t, uint64_t> same{{1, 64}, {2, 64}, {3, 64}, {4, 64}};
  const auto shared = plan_aliases(chain, same);
  test_require(shared == Plan{{1, 1}, {2, 2}, {3, 1}, {4, 2}}, "chain reuse");
  // Two independent branches run at the same depth: sharing across them would
  // serialize them.
  const Graph branches{{{1, true}}, {{2, true}}, {{1, false}, {3, true}}, {{2, false}, {4, true}}};
  test_require(plan_aliases(branches, same) == Plan{{1, 1}, {2, 2}, {3, 3}, {4, 4}}, "parallel branches");
  // A read before any write keeps its own memory, and nothing takes it.
  const Graph input{{{1, false}, {2, true}}, {{2, false}, {3, true}}, {{3, false}, {4, true}}};
  const auto kept = plan_aliases(input, same);
  test_require(!kept.contains(1) && kept.at(4) == 2, "external input");
  // Memory must be large enough; non-candidates are never listed.
  const Graph sizes{{{1, true}}, {{1, false}, {2, true}}, {{2, false}, {3, true}}, {{3, false}, {9, true}}};
  const auto sized = plan_aliases(sizes, {{1, 32}, {2, 64}, {3, 64}});
  test_require(sized == Plan{{1, 1}, {2, 2}, {3, 3}}, "size fit");
  const auto compact = plan_aliases(sizes, {{1, 32}, {2, 64}, {3, 64}}, true);
  test_require(compact==Plan{{1,3},{2,2},{3,3}}, "disjoint smaller buffer must be able to borrow a later owner");
  test_require(plan_aliases(branches,same,true)==Plan{{1,1},{2,2},{3,3},{4,4}},
               "capacity planning must preserve independent branches");
  // A late reader extends a lifetime past its neighbours.
  const Graph late{{{1, true}}, {{1, false}, {2, true}}, {{2, false}, {3, true}},
                   {{3, false}, {4, true}}, {{1, false}, {4, false}, {5, true}}};
  const auto extended = plan_aliases(late, {{1, 8}, {2, 8}, {3, 8}, {4, 8}, {5, 8}});
  test_require(extended.at(3) == 3 && extended.at(4) == 2 && extended.at(5) == 3, "late reader");
  // A buffer bound twice by one dispatch, one of them a write, counts as written.
  const Graph placeholder{{{1, false}, {1, true}}, {{1, false}, {2, true}}, {{2, false}, {3, true}}};
  test_require(plan_aliases(placeholder, same).at(3) == 1, "placeholder binding");
}

// t1 = a + b, t2 = t1 + b, t3 = t2 + b, t4 = t3 + b, out = t4 + t1: the shared
// buffers must leave the results untouched.
void check_batch(VkDeviceContext& ctx, bool deferred, bool compact = false) {
  constexpr uint32_t width = 4096;
  std::vector<float> a(width), b(width);
  for (uint32_t i = 0; i < width; ++i) {
    a[i] = float(i % 97) * 0.25f;
    b[i] = float(i % 13) - 6.0f;
  }
  auto input = test_value(kernel_upload<float>(ctx, a));
  auto step = test_value(kernel_upload<float>(ctx, b));
  auto params = test_value(kernel_upload<float>(ctx, std::array{1e-6f, 0.0f, 1.0f, 0.0f}));
  BufferArena arena(ctx, width*4, width*4);
  BufferArena::Scope active(arena);
  StartupTrace allocations;
  const auto allocation_count = [&] {
    uint64_t count=0;
    for (const auto& event:allocations.entries()) count+=event.metrics.allocations;
    return count;
  };
  std::vector<Buffer> temporaries;
  for (int i = 0; i < 4; ++i) {
    const auto bytes=(compact && i==3 ? width+16 : width)*sizeof(float);
    temporaries.push_back(test_value(deferred ? Buffer::deferred(ctx,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)
                                             : kernel_buffer(ctx,bytes)));
  }
  if (deferred) test_require(allocation_count()==0,"deferred buffers allocated backing memory before planning");
  auto output = test_value(kernel_buffer(ctx, width * 4));
  auto batch = test_value(KernelBatch::create(ctx));
  const auto add = [&](const Buffer& x, const Buffer& y, const Buffer& out) {
    test_ok(batch.add("residual", "block_ops", {1, width, 1, 1, 6}, {(width + 127) / 128, 1, 1},
                      {{0, x}, {1, y}, {2, params}, {3, out, true}}));
  };
  const Buffer* previous = &input;
  for (const auto& t : temporaries) {
    add(*previous, step, t);
    previous = &t;
  }
  add(temporaries[3], temporaries[0], output);
  std::vector<Buffer*> transient;
  for (auto& t : temporaries) transient.push_back(&t);
  const auto summary = test_value(batch.alias_transient(transient,compact));
  // t1 lives to the end. t2 and t4 can share the larger of their buffers.
  test_require(summary.buffers == 4 && summary.slots == 3, "expected one shared buffer, got " +
               std::to_string(summary.slots) + " slots");
  const auto discarded=compact?1u:3u;
  test_require(!temporaries[discarded].handle() && !temporaries[discarded].mapped() && !temporaries[discarded].size(),
               "shared-away allocation must be released before recording");
  test_require(summary.released_bytes == width * sizeof(float), "released byte accounting");
  const auto before=allocation_count();
  for (auto& temporary:temporaries)
    if (temporary.handle()) test_ok(temporary.materialize());
  if (deferred) test_require(allocation_count()-before==3,"discarded transient allocated backing memory");
  for (size_t i = 0; i < temporaries.size(); ++i)
    if(i!=discarded) test_require(temporaries[i].handle() && temporaries[i].mapped(), "live allocation released");
  test_ok(batch.prepare());
  test_require(!batch.alias_transient(transient), "aliasing a sealed batch");
  for (int round = 0; round < 2; ++round) {
    a[0] = float(round + 11);
    input.data<float>()[0] = a[0];
    test_ok(batch.run());
    for (uint32_t i = 0; i < width; ++i)
      test_require(output.data<float>()[i] == a[i] + 4 * b[i] + a[i] + b[i], "aliased result differs");
  }
  const auto& graph = *test_value(batch.recorded_graph());
  test_require(graph.released_transient_bytes == summary.released_bytes, "graph released byte accounting");
  if (compact)
    test_require(graph.dispatches[1].buffers.back().bytes==width*4 &&
        graph.dispatches[3].buffers.back().bytes==(width+16)*4,"aliased descriptors must retain their own range");
  test_require(graph.dispatches[3].buffers.back().buffer == graph.dispatches[1].buffers.back().buffer,
               "the recorded graph should show the shared buffer");
}
}

bool run_kernel_alias_tests() {
  check_planner();
  auto ctx = test_value(VkDeviceContext::create(false));
  check_batch(ctx,false);
  check_batch(ctx,true);
  check_batch(ctx,true,true);
  std::cout << "PASS kernel_alias planner and rebinding\n";
  return true;
}
}

#include "bench/agent_replay.hpp"
#include "serve/fake.hpp"
#include "core/test_support.hpp"
#include "serve/slot_control.hpp"
#include <unistd.h>
using namespace zero;
using namespace zero::agent;
int main() {
  auto trace=test_value(parse_trace(test_value(fixture("opencode",16,1))));
  trace[0].cancel_after=1;
  for(auto& step:trace) {step.arrival_ms=0;step.delay_ms=0;}
  Replay engine(serve::fake_engine(4096,2),true);
  test_require(engine.slots() && engine.slots()->size()==2,"control uses the chat sessions");
  {
    Replay live(serve::fake_engine(4096,1),true);
    auto turn=trace[0];
    turn.limit=1;
    for (const bool cancel:{false,true}) {
      turn.cancel_after=cancel?1:0;
      Row row;
      test_ok(live.request(turn,row,0,true));
      auto lease=live.slots()->control(0);
      test_require(lease && !row.input.empty(),"chat releases the execution slot");
      auto& session=lease->session();
      const auto matched=session.prefix_match(row.input);
      test_require(matched==row.input.size() && session.continues(turn.session,matched,matched+1)==!cancel,
                   "only a delivered turn retains the chat UUID on its consumed prefix");
      test_require(!live.slots()->slots_json().contains(turn.session),"slot status keeps conversation IDs private");
    }
  }
  test_require(!engine.clear_slots(),"API erase requires an explicit slot directory");
  char scratch[]="/tmp/zero-replay-XXXXXX";
  test_require(mkdtemp(scratch)!=nullptr,"temporary control directory");
  {
    serve::ApiOptions options;options.api_key="fixture";
    options.slot_directory=test_value(serve::SlotDirectory::create(scratch));
    Replay controlled(serve::fake_engine(4096,2),true,std::move(options));
    test_ok(controlled.clear_slots());
    test_require(test_value(controlled.run(trace,true,true))[0].cancelled,"authenticated API replay");
  }
  test_require(rmdir(scratch)==0,"empty control directory");
  auto ordinary=trace;ordinary[0].cancel_after=0;
  const auto timed=test_value(engine.run(ordinary,true,false));
  test_require(timed.size()==4 && timed.back().result.completion_tokens && timed.back().slot==SIZE_MAX,"diagnostics disabled");
  auto rows=test_value(engine.run(trace,true,true));
  test_require(rows.back().heap_bytes>0,"diagnostic heap sample after request");
  test_require(timed.back().heap_bytes==0,"no allocator inspection during timing");
  test_require(rows.size()==4 && rows[0].cancelled && rows[0].ids.size()==1,"API cancellation");
  for(size_t i=1;i<rows.size();++i) {
    test_require(rows[i].arrival>=rows[i-1].end && rows[i].acquired>=rows[i].ready &&
        rows[i].end>=rows[i].acquired && rows[i].slot<2,"release before dependent request");
  }
  auto tokens=test_value(parse_trace(test_value(fixture("fork",16,2))));
  for(auto& t:tokens) for(auto& token:t.tokens) token%=250;
  for(auto& t:tokens) t.tokens.back()=257;  // End the prompt with the echo model’s answer marker.
  Replay direct(serve::fake_engine(128,2),false);
  auto fork=test_value(direct.run(tokens,false,true));
  test_ok(direct.restart_slots());
  test_require(!engine.restart_slots(),"paired token benchmark cannot reset API sessions");
  test_ok(direct.clear_slots());
  test_require(fork[1].arrival>=fork[0].end && fork[2].arrival>=fork[0].end,"fixed dependencies");
  Rows paired(2);
  test_ok(direct.verify_pair(tokens,paired));
  test_require(!paired[0].ids.empty() && !paired[1].ids.empty() && paired[0].slot!=paired[1].slot && paired[0].result.prompt_tokens==tokens[0].tokens.size() &&
               paired[1].result.prompt_tokens==tokens[1].tokens.size() &&
               paired[0].ids==fork[0].ids && paired[1].ids==fork[1].ids,
               "concurrent verification admits both slots but serializes output");
  test_ok(direct.clear_slots());
  test_require(!direct.run(tokens,false,false,true),"controlled fork requires one simultaneous wave");
  auto wave=tokens;
  for(auto& step:wave) {step.after.reset();step.parent.reset();step.arrival_ms=0;}
  test_require(!direct.run(wave,false,false,true),"controlled fork requires a slot per request");
  wave.resize(2);
  const auto simultaneous=test_value(direct.run(wave,false,false,true));
  test_require(simultaneous[0].ids==fork[0].ids && simultaneous[1].ids==fork[1].ids,
               "synchronized admission preserves each response");
  test_ok(direct.clear_slots());
  tokens[0].tokens.resize(128);
  test_require(!direct.run(tokens,false,true),"context overflow must fail");
  tokens[0].reject=true;
  test_require(test_value(direct.run(tokens,false,true))[0].rejected,"expected overflow");
}

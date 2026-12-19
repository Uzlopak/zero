#include "bench/agent_replay.hpp"
#include "bench/agent_memory.hpp"
#include <malloc.h>
#include <latch>
#include <thread>

namespace zero::agent {
using namespace serve;
Replay::Replay(ServeEngine engine,bool chat,ApiOptions options):context_(engine.context),vocab_(engine.vocabulary) {
  if(!options.api_key.empty()) auth_="Bearer "+options.api_key;
  if(chat) api_=std::make_unique<ServeApi>(std::move(engine),std::move(options));
  else {
    engine_=std::make_unique<ServeEngine>(std::move(engine));
    slots_=std::make_unique<SequenceSlots>(*engine_->model,engine_->sequences,context_,
        engine_->is_stop,engine_->cache,engine_->message_starts,0,options.routing,options.resume_timing);
  }
}
Status Replay::request(const Turn& t,Row& row,size_t id,bool diagnostics,SequenceSlots::Lease* admitted) {
  if(bool(api_)!=!t.messages.empty()) return failure("wrong replay transport");
  SessionTrace::Scope scope(diagnostics?&row:nullptr);
  Time last{};
  const auto emit=[&](int32_t token)->Result<bool> {
    const auto now=Clock::now();
    if(row.ids.empty()) row.first=now;
    else if(diagnostics) row.intervals.push_back(ms(last,now));
    last=now;
    row.ids.push_back(token);
    if(inspect) ZERO_CHECK(inspect(row.slot,token));
    row.cancelled=t.cancel_after && row.ids.size()>=t.cancel_after;
    return !row.cancelled;
  };
  if(api_) {
    if(diagnostics) row.observe=emit;
    const auto status=api_request(t,row,diagnostics);
    row.observe={};
    return status;
  }
  if(t.tokens.size()>=context_) {
    if(!t.reject) return failure("prompt reaches or exceeds context");
    row.rejected=true;row.finish="rejected";return {};
  }
  if(t.reject) return failure("expected an over-context request");
  if(t.limit>context_-t.tokens.size()) return failure("output budget does not fit context");
  for(auto token:t.tokens) if(token>=vocab_) return failure("token outside model vocabulary");
  std::optional<SequenceSlots::Lease> local;
  if (!admitted) {
    row.ready=Clock::now();
    ZERO_ASSIGN(lease,slots_->acquire(t.tokens,std::to_string(id),[](size_t){},nullptr,t.session));
    local.emplace(std::move(lease));
    admitted=&*local;
  }
  auto& lease=*admitted;
  if(!diagnostics) row.acquired=Clock::now();
  SamplingParams params;
  params.temperature=t.temperature;params.seed=t.seed;params.max_tokens=t.limit;
  ZERO_ASSIGN(g,lease.session().run(t.tokens,params,emit,{},[&](const Generation& progress,uint32_t at) {
    lease.progress(progress,at);return true;
  }));
  if (!row.cancelled) ZERO_CHECK(lease.session().complete_turn(t.session,g));
  row.result=g;
  row.finish=row.cancelled?"cancelled":g.finish==Finish::length?"length":"stop";
  return {};
}
// Only admission overlaps. GPU generation and the shared logit readback
// remain serial, including when a follower wakes before first selection.
Status Replay::verify_pair(const Trace& trace,Rows& saved) {
  if (!slots_ || slots_->size()<2 || trace.size()<2 || saved.size()<2)
    return failure("prefix verification needs two slots and two token requests");
  std::optional<SequenceSlots::Lease> producer,follower;
  saved[0].arrival=saved[1].arrival=Clock::now();
  {
    SessionTrace::Scope scope(&saved[0]);
    ZERO_ASSIGN(first,slots_->acquire(trace[0].tokens,"0",[](size_t){},nullptr,trace[0].session));
    producer.emplace(std::move(first));
  }
  Status joined;
  std::latch ready(1);
  std::jthread worker([&]{
    SessionTrace::Scope scope(&saved[1]);
    bool queued=false;
    auto next=slots_->acquire(trace[1].tokens,"1",[&](size_t){queued=true;ready.count_down();},nullptr,trace[1].session);
    if (next) follower.emplace(std::move(*next));
    else joined=std::unexpected(next.error());
    if (!queued) ready.count_down();
  });
  ready.wait();
  auto result=request(trace[0],saved[0],0,true,&*producer);
  saved[0].end=Clock::now();
  producer.reset();
  worker.join();
  ZERO_CHECK(joined);
  ZERO_CHECK(result);
  ZERO_CHECK(request(trace[1],saved[1],1,true,&*follower));
  saved[1].end=Clock::now();
  return {};
}
Result<Rows> Replay::run(const Trace& trace,bool closed,bool diagnostics,bool rendezvous) {
  if(trace.empty() || trace.size()>128) return failure("invalid trace size");
  if (rendezvous && (!slots_ || trace.size()<2 || trace.size()>slots_->size() || diagnostics || closed))
    return failure("controlled admission requires a single timed token wave");
  Rows rows(trace.size());
  for(size_t i=0;i<trace.size();++i) {
    const auto& t=trace[i];
    if (rendezvous && (t.after || t.parent || t.arrival_ms || t.reject || !t.messages.empty()))
      return failure("controlled admission requires concurrent token requests");
    if((t.after && *t.after>=i) || (t.parent && *t.parent>=i)) return failure("invalid dependency");
    if(api_ && t.cancel_after && !diagnostics) return failure("chat cancellation requires diagnostics");
  }
  std::mutex mutex;
  std::condition_variable done;
  std::latch ready(std::ptrdiff_t(trace.size())),start(1);
  std::latch producer(1),followers(std::ptrdiff_t(trace.size()-1));
  std::vector<std::jthread> workers;
  for(size_t i=0;i<trace.size();++i) workers.emplace_back([&,i] {
    auto& row=rows[i];
    const auto& t=trace[i];
    ready.count_down();
    start.wait();
    auto when=epoch+std::chrono::milliseconds(t.arrival_ms);
    {
      std::unique_lock lock(mutex);
      auto completion=[&](size_t index) {
        done.wait(lock,[&]{return rows[index].end!=Time{};});
        return rows[index].end;
      };
      // Fixed arrivals honor explicit barriers. Closed-loop parents replace the scripted offset.
      if(closed && t.parent) when=completion(*t.parent)+std::chrono::milliseconds(t.delay_ms);
      if(t.after) when=std::max(when,completion(*t.after)+
          std::chrono::milliseconds(closed && !t.parent?t.delay_ms:0));
    }
    std::this_thread::sleep_until(when);
    row.arrival=Clock::now();
    if (rendezvous) {
      // Register all followers before the producer can issue its first
      // feed. A follower can acquire immediately or join the wait queue.
      row.ready=Clock::now();
      if (i) producer.wait();
      bool queued=false;
      auto lease=slots_->acquire(t.tokens,std::to_string(i),[&](size_t) {
        if (i && !queued) followers.count_down();
        queued=true;
      },nullptr,t.session);
      if (!i) {producer.count_down();followers.wait();}
      else if (!queued) followers.count_down();
      row.status=lease?request(t,row,i,false,&*lease):Status(std::unexpected(lease.error()));
    } else row.status=request(t,row,i,diagnostics);
    if(diagnostics) {
      // These are process-wide samples. The detached disk payload also lives on the heap.
      const auto heap=mallinfo2();
      row.heap_bytes=heap.uordblks+heap.hblkhd;
      const auto allocations=ledger().snapshot();
      row.allocation_bytes=allocations.host+allocations.device;
      row.maps=allocations.maps;
    }
    {
      std::lock_guard lock(mutex);
      row.end=Clock::now();
    }
    done.notify_all();
  });
  ready.wait();epoch=Clock::now();start.count_down();
  workers.clear();
  for(size_t i=0;i<rows.size();++i) if(!rows[i].status)
    return failure("turn "+std::to_string(i)+": "+rows[i].status.error().message);
  return rows;
}

// The paired token harness uses the default scheduler. Start with fresh
// sessions and admission order after the previous wave's workers joined.
Status Replay::restart_slots() {
  if (!engine_) return failure("fresh slots require direct token replay");
  ZERO_CHECK(clear_slots());
  slots_.reset();
  slots_=std::make_unique<serve::SequenceSlots>(*engine_->model,engine_->sequences,context_,
      engine_->is_stop,engine_->cache,engine_->message_starts);
  return {};
}
}

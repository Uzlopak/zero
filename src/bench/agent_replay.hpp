#pragma once
#include "bench/agent_trace.hpp"
#include "serve/api.hpp"
#include "serve/session_trace.hpp"

namespace zero::agent {
using Clock=CacheTrace::Clock;
using Time=Clock::time_point;
inline double ms(Time a,Time b) {return std::chrono::duration<double,std::milli>(b-a).count();}
struct Row:serve::SessionTrace {
  Time arrival{},first{},end{};
  std::vector<int32_t> ids;
  std::vector<double> intervals;
  bool cancelled=false,rejected=false;
  uint64_t heap_bytes=0,allocation_bytes=0,maps=0;
  std::string finish;
  Status status;
};
using Rows=std::vector<Row>;
class Replay {
 public:
  Replay(serve::ServeEngine engine,bool chat,serve::ApiOptions options={});
  [[nodiscard]] Status clear_slots();
  [[nodiscard]] Status restart_slots();
  [[nodiscard]] Result<Rows> run(const Trace&,bool closed,bool diagnostics,bool rendezvous=false);
  [[nodiscard]] Status request(const Turn&,Row&,size_t id,bool diagnostics,
                               serve::SequenceSlots::Lease* admitted=nullptr);
  [[nodiscard]] Status verify_pair(const Trace&,Rows&);
  [[nodiscard]] Status api_request(const Turn&,Row&,bool diagnostics);
  serve::SequenceSlots* slots() {return api_?&api_->slots_:slots_.get();}
  Time epoch{};
  std::function<Status(size_t,int32_t)> inspect;
 private:
  uint32_t context_,vocab_;
  std::string auth_;
  std::unique_ptr<serve::ServeEngine> engine_;
  std::unique_ptr<serve::SequenceSlots> slots_;
  std::unique_ptr<serve::ServeApi> api_;
};
[[nodiscard]] Status report(const Trace&,const Rows&,Time,bool diagnostics);
}

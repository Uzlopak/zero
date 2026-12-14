#include "model/engram_reader.hpp"
#include "model/engram.hpp"

#include <condition_variable>
#include <mutex>
#include <pthread.h>

namespace zero {
struct Qwen4EngramReader::State {
  explicit State(const Qwen4Engram& from):table(from){}
  const Qwen4Engram& table;
  std::mutex mutex;
  std::condition_variable changed;
  pthread_t thread{};
  bool live=false,stop=false,busy=false,pending=false,ready=false;
  std::span<const uint32_t> rows;
  std::span<uint8_t> out;
  Status result;
  static void* run(void* data) {
    auto& s=*static_cast<State*>(data);
    std::unique_lock lock(s.mutex);
    for(;;) {
      s.changed.wait(lock,[&]{return s.pending || s.stop;});
      if(!s.pending && s.stop)return nullptr;
      s.pending=false;
      lock.unlock();
      Status read=s.table.read(s.rows,s.out);
      lock.lock();
      s.result=std::move(read);
      s.ready=true;
      s.changed.notify_all();
    }
  }
  ~State() {
    if(!live)return;
    {std::lock_guard lock(mutex);stop=true;}
    changed.notify_all();
    // A queued request is drained before the borrowed spans or table can go away.
    (void)pthread_join(thread,nullptr);
  }
};
Qwen4EngramReader::Qwen4EngramReader()=default;
Qwen4EngramReader::~Qwen4EngramReader()=default;
Result<std::unique_ptr<Qwen4EngramReader>> Qwen4EngramReader::create(const Qwen4Engram& table) {
  auto reader=std::unique_ptr<Qwen4EngramReader>(new Qwen4EngramReader);
  reader->state_=std::make_unique<State>(table);
  const int error=pthread_create(&reader->state_->thread,nullptr,State::run,reader->state_.get());
  if(error)return failure("cannot start engram reader: "+std::to_string(error),ErrorCode::io);
  reader->state_->live=true;
  return reader;
}
Status Qwen4EngramReader::start(std::span<const uint32_t> rows,std::span<uint8_t> out) {
  std::lock_guard lock(state_->mutex);
  if(state_->busy)return failure("engram read already pending");
  state_->rows=rows;state_->out=out;
  state_->busy=true;state_->pending=true;state_->ready=false;
  state_->changed.notify_all();
  return {};
}
Status Qwen4EngramReader::finish() {
  std::unique_lock lock(state_->mutex);
  if(!state_->busy)return failure("no engram read pending");
  state_->changed.wait(lock,[&]{return state_->ready;});
  state_->busy=false;
  return std::move(state_->result);
}
}

#include "staging_read.hpp"
#include "gguf.hpp"
#include <pthread.h>

namespace zero {
struct StagingRead::Impl {
  pthread_mutex_t mutex{};
  pthread_cond_t available{},completed{};
  pthread_t thread{};
  bool mutex_ready=false,available_ready=false,completed_ready=false,thread_ready=false;
  bool pending=false,stopping=false;
  const GgufFile* file=nullptr;
  uint64_t offset=0;
  std::span<uint8_t> destination;
  Status result;
  [[nodiscard]] Status initialize() {
    int error=pthread_mutex_init(&mutex,nullptr);
    if (error) return failure("pread mutex init failed: "+std::to_string(error),ErrorCode::internal);
    mutex_ready=true;
    error=pthread_cond_init(&available,nullptr);
    if (error) return failure("pread condition init failed: "+std::to_string(error),ErrorCode::internal);
    available_ready=true;
    error=pthread_cond_init(&completed,nullptr);
    if (error) return failure("pread completion init failed: "+std::to_string(error),ErrorCode::internal);
    completed_ready=true;
    thread_ready=pthread_create(&thread,nullptr,run,this)==0;
    return {};
  }
  static void* run(void* argument) {
    auto& p=*static_cast<Impl*>(argument);
    pthread_mutex_lock(&p.mutex);
    for (;;) {
      while (!p.pending && !p.stopping) pthread_cond_wait(&p.available,&p.mutex);
      if (p.stopping) break;
      const auto* file=p.file; const auto offset=p.offset; const auto destination=p.destination;
      pthread_mutex_unlock(&p.mutex);
      auto status=file->read_into(offset,destination);
      pthread_mutex_lock(&p.mutex);
      p.result=std::move(status); p.pending=false;
      pthread_cond_signal(&p.completed);
    }
    pthread_mutex_unlock(&p.mutex);
    return nullptr;
  }
  void retire() {
    if (!mutex_ready || !completed_ready) return;
    pthread_mutex_lock(&mutex);
    while (pending) pthread_cond_wait(&completed,&mutex);
    pthread_mutex_unlock(&mutex);
  }
  ~Impl() {
    retire();
    if (thread_ready) {
      pthread_mutex_lock(&mutex); stopping=true; pthread_cond_signal(&available); pthread_mutex_unlock(&mutex);
      pthread_join(thread,nullptr);
    }
    if (completed_ready) pthread_cond_destroy(&completed);
    if (available_ready) pthread_cond_destroy(&available);
    if (mutex_ready) pthread_mutex_destroy(&mutex);
  }
};
StagingRead::StagingRead(std::unique_ptr<Impl> p):impl_(std::move(p)) {}
StagingRead::~StagingRead()=default;
Result<std::unique_ptr<StagingRead>> StagingRead::create() {
  auto p=std::make_unique<Impl>(); ZERO_CHECK(p->initialize());
  return std::unique_ptr<StagingRead>(new StagingRead(std::move(p)));
}
Status StagingRead::start(const GgufFile& file,uint64_t offset,std::span<uint8_t> destination) {
  if (offset>file.mapped_size() || destination.size()>file.mapped_size()-offset)
    return failure("staging pread outside file");
  auto& p=*impl_;
  pthread_mutex_lock(&p.mutex);
  if (p.pending) { pthread_mutex_unlock(&p.mutex); return failure("staging pread already pending"); }
  p.result={}; p.file=&file; p.offset=offset; p.destination=destination;
  if (p.thread_ready) { p.pending=true; pthread_cond_signal(&p.available); }
  else p.result=file.read_into(offset,destination);
  pthread_mutex_unlock(&p.mutex);
  return {};
}
Status StagingRead::wait() { impl_->retire(); return impl_->result; }
}

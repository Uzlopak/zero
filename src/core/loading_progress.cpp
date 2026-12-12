#include "core/loading_progress.hpp"
#include <algorithm>

namespace zero {
uint32_t LoadingUpdate::percent() const {
  // Reserve the final 5% for state/pipeline/graph setup. Repacking the last
  // tensor must not announce readiness while initialization can still fail.
  return ready?100u:total?uint32_t(95.0L*std::min(completed,total)/total):0u;
}
thread_local LoadingProgress* LoadingProgress::current_=nullptr;
LoadingProgress::LoadingProgress(Sink sink):previous_(current_),sink_(std::move(sink)) { current_=this; }
LoadingProgress::~LoadingProgress() { current_=previous_; }
void LoadingProgress::emit() { if (sink_) sink_(state_); }
void LoadingProgress::begin(uint64_t bytes) {
  if (!current_) return;
  current_->state_={0,bytes,"Loading weights",false}; current_->emit();
}
void LoadingProgress::advance(uint64_t bytes) {
  if (!current_ || current_->state_.ready) return;
  auto& s=current_->state_;
  s.completed+=std::min(bytes,s.total-s.completed); current_->emit();
}
void LoadingProgress::stage(std::string_view phase) {
  if (!current_ || current_->state_.ready) return;
  current_->state_.phase=phase; current_->emit();
}
void LoadingProgress::ready() {
  if (!current_) return;
  auto& s=current_->state_;
  s.completed=s.total; s.phase="Ready"; s.ready=true; current_->emit();
}
LoadingBar::LoadingBar(std::ostream& output,bool terminal):output_(output) {
  if (terminal) {
    observer_.emplace([this](const LoadingUpdate& update){render(update);});
    output_<<"Opening model...\n"<<std::flush;
  }
}
LoadingBar::~LoadingBar() {
  if (drawn_ && !finished_) {
    output_<<"\rLoading stopped"<<std::string(width_>15?width_-15:0,' ')<<'\n'<<std::flush;
  }
}
void LoadingBar::render(const LoadingUpdate& update) {
  const auto now=std::chrono::steady_clock::now();
  if (drawn_ && !update.ready && phase_==update.phase && now-last_<std::chrono::milliseconds(80)) return;
  constexpr size_t columns=24;
  const auto percent=update.percent();
  const size_t filled=percent*columns/100;
  const std::string line="Loading model ["+std::string(filled,'#')+std::string(columns-filled,'-')+
      "] "+std::to_string(percent)+"% "+update.phase;
  output_<<'\r'<<line<<std::string(width_>line.size()?width_-line.size():0,' ');
  if (update.ready) { output_<<'\n'; finished_=true; }
  output_<<std::flush;
  width_=line.size(); last_=now; phase_=update.phase; drawn_=true;
}
}

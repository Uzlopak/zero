#include "serve/dashboard.hpp"
#include "serve/overview_keys.hpp"
#include "serve/overview_stats.hpp"

#include <mutex>
#include <streambuf>

namespace zero::serve {
namespace {
constexpr size_t sample_limit = 900, log_limit = 1000;  // 15 minutes at one sample a second
// Report every movement and button, in the SGR form.
constexpr std::string_view mouse_on = "\x1b[?1003h\x1b[?1006h", mouse_off = "\x1b[?1003l\x1b[?1006l";
}

// Holds what the panel is drawn from, so a key or a log line can redraw it at once.
class Dashboard::Screen : public std::streambuf {
 public:
  Screen(std::streambuf& out, std::function<View()> size) : out_(out), size_(std::move(size)) {
    view_.mouse = size_().keys;
    put("\x1b[?1049h\x1b[H\x1b[2J" + std::string(view_.mouse ? mouse_on : ""));
  }
  // Back to the ordinary screen, with everything that was logged.
  void close() {
    const std::lock_guard lock(mutex_);
    std::string text = std::string(mouse_off) + "\x1b[?1049l";
    for (const auto& line : history_.log) text += line + '\n';
    put(text + pending_);
  }
  void sample(Overview sample, double seconds, double uptime) {
    const std::lock_guard lock(mutex_);
    history_.samples.push_back(take_sample(sample, now_ ? &*now_ : nullptr, seconds, uptime));
    if (history_.samples.size() > sample_limit) history_.samples.pop_front();
    now_ = std::move(sample);
    uptime_ = uptime;
    draw();
  }
  Tab tab() {
    const std::lock_guard lock(mutex_);
    return view_.tab;
  }
  std::optional<CacheAction> take_action() {
    const std::lock_guard lock(mutex_);
    if (view_.action.kind == CacheAction::Kind::none) return {};
    return std::exchange(view_.action, {});
  }
  void answer(std::string View::*field, std::string text) {
    const std::lock_guard lock(mutex_);
    view_.*field = std::move(text);
    draw();
  }
  void input(std::string_view bytes) {
    const std::lock_guard lock(mutex_);
    input_ += bytes;
    const bool mouse = view_.mouse;
    if (!now_ || !apply_keys(view_, input_, *now_, history_, spots_)) return;
    if (view_.mouse != mouse) put(std::string(view_.mouse ? mouse_on : mouse_off));
    draw();
  }

 protected:
  std::streamsize xsputn(const char* data, std::streamsize size) override {
    const std::lock_guard lock(mutex_);
    bool whole = false;
    for (const char c : std::string_view(data, size_t(size))) {
      if (c == '\n') {
        history_.log.push_back(std::move(pending_));
        pending_.clear();
        if (history_.log.size() > log_limit) history_.log.pop_front();
        returned_ = false;
        whole = true;
      } else if (c == '\r') returned_ = true;  // a progress line: what follows replaces it
      else {
        if (returned_) pending_.clear();
        returned_ = false;
        pending_ += c;
      }
    }
    if (whole) draw();
    return size;
  }
  int_type overflow(int_type c) override {
    if (!traits_type::eq_int_type(c, traits_type::eof())) {
      const char value = traits_type::to_char_type(c);
      xsputn(&value, 1);
    }
    return traits_type::not_eof(c);
  }

 private:
  // Writes every cell over what is there, so nothing flickers; the terminal holds the frame back until it
  // is whole. No newline after the last row, which would scroll, and no erase, which would take its corner.
  void draw() {
    if (!now_) return;
    const auto size = size_();
    view_.width = size.width;
    view_.height = size.height;
    view_.color = size.color;
    view_.keys = size.keys;
    view_.links = size.links;
    std::string text = "\x1b[?2026h\x1b[H";
    // An unfinished line is shown as it stands, with the next redraw.
    if (!pending_.empty()) history_.log.push_back(pending_);
    const auto lines = overview_lines(*now_, history_, uptime_, view_, &spots_);
    if (!pending_.empty()) history_.log.pop_back();
    for (size_t i = 0; i < lines.size(); ++i) text += (i ? "\r\n" : "") + lines[i];
    put(text + "\x1b[?2026l");
  }
  void put(const std::string& text) {
    out_.sputn(text.data(), std::streamsize(text.size()));
    out_.pubsync();
  }
  std::streambuf& out_;
  std::function<View()> size_;
  View view_;
  std::mutex mutex_;
  std::optional<Overview> now_;
  History history_;
  std::vector<Spot> spots_;
  std::string pending_, input_;
  double uptime_ = 0;
  bool returned_ = false;
};

Dashboard::Dashboard(std::ostream& log, std::function<View()> view)
    : log_(log), screen_(std::make_unique<Screen>(*log.rdbuf(), std::move(view))),
      started_(std::chrono::steady_clock::now()), sampled_(started_) {
  original_ = log_.rdbuf(screen_.get());
}

Dashboard::~Dashboard() {
  log_.rdbuf(original_);
  screen_->close();
}

void Dashboard::input(std::string_view bytes) { screen_->input(bytes); }
Tab Dashboard::tab() const { return screen_->tab(); }
std::optional<CacheAction> Dashboard::take_action() { return screen_->take_action(); }
void Dashboard::preview(std::string text) { screen_->answer(&View::preview, std::move(text)); }
void Dashboard::message(std::string text) { screen_->answer(&View::message, std::move(text)); }

void Dashboard::show(Overview sample, std::chrono::steady_clock::time_point now) {
  screen_->sample(std::move(sample), std::chrono::duration<double>(now - sampled_).count(),
                  std::chrono::duration<double>(now - started_).count());
  sampled_ = now;
}
}

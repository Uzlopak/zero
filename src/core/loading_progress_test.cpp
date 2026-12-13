#include "core/loading_progress.hpp"
#include "core/terminal.hpp"
#include "core/test_support.hpp"
#include <cerrno>
#include <cstdio>
#include <memory>
#include <sstream>
#include <thread>
#include <vector>

int main() {
  using namespace zero;
  const std::unique_ptr<std::FILE, int (*)(std::FILE*)> file(std::tmpfile(), &std::fclose);
  test_require(file && !is_terminal(file.get()), "a regular file must not enable terminal output");
  errno = EDOM;
  test_require(!is_terminal(file.get()) && errno == EDOM, "the terminal check must leave errno alone");
  test_require(!is_terminal(nullptr), "an unavailable stream must not enable terminal output");
  std::vector<LoadingUpdate> updates;
  {
    LoadingProgress progress([&](LoadingUpdate value){updates.push_back(value);});
    LoadingProgress::begin(1000);
    LoadingProgress::advance(400);
    test_require(updates.back().completed==400 && updates.back().percent()==38,"loading byte progress incorrect");
    LoadingProgress::stage("Preparing graphs");
    test_require(updates.back().phase=="Preparing graphs" && updates.back().percent()==38,"loading phase reset progress");
    {
      LoadingProgress inner([](LoadingUpdate){});
      LoadingProgress::begin(1); LoadingProgress::ready();
    }
    LoadingProgress::advance(UINT64_MAX);
    test_require(updates.back().completed==1000 && updates.back().percent()==95 && !updates.back().ready,
        "loading overflowed or reached 100 before model readiness");
    LoadingProgress::ready();
    test_require(updates.back().percent()==100 && updates.back().ready,"loading did not reach ready");
  }
  const auto count=updates.size();
  LoadingProgress::advance(100);
  test_require(updates.size()==count,"loading observer escaped its lifetime");
  std::ostringstream terminal;
  {
    LoadingBar bar(terminal,true);
    LoadingProgress::begin(100); LoadingProgress::advance(50); LoadingProgress::ready();
  }
  test_require(terminal.str().find("Loading model [")!=std::string::npos &&
      terminal.str().find("100% Ready")!=std::string::npos && terminal.str().back()=='\n',"terminal loading bar missing or unfinished");
  // Updates within 80 ms of the last draw are skipped unless the phase changes.
  std::ostringstream midway;
  {
    LoadingBar bar(midway,true);
    LoadingProgress::begin(100);
    std::this_thread::sleep_for(std::chrono::milliseconds(100));
    LoadingProgress::advance(50);
    test_require(midway.str().find("[###########-------------] 47% Loading weights")!=std::string::npos,
        "a later update is not drawn");
    LoadingProgress::advance(50);
    LoadingProgress::stage("Half");
    test_require(midway.str().find("95% Half")!=std::string::npos,"a new phase is not drawn at once");
  }
  std::ostringstream empty;
  {
    LoadingBar bar(empty,true);
    LoadingProgress::begin(0);
    test_require(empty.str().find("] 0% Loading weights")!=std::string::npos,"nothing to load starts at 0");
    LoadingProgress::ready();
  }
  test_require(empty.str().find("100% Ready")!=std::string::npos,"nothing to load does not finish");
  std::ostringstream redirected;
  { LoadingBar bar(redirected,false); LoadingProgress::begin(100); LoadingProgress::ready(); }
  test_require(redirected.str().empty(),"loading bar polluted redirected output");
  std::ostringstream interrupted;
  { LoadingBar bar(interrupted,true); LoadingProgress::begin(100); }
  test_require(interrupted.str().find("Loading stopped")!=std::string::npos &&
      interrupted.str().find("100% Ready")==std::string::npos,"loading failure reported success");
}

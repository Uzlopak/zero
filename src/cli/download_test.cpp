#include "cli/download.hpp"
#include "core/test_support.hpp"

#include <filesystem>
#include <fstream>
#include <sys/stat.h>
#include <unistd.h>

namespace {
using namespace zero;
namespace fs=std::filesystem;
using Args=std::initializer_list<std::string_view>;
Result<int> run(Args args) { return run_download({args.begin(),args.size()}); }
std::string read(const std::string& path) {
  std::ifstream input(path);
  return {std::istreambuf_iterator<char>(input),{}};
}

struct Offline {
  std::string path;
  Offline() {
    char name[]="/tmp/zero-download-XXXXXX";
    test_require(mkdtemp(name)!=nullptr,"temporary fixture directory");
    path=name;
    test_require(!setenv("PATH",path.c_str(),1) && !setenv("HF_TOKEN","test-secret",1),"offline environment");
  }
  void install(std::string_view response) const {
    // No curl or internet. The fixture records argv and substitutes the file, status and process exit code.
    std::ofstream out(path+"/curl");
    out<<"#!/bin/sh\n"
       <<"[ -z \"$HF_TOKEN\" ] || exit 55\n"
       <<"printf '%s\\n' \"$@\" > "<<path<<"/args\n"
       <<"while [ $# -gt 0 ]; do if [ \"$1\" = --output ]; then dst=$2; break; fi; shift; done\n"
       <<response<<"\n";
    out.close();
    test_require(!chmod((path+"/curl").c_str(),0700),"executable fixture");
  }
  ~Offline() { std::error_code ec;fs::remove_all(path,ec); }
};
}

int main() {
  Offline fixture;
  const auto dst=fixture.path+"/my file.gguf",args=fixture.path+"/args";
  fixture.install("printf model > \"$dst\"; printf 200");
  const auto fetch=[&]() { return run({"--repo","owner/name","--file","sub dir/a#b?[]$x.gguf","--output",dst}); };
  test_require(!run({}) && !run({"--repo","a/b","--output",dst}) &&
               !run({"--repo","a/b","--file","x","--output",dst,"--extra"}) &&
               !run({"--repo","a/b","--file","x","--output",dst,"--file","z"}),"missing and duplicate flags");
  for (const auto* repo:{"name","/foo","foo/","a/b/c","https://node","a/..","a/@u","a/b?x=y"})
    test_require(!run({"--repo",repo,"--file","file.gguf","--output",dst}),"invalid repository");
  for (const auto* file:{"","/root","..","a/../b","./f","empty//part","f/","bad\nname","a\\b"})
    test_require(!run({"--repo","a/b","--file",file,"--output",dst}),"file must be a relative path");
  test_require(!run({"--repo","a/b","--file","file","--revision","../other","--output",dst}),"unsafe revision");
  test_require(!fs::exists(args),"invalid arguments cannot run curl");
  test_require(test_value(fetch())==0 && read(dst)=="model","offline download");
  const auto command=read(args);
  test_require(command.starts_with("--disable\n") && command.contains("--fail\n") &&
               command.contains("--location\n") && command.contains("--max-redirs\n") &&
               command.contains("--proto\n=https\n") && command.contains("--proto-redir\n=https\n") &&
               command.contains("--globoff\n") && command.contains("--disallow-username-in-url\n") &&
               command.contains("https://huggingface.co/owner/name/resolve/main/sub%20dir/a%23b%3F%5B%5D%24x.gguf\n"),
               "HTTPS, no config, no credentials and escaped URL");
  fs::remove(args);
  test_require(!fetch() && read(dst)=="model" && !fs::exists(args),"existing output preserved before request");
  fs::remove(dst);
  fs::create_symlink("missing",dst);
  test_require(!fetch() && fs::is_symlink(dst) && !fs::exists(args),"dangling symlink preserved");
  fs::remove(dst);
  for (const auto* response:{"printf partial > \"$dst\"; exit 22","printf 200","printf body > \"$dst\"; printf 302",
                             "printf body > \"$dst\"; printf 206","kill -TERM $$"}) {
    fixture.install(response);
    test_require(!fetch() && !fs::exists(dst),"failed, empty or partial output cannot publish");
    for (const auto& file:fs::directory_iterator(fixture.path))
      test_require(file.path().filename()=="curl" || file.path().filename()=="args","temporary file cleaned");
  }
  fixture.install("printf other > '"+dst+"'; printf model > \"$dst\"; printf 200");
  test_require(!fetch() && read(dst)=="other","concurrent output must not be overwritten");
  fs::remove(dst);
  fixture.install("printf model > \"$dst\"; printf 200");
  test_require(test_value(run({"--output",dst,"--revision","refs/pr/42","--repo","a/b","--file","abc"}))==0 &&
               read(args).contains("/resolve/refs%2Fpr%2F42/abc"),"revision is one escaped component");
  fs::remove(dst);
  fs::remove(fixture.path+"/curl");
  test_require(!fetch() && !fs::exists(dst),"curl unavailable");
}

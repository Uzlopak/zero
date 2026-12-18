#include "cli/preset.hpp"
#include "core/test_support.hpp"
#include <fstream>
#include <unistd.h>

using namespace zero;
int main() {
  const std::string file="preset-"+std::to_string(getpid())+".ini";
  const auto expand=[&](std::vector<const char*> args){ return expand_preset(args); };
  std::ofstream(file)<<"# comment\n[one]\nmodel = a b.gguf\r\nple = file=1\ndraft = true\n"
      "temp = 0.6\nctx-size=1024\n[other]\nmodel=wrong\n";
  const auto args=test_value(expand({"zero","serve","--temp","0","--preset",file.c_str(),"one","-c","2048"}));
  test_require(args==std::vector<std::string>{"zero","serve","--model","a b.gguf","--ple","file=1","--draft",
      "--temp","0","-c","2048"},"server preset, aliases, explicit precedence, spaces and CRLF");
  test_require(test_value(expand({"zero","-p","--preset"})).back()=="--preset","prompt text is not a preset");
  test_require(!expand({"zero","--preset",file.c_str(),"missing"}),"missing preset");
  test_require(!expand({"zero","--preset",file.c_str()}),"missing name");
  test_require(!expand({"zero","--preset",file.c_str(),"one","--preset",file.c_str(),"other"}),"duplicate preset");
  std::ofstream(file)<<"[bench]\nn-prompt=100\ndraft=false\nmodel=m\n";
  test_require(test_value(expand({"zero","bench","--preset",file.c_str(),"bench","-p","4"}))==
               std::vector<std::string>{"zero","bench","--model","m","-p","4"},"bench aliases");
  test_require(test_value(expand({"zero","bench","--generate","--preset",file.c_str(),"bench"}))[2]=="--generate","generation mode precedes options");
  std::ofstream(file)<<"[bench]\nmodel=m\ngenerate=true\n";
  test_require(test_value(expand({"zero","bench","--preset",file.c_str(),"bench"}))==
               std::vector<std::string>{"zero","bench","--generate","--model","m"},"mode before model in a preset");
  for(const auto body:{"[one]\nmodel=a\nmodel=b","[one]\n[one]","[one]\n--model=bad",
                       "[one]\nmodel","[one]\ndraft=maybe","[one]\npreset=loop","[one]\nmodel=\n"}) {
    std::ofstream(file)<<body;
    test_require(!expand({"zero","--preset",file.c_str(),"one"}),"invalid preset");
  }
  std::remove(file.c_str());
  test_require(!expand({"zero","--preset",file.c_str(),"one"}),"missing file");
}

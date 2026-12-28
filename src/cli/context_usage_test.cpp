// /context: which part of the conversation each token belongs to, and the report.
#include "cli/context_usage.hpp"
#include "core/test_support.hpp"

#include <iostream>
#include <vector>

namespace {
using namespace zero;

enum Id : uint32_t { kImStart=100, kImEnd, kSystem, kUser, kAssistant, kPad, kVisionStart, kNewline, kText };
constexpr ContextMarks marks{kImStart,kSystem,kUser,kAssistant,kPad};

void test_count() {
  const std::vector<uint32_t> tokens{
      kImStart,kSystem,kNewline,kText,kImEnd,kNewline,
      kImStart,kUser,kNewline,kVisionStart,kPad,kPad,kPad,kText,kImEnd,kNewline,
      kImStart,kAssistant,kNewline,kText,kText,kImEnd,kNewline,
      kImStart,kUser,kNewline,kText,kImEnd,kNewline};
  const auto usage=count_context(tokens,marks);
  test_require(usage.system==6,"the system turn, with its frame");
  test_require(usage.images==3,"image placeholders count as images");
  test_require(usage.user==13,"both user turns without their images");
  test_require(usage.replies==7,"the reply with its frame");
  test_require(usage.used()==tokens.size(),"every token is counted once");
  test_require(count_context({},marks).used()==0,"an empty conversation");
  const std::vector<uint32_t> bare{kText,kImStart};
  test_require(count_context(bare,marks).used()==2,"unframed tokens and a cut frame are counted");
}

void test_report() {
  ContextUsage usage{.system=12,.user=1234,.replies=2000,.images=0,.context=32768,.model="qwen4"};
  const auto text=context_report(usage,false);
  test_require(text.starts_with("Context usage  qwen4\n3.2k / 32.8k tokens (9.9%)\n"),"heading");
  test_require(text.find("System prompt")!=std::string::npos && text.find("<0.1%")!=std::string::npos,"a sliver");
  test_require(text.find("Your messages")!=std::string::npos && text.find("1.2k")!=std::string::npos,"messages");
  test_require(text.find("Replies")!=std::string::npos && text.find("6.1%")!=std::string::npos,"replies");
  test_require(text.find("Free space")!=std::string::npos && text.find("29.5k")!=std::string::npos &&
               text.find("90.1%")!=std::string::npos,"free space");
  test_require(text.find("Images")==std::string::npos,"no row for images without any");
  test_require(text.find('\x1b')==std::string::npos,"no colour unless asked for");
  usage.images=256;
  const auto coloured=context_report(usage,true);
  test_require(coloured.find("Images")!=std::string::npos && coloured.find("\x1b[")!=std::string::npos,"colour");
  const auto cells=[](std::string_view report,std::string_view cell) {
    size_t count=0;
    for (auto at=report.find(cell);at!=report.npos;at=report.find(cell,at+cell.size())) ++count;
    return count;
  };
  // The bar is 40 cells; each legend row of a part that takes room adds one filled mark.
  test_require(cells(text,"\xe2\x96\x88")+cells(text,"\xe2\x96\x91")==44,"a bar of 40 and four marks");
  test_require(cells(text,"\xe2\x96\x91")>=36,"free space fills the rest");
  const ContextUsage full{.user=9000,.context=8192};
  const auto over=context_report(full,false);
  test_require(over.find("Free space")!=std::string::npos && cells(over,"\xe2\x96\x91")==1,"an overfull context");
}
}

int main() {
  test_count();
  test_report();
  test_require(context_model_name("/m/Qwen4-UD-00001-of-00002.gguf")=="Qwen4-UD","a split file is one model");
  test_require(context_model_name("qwen4.gguf")=="qwen4" && context_model_name("a-of-b.gguf")=="a-of-b","other names stay");
  std::cout<<"PASS context_usage\n";
}

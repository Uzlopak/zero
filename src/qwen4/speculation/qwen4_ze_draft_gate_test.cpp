// mtp_gate against the CPU rule (qwen4_draft_rule.hpp): a chain of three drafts whose later two run behind
// gates, as the MTP chains do. Each draft's probability matches a double-precision softmax over the exact logits
// and, where those are -inf, the screen scores; the drafts that stay match qwen4_draft_keep; and the gated
// dispatches of a stopped chain launch no work.
#include "qwen4/speculation/qwen4_draft_rule.hpp"
#include "qwen4/speculation/qwen4_ze_draft_gate.hpp"
#include "core/test_support.hpp"
#include "ze/ze_batch.hpp"

#include <cmath>
#include <cstring>
#include <limits>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t rows=5000;   // five tiles, the last one partial
constexpr float peak=1.f;
// One draft's head output: the draft (row `token`) at `peak`; `exact` rows scored exactly at peak + offset; the
// other rows -inf, their screen scores far below except `screened` rows at peak + offset. The screen scores of the
// exactly scored rows are high, so a kernel that read them would be wrong.
struct Draft {
  std::vector<float> exact, screen;
  int32_t token;
};
Draft draft(uint32_t token, std::vector<std::pair<uint32_t,float>> exact, std::vector<std::pair<uint32_t,float>> screened) {
  Draft d{std::vector<float>(rows,-std::numeric_limits<float>::infinity()),std::vector<float>(rows,peak-40.f),int32_t(token)};
  d.exact[token]=peak;
  d.screen[token]=peak+10.f;
  for (const auto& [row,offset]:exact) { d.exact[row]=peak+offset; d.screen[row]=peak+10.f; }
  for (const auto& [row,offset]:screened) d.screen[row]=peak+offset;
  return d;
}
double probability(const Draft& d) {
  double total=0;
  for (uint32_t r=0;r<rows;++r) total+=std::exp(double(std::isfinite(d.exact[r])?d.exact[r]:d.screen[r])-peak);
  return 1/total;
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_draft_gate_test KERNEL_DIR");
  const std::string directory=argv[1];
  auto context=test_value(ZeContext::create());
  auto gate=test_value(Qwen4ZeDraftGate::create(*context,directory,rows));
  auto add_module=test_value(ZeModule::load(*context,directory+"/add.bin"));
  const auto add=test_value(add_module.kernel("add"));
  // p0 = 1 / (1 + e^-4 + e^-5) = 0.9756 (rate 0.85); p1 = 1 / (1 + e^-0.2 + e^-0.4) = 0.4018 (rate 0.35): the
  // joint chance 0.2975 is under 0.35, so the second draft goes. p2 = 1 / (1 + e^-7 + e^-8) = 0.9988 (rate 0.98).
  const Draft drafts[3]{draft(17,{{4000,-4.f}},{{4999,-5.f}}),draft(1030,{{3,-.2f}},{{2048,-.4f}}),
                        draft(4096,{{5,-7.f}},{{6,-8.f}})};
  std::vector<ZeBuffer> exact, screen, token;
  for (const Draft& d:drafts) {
    exact.push_back(upload(*context,d.exact));
    screen.push_back(upload(*context,d.screen));
    token.push_back(upload(*context,std::vector<int32_t>{d.token}));
  }
  // A marker dispatch behind each later draft's gate: c = a + b over eight values.
  const auto ones=upload(*context,std::vector<float>(8,1.f));
  std::vector<ZeBuffer> marker;
  for (size_t i=0;i<2;++i) marker.push_back(upload(*context,std::vector<float>(8,0.f)));
  auto g1=test_value(ZeGate::create(*context,true)), g2=test_value(ZeGate::create(*context,true));
  ZeGate* gates[3]{nullptr,&g1,&g2};
  auto batch=test_value(ZeBatch::create(*context,16));
  for (uint32_t i=0;i<3;++i) {
    batch.set_gate(gates[i]);
    if (i) test_ok(batch.add("marker",add,{1,1,1},{8,1,1},{ones,ones,marker[i-1]}));
    test_ok(gate.record(batch,i,screen[i],exact[i],token[i],i<2?gates[i+1]:nullptr));
  }
  test_ok(batch.prepare());
  bool profile=false;
  const auto run=[&](float threshold) {
    for (const ZeBuffer& m:marker) std::memset(m.mapped(),0,8*sizeof(float));
    gate.state().threshold=threshold;
    test_ok(batch.run(profile));
  };
  const auto ran=[&](size_t i) { return marker[i].data<float>()[0]==2.f; };
  const auto close=[](float got, double want, const char* what) {
    test_require(std::abs(got-want)<=2e-5*want,std::string(what)+": "+std::to_string(got)+" against "+std::to_string(want));
  };

  // Plain and timed runs; each gate opens and closes in turn, so a stale launch argument shows.
  const Qwen4DraftGate& s=gate.state();
  for (const bool timed:{false,true}) {
    profile=timed;
    *token[0].data<int32_t>()=drafts[0].token;
    // granit's base threshold: the first draft stays, the second goes, the third is never made.
    run(0.35f);
    close(s.probability[0],probability(drafts[0]),"probability of draft 0");
    close(s.probability[1],probability(drafts[1]),"probability of draft 1");
    test_require(qwen4_draft_keep(std::span(s.probability,2),0,0.35f) && !qwen4_draft_keep(std::span(s.probability,2),1,0.35f),
                 "the fixture's drafts sit where intended");
    test_require(s.kept==1 && s.stopped==1,"one draft stays: kept "+std::to_string(s.kept));
    test_require(ran(0) && !ran(1),"the second draft runs, the third launches nothing");

    // Threshold 0 keeps every draft; the run resets the state of the one before.
    run(0.f);
    close(s.probability[2],probability(drafts[2]),"probability of draft 2");
    test_require(s.kept==3 && s.stopped==0,"every draft stays at threshold 0: kept "+std::to_string(s.kept));
    test_require(ran(0) && ran(1),"every gated draft runs");

    // A draft head without a usable choice stops the chain at once.
    *token[0].data<int32_t>()=-1;
    run(0.f);
    test_require(s.kept==0 && s.stopped==1,"no draft stays without a choice");
    test_require(!ran(0) && !ran(1),"a stopped chain launches nothing");
  }
}

#include "cli/qwen4_prompt.hpp"
#include "core/test_support.hpp"
#include "model/vision_fixtures.hpp"
#include "runner/ze.hpp"
#include "runner/vision_fixture_rows.hpp"
#include <algorithm>
#include <bit>
#include <cctype>
#include <cstring>
#include <iostream>
using namespace zero;
unsigned vision_module_loads();
namespace {
std::string words(std::string_view text) {
  std::string result;
  for (char c:text) {
    const auto value=static_cast<unsigned char>(c);
    if (std::isalpha(value)) result+=char(std::tolower(value));
    else if (!result.empty() && result.back()!=' ') result+=' ';
  }
  if (result.ends_with(' ')) result.pop_back();
  return result;
}
struct Reply {
  std::vector<uint32_t> bits;
  std::vector<int32_t> ids;
  bool operator==(const Reply&) const = default;
};
Reply observe(Qwen4Ze& gpu,const Tokenizer& tokenizer,const VisionPrompt& plan,std::string_view label) {
  gpu.reset();
  test_ok(gpu.set_vision(plan));
  const std::vector<uint32_t> tokens(plan.tokens.begin(),plan.tokens.end());
  const auto start=gpu.expert_reads();
  test_ok(gpu.prefill(tokens));
  Reply result;
  for (int i=0;i<16;++i) {
    const auto scores=test_value(gpu.logits());
    test_require(scores.size()==tokenizer.size(),"incomplete logit vector");
    for (float x:scores) result.bits.push_back(std::bit_cast<uint32_t>(x));
    const auto token=test_value(gpu.selected());
    if (token==tokenizer.eos_id() || token==tokenizer.special_id("<|im_end|>")) break;
    result.ids.push_back(token);
    if (i<15) test_ok(gpu.forward(uint32_t(token)));
  }
  std::cout<<label<<" prompt="<<tokens.size()<<" vectors="<<result.bits.size()/tokenizer.size()
           <<" expert_reads="<<gpu.expert_reads().experts-start.experts
           <<" answer="<<test_value(tokenizer.decode(result.ids))<<std::endl;
  return result;
}
}
int main(int argc,char** argv) {
  const bool resident=argc==9 && std::string_view(argv[8])=="--resident-nvfp4";
  test_require(argc==8 || resident,"MODEL PLE MMPROJ KERNELS RED BLUE NEWSPAPER [--resident-nvfp4]");
  auto file=test_value(GgufFile::open(argv[1]));
  auto cfg=test_value(Qwen4Config::create(file));
  auto tok=test_value(Tokenizer::create(file));
  auto ple=test_value(Qwen4Engram::open(argv[2],cfg));
  auto proj=test_value(Projector::open(argv[3],file,cfg,tok,1024,argv[4]));
  Projector::Counters last{};
  const auto check_vision_calls=[&](const char* label,size_t decodes,size_t projections) {
    const auto now=proj->counters();
    std::cout<<label<<" bitmap_decodes="<<now.decodes-last.decodes
             <<" vision_encodes="<<now.projections-last.projections<<std::endl;
    test_require(now.decodes-last.decodes==decodes && now.projections-last.projections==projections,label);
    last=now;
  };
  const auto red=test_value(vision_fixture(argv[5])),blue=test_value(vision_fixture(argv[6]));
  const auto paper=test_value(vision_fixture(argv[7]));
  const std::string colors="Name the colors of the three pictures in order. Use only three words.";
  const auto prepare=[&](std::vector<ImageBytes> images,std::string_view question,bool encode=true) {
    auto ids=test_value(qwen4_prompt(tok,question,true,images.size()));
    return readback_vision(test_value(proj->prepare(std::vector<int32_t>(ids.begin(),ids.end()),images,encode)));
  };
  auto count=prepare({red,blue,red},colors,false);
  check_vision_calls("count only",2,0);
  auto a=prepare({red,blue,red},colors);
  check_vision_calls("cold ABA",2,2);
  test_require(last.tower_runs==1,"two distinct images share one tower execution");
  auto b=prepare({blue,red,blue},colors);
  check_vision_calls("warm BAB",0,0);
  test_require(last.tower_runs==1,"warm images bypass the tower");
  auto permutation=prepare({blue,red,red},colors);
  test_require(permutation.tokens==a.tokens && permutation.positions==a.positions,"permuted inputs changed layout");
  check_vision_calls("warm BAA",0,0);
  test_require(count.embeddings.empty() && count.tokens==a.tokens && count.positions==a.positions &&
               count.identity.spans==a.identity.spans,"count and execution plans disagree");
  test_require(a.tokens==b.tokens && a.positions==b.positions && a.identity.spans==b.identity.spans,
               "expected equal grids and token IDs");
  const auto one_red=prepare({red},colors).embeddings,one_blue=prepare({blue},colors).embeddings;
  test_require(one_red.size()==one_blue.size() && one_red!=one_blue,"controls must differ");
  const auto rows=[](auto& plan,auto& x,auto& y) {
    std::vector<float> expected=x;
    expected.insert(expected.end(),y.begin(),y.end());
    expected.insert(expected.end(),x.begin(),x.end());
    test_require(expected.size()==plan.embeddings.size() &&
                 !std::memcmp(expected.data(),plan.embeddings.data(),expected.size()*sizeof(float)),
                 "projection rows are missing, reordered or changed");
  };
  rows(a,one_red,one_blue);rows(b,one_blue,one_red);
  // A is older than B. Fifteen new keys evict A and leave B as the next victim.
  for (uint8_t i=0;i<15;++i) (void)prepare({test_value(tagged_jpeg(paper,i))},colors);
  check_vision_calls("eviction setup",15,15);
  auto evicted=prepare({red,blue,red},colors);
  check_vision_calls("ABA with B least recently used",1,1);
  rows(evicted,one_red,one_blue);
  test_require(evicted.tokens==a.tokens && evicted.positions==a.positions,"eviction changed image positions");
  std::cout<<"PASS projection order, count plan, 16-entry eviction and repeated rows"<<std::endl;
  auto ocr=prepare({paper},"Read the main newspaper headline. Reply with the headline only.");
  Reply baseline,reverse;
  for (uint32_t slots:{0u,16u,8u,32u}) {
    if(resident && slots) break;
    Qwen4ZeOptions opt;
    opt.nvfp4_kv=resident;
    opt.positions=1024;opt.max_expert_cache=slots;opt.model_path=argv[1];opt.expert_activity=slots==8;
    auto gpu=test_value(Qwen4Ze::create(file,ple,argv[4],opt));
    std::cout<<"slots="<<slots<<" capture="<<opt.expert_activity<<std::endl;
    const auto initial=vision_module_loads();
    auto x=observe(*gpu,tok,a,"ABA");
    const auto recorded=vision_module_loads();
    auto y=observe(*gpu,tok,b,"BAB");
    if (!slots) test_require(recorded>initial && vision_module_loads()==recorded,
                            "same-size images should reuse resident prompt and decode graphs");
    test_require(x.bits!=y.bits,"image order did not affect logits");
    if (!slots) {
      baseline=x;reverse=y;
      const auto permuted=observe(*gpu,tok,permutation,"BAA");
      test_require(permuted.bits!=x.bits && words(test_value(tok.decode(permuted.ids)))=="blue red red",
                   "permuting the same images did not permute the colors");
      auto z=observe(*gpu,tok,evicted,"ABA after churn");
      test_require(x==z,"warm experts or projection eviction changed logits or token IDs");
      const auto title=observe(*gpu,tok,ocr,"OCR");
      test_require(words(test_value(tok.decode(title.ids))).find("men walk on moon")!=std::string::npos,"headline missing");
      test_require(observe(*gpu,tok,a,"ABA after larger grid")==baseline,"stale image data after buffer growth");
    } else test_require(x==baseline && y==reverse,"cache capacity or expert activity changed logits or token IDs");
  }
  test_require(words(test_value(tok.decode(baseline.ids)))=="red blue red" &&
               words(test_value(tok.decode(reverse.ids)))=="blue red blue","incorrect color order");
  std::cout<<"PASS full logits, selections, image order and OCR"<<std::endl;
}

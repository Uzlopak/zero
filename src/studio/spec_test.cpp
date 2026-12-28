#include <algorithm>
#include "core/test_support.hpp"
#include "studio/fill.hpp"
#include "studio/spec.hpp"

int main() {
  using namespace zero;
  const std::string good=R"(name: t
buffers:
  a: {bytes: 64, fill: noise}
  c: {bytes: 64}
stages:
  - kernel: add
    grid: [2, 1, 1]
    group: [8, 1, 1]
    args: [a, a, c, 7]
    variants:
      wide: {grid: [1, 1, 1], group: [16, 1, 1]}
outputs: [c]
)";
  const auto parsed=test_value(parse_studio_case(good));
  test_require(parsed.buffers[1].as.empty(),"float unless said");
  { std::string typed=good; typed.replace(typed.find("c: {bytes: 64}"),14,"c: {bytes: 64, as: fp16}");
    test_require(test_value(parse_studio_case(typed)).buffers[1].as=="fp16","element type"); }
  test_require(parsed.name=="t" && parsed.buffers.size()==2 && parsed.stages.size()==1,"case shape");
  test_require(parsed.buffers[0].noise && !parsed.buffers[1].noise,"fills");
  const auto& stage=parsed.stages[0];
  test_require(stage.launch.grid[0]==2 && stage.variants.at("wide").group[0]==16 && stage.args.size()==4,"stage");
  const auto rejects=[&](std::string_view from, std::string_view to) {
    std::string bad=good;
    bad.replace(bad.find(from),from.size(),to);
    test_require(!parse_studio_case(bad),std::string("accepted ")+std::string(to));
  };
  // Weight data: two finite, normal 16-bit floats a word.
  for (const char* kind:{"bf16","fp16"}) {
    std::string halves=good;
    halves.replace(halves.find("fill: noise"),11,std::string("fill: ")+kind);
    const auto buffer=test_value(parse_studio_case(halves)).buffers[0];
    test_require(buffer.input() && (buffer.bf16 || buffer.fp16),"halves are inputs");
    std::vector<uint32_t> words(4096);
    std::mt19937 rng(7);
    studio_fill(buffer,words.data(),words.size(),rng);
    const uint32_t exponent=buffer.bf16?0x7f80u:0x7c00u;
    for (const uint32_t word:words)
      for (const uint32_t half:{word&0xffffu,word>>16})
        test_require((half&exponent) && (half&exponent)!=exponent,std::string("special value in ")+kind);
  }
  // Small noise keeps a dot with large weights in the range where a sigmoid still bends.
  { std::string rest=good; rest.replace(rest.find("fill: noise"),11,"fill: fp16_low");
    const auto buffer=test_value(parse_studio_case(rest)).buffers.front();
    std::vector<uint32_t> words(256);
    std::mt19937 rng(1);
    studio_fill(buffer,words.data(),words.size(),rng,0);
    bool fits=true;
    // Normal FP16 numbers from 2^-14 to 2^-8: exponent fields 1 to 7.
    for (const uint32_t word:words) for (const uint32_t half:{word&0xffffu,word>>16}) { const uint32_t e=(half>>10)&31u; fits=fits && e>=1 && e<=7; }
    test_require(buffer.input() && buffer.fp16 && fits,"small halves"); }
  { std::string little=good; little.replace(little.find("fill: noise"),11,"fill: small");
    const auto buffer=test_value(parse_studio_case(little)).buffers[0];
    std::vector<uint32_t> words(4096);
    std::mt19937 rng(7);
    studio_fill(buffer,words.data(),words.size(),rng);
    test_require(buffer.input() && std::ranges::all_of(words,[](uint32_t w) { return std::abs(std::bit_cast<float>(w))<=0x1p-14f; }) &&
                 words[0]!=words[1],"small noise"); }
  // IQ4_XS units of 4352 bytes: a small block scale in every header, random bits elsewhere, in any chunking.
  { std::string quantized=good; quantized.replace(quantized.find("fill: noise"),11,"fill: iq4xs");
    const auto buffer=test_value(parse_studio_case(quantized)).buffers[0];
    std::vector<uint32_t> whole(2*1088), parts(2*1088);
    std::mt19937 rng(7), again(7);
    studio_fill(buffer,whole.data(),whole.size(),rng);
    studio_fill(buffer,parts.data(),100,again);
    studio_fill(buffer,parts.data()+100,parts.size()-100,again,100);
    test_require(buffer.input() && whole==parts,"iq4xs fill depends on chunking");
    for (size_t unit=0;unit<2;++unit)
      for (size_t h=0;h<4;++h)
        for (size_t i=0;i<4;++i) test_require(whole[unit*1088+h*16+i]==0x1c001c00u,"iq4xs block scale");
    test_require(whole[4]!=whole[1092] && whole[64]!=whole[65],"iq4xs data"); }
  // NVFP4 rows of 144 bytes: 128 bytes of codes, then sixteen scales as the encoder writes them (never NaN), in any chunking.
  { std::string quantized=good; quantized.replace(quantized.find("fill: noise"),11,"fill: nvfp4");
    const auto buffer=test_value(parse_studio_case(quantized)).buffers[0];
    std::vector<uint32_t> whole(360), parts(360);
    std::mt19937 rng(7), again(7);
    studio_fill(buffer,whole.data(),whole.size(),rng);
    studio_fill(buffer,parts.data(),50,again);
    studio_fill(buffer,parts.data()+50,parts.size()-50,again,50);
    test_require(buffer.input() && whole==parts,"nvfp4 fill depends on chunking");
    for (size_t row=0;row<10;++row)
      for (size_t i=0;i<4;++i)
        for (uint32_t w=whole[row*36+32+i], b=0;b<4;++b,w>>=8) test_require((w&255)<127,"nvfp4 scale");
    test_require(whole[0]!=whole[36] && whole[32]!=whole[33],"nvfp4 data"); }
  // The same rows with no sign bit in any code, so that sums of values do not cancel.
  { std::string quantized=good; quantized.replace(quantized.find("fill: noise"),11,"fill: nvfp4_positive");
    const auto buffer=test_value(parse_studio_case(quantized)).buffers[0];
    std::vector<uint32_t> whole(360), parts(360);
    std::mt19937 rng(7), again(7);
    studio_fill(buffer,whole.data(),whole.size(),rng);
    studio_fill(buffer,parts.data(),50,again);
    studio_fill(buffer,parts.data()+50,parts.size()-50,again,50);
    test_require(buffer.input() && whole==parts,"nvfp4_positive fill depends on chunking");
    for (size_t row=0;row<10;++row) {
      for (size_t i=0;i<32;++i) test_require((whole[row*36+i]&0x88888888u)==0,"nvfp4_positive code sign");
      for (size_t i=0;i<4;++i)
        for (uint32_t w=whole[row*36+32+i], b=0;b<4;++b,w>>=8) test_require((w&255)<127,"nvfp4_positive scale");
    }
    test_require(whole[0]!=whole[36] && whole[32]!=whole[33],"nvfp4_positive data"); }
  // Other shipped kernels with the same arguments, each with its own launch.
  { const auto family=test_value(parse_studio_case([&] { std::string text=good;
      text.replace(text.find("    args:"),0,"    siblings:\n      other: {grid: [3, 1, 1], group: [8, 1, 1], args: [a, c]}\n");
      return text; }()));
    test_require(family.stages[0].siblings.at("other").launch.grid[0]==3 && family.stages[0].siblings.at("other").args==std::vector<std::string>{"a","c"} &&
                 parsed.stages[0].siblings.empty(),"siblings"); }
  const auto checked=test_value(parse_studio_case(std::string(good)+"reference: swiglu\nelements: 4\ntruth: double\n"));
  test_require(checked.truth && !checked.precise && !parsed.truth,"truth");
  rejects("outputs: [c]","outputs: [c]\nreference: swiglu\nelements: 4\ntruth: float");
  rejects("bytes: 64, fill: noise","bytes: x");
  rejects("fill: noise","fill: other");
  rejects("c: {bytes: 64}","c: {bytes: 64, as: f8}");
  rejects("args: [a, a, c, 7]","args: [a, missing]");
  rejects("outputs: [c]","outputs: [d]");
  rejects("grid: [2, 1, 1]","grid: [2, 1]");
  rejects("name: t","nom: t");
  rejects("outputs: [c]","outputs: [c]\nreference: add");  // needs elements
  const auto more=test_value(parse_studio_case(std::string(good)+"reference: swiglu\nelements: 4\ntolerance: 1e-5\nloose: approximate exp\n"));
  test_require(more.tolerance>0.f && more.reference=="swiglu" && more.loose=="approximate exp","tolerance");
  rejects("outputs: [c]","outputs: [c]\nreference: swiglu\nelements: 4\ntolerance: 1e-5");  // loosened without saying why
  rejects("outputs: [c]","outputs: [c]\nreference: swiglu\nelements: 4\nloose: why");           // nothing is loosened
  std::string own=good;
  own.replace(own.find("group: [16, 1, 1]}"),18,"group: [16, 1, 1], numerics: own}");
  test_require(test_value(parse_studio_case(own)).stages[0].own.contains("wide") && stage.own.empty(),"own numerics");
  rejects("group: [16, 1, 1]}","group: [16, 1, 1], numerics: other}");
  std::string worded=good;
  worded.replace(worded.find("c: {bytes: 64}"),14,"c: {bytes: 64}\n  s: {bytes: 8, words: [0, 9]}");
  const auto with=test_value(parse_studio_case(worded));
  test_require(with.buffers.back().words==std::vector<uint32_t>({0,9}) && with.buffers.back().input(),"words are inputs");
  rejects("c: {bytes: 64}","c: {bytes: 4, words: [1, 2]}");
  test_require(!parse_studio_case("["),"accepted broken YAML");
  return 0;
}

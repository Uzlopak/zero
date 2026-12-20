#include "model/ple_hash.hpp"
#include "core/test_support.hpp"
#include <array>

namespace {
using namespace zero;
Qwen4Ple ple() {
  Qwen4Ple p{};
  p.ngram=3; p.heads_per_gram=2; p.eos=1; p.width=32;
  p.multipliers={3,5,7}; p.offsets={0,11,24,41}; p.sizes={11,13,17,19};
  return p;
}
std::vector<uint32_t> rows(std::vector<uint32_t> tokens, size_t first=0) {
  std::vector<uint32_t> out;
  test_ok(qwen4_ple_rows(ple(),tokens,first,out));
  return out;
}
// Build each context window first, then recompute each head independently.
// This does not share the production prefix hash or its cut-latch traversal.
std::vector<uint32_t> hash_reference(const Qwen4Ple& p,std::span<const uint32_t> tokens) {
  test_require(p.ngram>=2 && p.ngram<=8,"invalid reference fixture n-gram");
  std::vector<uint32_t> out;
  for(size_t at=0;at<tokens.size();++at) {
    std::array<uint32_t,8> window;
    window.fill(p.eos);
    window[0]=tokens[at];
    for(size_t back=1;back<p.ngram && back<=at;++back) {
      if(tokens[at-back]==p.eos)break;
      window[back]=tokens[at-back];
    }
    for(size_t head=0;head<p.offsets.size();++head) {
      uint64_t mixed=0;
      const size_t order=head/p.heads_per_gram+2;
      for(size_t i=0;i<order;++i)mixed^=uint64_t(window[i])*p.multipliers[i];
      out.push_back(uint32_t(mixed%p.sizes[head]+p.offsets[head]));
    }
  }
  return out;
}
void hash() {
  // Worked by hand: XOR of token*multiplier over 2 and 3 tokens, newest first.
  test_require(rows({10,20,30})==std::vector<uint32_t>{5,12,35,50, 3,12,33,50, 7,21,25,47},"wrong n-gram rows");
  test_require(rows({10,20,30},2)==std::vector<uint32_t>{7,21,25,47},"earlier tokens must still be context");
  // An EOS keeps its own context but cuts every later window.
  test_require(rows({10,1,30},1)==std::vector<uint32_t>{5,21,27,57, 7,15,27,53},"EOS did not reset the window");
  std::vector<uint32_t> out;
  test_require(!qwen4_ple_rows(ple(),std::vector<uint32_t>{1},2,out),"accepted a start past the sequence");
  // Descriptions made by hand are refused whole, even with no token to hash.
  const auto refused=[&](const Qwen4Ple& p) { return !qwen4_ple_rows(p,std::vector<uint32_t>{},0,out); };
  Qwen4Ple bad=ple();
  bad.heads_per_gram=0; bad.offsets.clear(); bad.sizes.clear();
  test_require(refused(bad),"accepted an n-gram without heads");
  bad=ple(); bad.sizes[3]=0;
  test_require(refused(bad),"accepted an empty head");
  bad=ple(); bad.offsets[3]=UINT32_MAX;
  test_require(refused(bad),"accepted rows past 32 bits");
  // A head without a size addresses nothing.
  bad=ple(); bad.sizes.pop_back();
  test_require(bad.rows()==41,"rows() read past the sizes");
  test_require(refused(bad),"accepted unequal head arrays");
  bad=ple(); bad.multipliers.pop_back();
  test_require(refused(bad),"accepted missing hash multiplier");
  bad=ple(); ++bad.heads_per_gram;
  test_require(refused(bad),"accepted incomplete head groups");
  bad=ple(); bad.ngram=1;
  test_require(refused(bad),"accepted an n-gram below two");
  const std::vector<uint32_t> tokens{10,20,1,30,40,1,1,50};
  std::vector<uint32_t> appended{99,98};
  test_ok(qwen4_ple_rows(ple(),{},0,appended));
  test_ok(qwen4_ple_rows(ple(),tokens,tokens.size(),appended));
  test_require(appended==std::vector<uint32_t>{99,98},"empty hash changed prior rows");
  test_ok(qwen4_ple_rows(ple(),std::span(tokens).first(3),0,appended));
  test_ok(qwen4_ple_rows(ple(),tokens,3,appended));
  auto expected=hash_reference(ple(),tokens);
  expected.insert(expected.begin(),{99,98});
  test_require(appended==expected,"split hash lost context, EOS boundaries, or prior rows");
}

// Qwen4-35B-A3B UD-IQ4_XS, first head of each gram. Products cannot set
// bit 63, so XOR and the subsequent remainder agree with signed XPU IDs.
void model_rows() {
  constexpr uint64_t max_id=248319, largest=23703573157769;
  static_assert(largest<=uint64_t(INT64_MAX)/max_id);
  Qwen4Ple p=ple();
  p.heads_per_gram=1; p.eos=248044;
  p.multipliers={largest,20109073645365,8052911324071};
  p.sizes={10000019,10000223}; p.offsets={0,80000960};
  // Include image, PLE EOS and tokenizer EOS on either side of the split.
  const std::array<uint32_t,6> tokens{max_id,248056,248044,248046,0,max_id};
  std::vector<uint32_t> out;
  test_ok(qwen4_ple_rows(p,std::span(tokens).first(3),0,out));
  test_ok(qwen4_ple_rows(p,tokens,3,out));
  test_require(out==std::vector<uint32_t>{1464083,85500802,6850869,82440009,5653967,89941815,
                                          6238014,83773273,3178620,81725919,4881280,86881512},
               "Qwen4-35B-A3B PLE row mismatch");
  // Synthetic inputs can distinguish the unsigned GGUF contract. With size
  // 17, signed-normalized residues for INT64_MIN and -17 would be 8 and 0.
  p.ngram=2; p.offsets={0}; p.sizes={17};
  for (uint64_t bits:{uint64_t(1)<<63,UINT64_MAX-16}) {
    p.multipliers={bits,0}; out.clear();
    test_ok(qwen4_ple_rows(p,std::array<uint32_t,1>{1},0,out));
    test_require(out==std::vector<uint32_t>{bits==(uint64_t(1)<<63)?9u:1u},"changed GGUF remainder");
  }
}

void hash_boundaries() {
  Qwen4Ple p=ple();
  p.ngram=2; p.heads_per_gram=1; p.multipliers={1,0};
  p.offsets={UINT32_MAX-7}; p.sizes={7};
  std::vector<uint32_t> out;
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,4>{0,6,7,UINT32_MAX},0,out));
  test_require(out==std::vector<uint32_t>{4294967288u,4294967294u,4294967288u,4294967291u},
               "wrong modulo at the accepted UINT32_MAX exclusive bound");
  ++p.offsets[0]; out={42};
  test_require(!qwen4_ple_rows(p,std::array<uint32_t,1>{0},0,out),"accepted one-past head bound");
  test_require(out==std::vector<uint32_t>{42},"invalid range changed prior rows");

  p.heads_per_gram=2; p.offsets={0,20}; p.sizes={17,19};
  p.multipliers={UINT64_MAX,UINT64_MAX}; out.clear();
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,2>{2,3},0,out));
  // (-2 XOR -1) == 1, then (-3 XOR -2) == 3, with unsigned 64-bit products.
  test_require(out==std::vector<uint32_t>{1,21,3,23},"lost unsigned multiplier wrap");
  p.multipliers={uint64_t(1)<<63,3}; out.clear();
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,2>{2,3},0,out));
  test_require(out==std::vector<uint32_t>{3,23,15,25},"wrong high-bit multiplier modulo");
  p.multipliers={0,0}; out.clear();
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,2>{2,3},0,out));
  test_require(out==std::vector<uint32_t>{0,20,0,20},"zero multipliers did not select offsets");

  p.ngram=4; p.heads_per_gram=1; p.multipliers={3,5,7,11};
  p.offsets={0,100,200}; p.sizes={97,97,97}; out.clear();
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,6>{9,8,1,7,6,5},0,out));
  test_require(out==std::vector<uint32_t>{30,125,218,53,150,257,43,120,231,
                                         16,123,228,49,154,261,17,132,243},
               "EOS changed its own context or failed to cut older tokens");
  out.clear();
  test_ok(qwen4_ple_rows(p,std::array<uint32_t,2>{1,7},0,out));
  test_require(out==std::vector<uint32_t>{6,101,210,16,123,228},"wrong EOS at first token");

  p.ngram=8; p.heads_per_gram=2; p.eos=UINT32_MAX;
  p.multipliers={0,UINT64_MAX,(uint64_t(1)<<63)+1,3,0,UINT64_MAX-4,17,0xfedcba9876543210ull};
  p.sizes={11,13,17,19,23,29,31,37,41,43,47,53,59,61}; p.offsets.clear();
  for(size_t i=0;i<p.sizes.size();++i)p.offsets.push_back(i*101);
  test_require(p.heads()==14,"wrong number of heads in ngram-eight fixture");
  const std::array<uint32_t,12> tokens{0,UINT32_MAX,2,3,4,0,UINT32_MAX,6,7,8,9,10};
  auto expected=hash_reference(p,tokens);
  expected.insert(expected.begin(),{99,98});
  out={99,98};
  test_ok(qwen4_ple_rows(p,tokens,0,out));
  test_require(out==expected,"ngram-eight differs from independent window reference");
  out={99,98};
  test_ok(qwen4_ple_rows(p,std::span(tokens).first(5),0,out));
  test_ok(qwen4_ple_rows(p,tokens,5,out));
  test_require(out==expected,"ngram-eight split append lost context or prior rows");
}

}
int main() { hash(); hash_boundaries(); model_rows(); }

#include "cli/chat_session.hpp"
#include "core/test_support.hpp"

#include <sstream>
#include <vector>

namespace {
using namespace zero;
using Tokens=std::vector<uint32_t>;

// A drafting model can take tokens past the end of an answer; it keeps them when
// they begin the next input.
void prefix() {
  const Tokens input{1,2,3,9,4,5};
  test_require(holds_prefix({},0,input),"an empty model");
  test_require(holds_prefix(Tokens{1,2,3},3,input),"the history");
  test_require(holds_prefix(Tokens{1,2,3,9,7},4,input),"the end token past the history");
  test_require(holds_prefix(Tokens{1,2,3,9},2,input),"part of the history");
  test_require(!holds_prefix(Tokens{1,2,3,8},4,input),"another token past the history");
  test_require(!holds_prefix(Tokens{1,2,3},4,input),"more tokens than recorded");
  test_require(!holds_prefix(Tokens{1,2,3,9,4,5,6},7,input),"more tokens than the input");
}

// A model that records what the prompt cache asks of it; a restore of `restored` tokens takes the file's tokens.
struct CachedModel {
  size_t held=0, restored=0;
  std::vector<std::string> calls;
  size_t position() const { return held; }
  Status prefill(std::span<const uint32_t> tokens) { held+=tokens.size(); calls.push_back("prefill "+std::to_string(tokens.size())); return {}; }
  Status save_state(const std::string& path) { calls.push_back("save "+path+" at "+std::to_string(held)); return {}; }
  Result<size_t> load_state(const std::string& path, std::span<const uint32_t>) {
    calls.push_back("load "+path);
    held=restored;
    return restored;
  }
};
struct PlainModel {
  size_t held=0;
  size_t position() const { return held; }
  Status prefill(std::span<const uint32_t> tokens) { held+=tokens.size(); return {}; }
};

void prompt_cache() {
  const Tokens input{1,2,3,4,5,6,7,8};
  std::ostringstream notes;
  {
    CachedModel invalid;
    invalid.restored=input.size();
    Tokens held;
    const auto status=restore_prompt(invalid,PromptCache{"c"},input,held,notes);
    test_require(!status && held.empty(),"the cache must leave a final prompt token for selection");
  }
  {
    struct PenaltyModel : CachedModel {
      Status prefill_only(std::span<const uint32_t> ids,size_t following) {
        if (following!=0) return failure("penalties shifted the saved prefix's DFlash2 exact tail");
        held+=ids.size();calls.push_back("prefix "+std::to_string(ids.size()));return {};
      }
      Status checkpoint(bool keep) {
        if (!keep) return failure("expected a retained checkpoint");
        calls.push_back("checkpoint at "+std::to_string(held));return {};
      }
      Result<size_t> restore_checkpoint(std::span<const uint32_t>,size_t) { return 0; }
    } model, draft, neutral;
    test_ok(prefill_prompt(model,PromptCache{"c"},input,notes,false,true));
    test_require(model.calls==std::vector<std::string>({"prefix 7","save c at 7","prefill 1"}),
                 "saving a penalty prefix must not consume the first draw");
    const Tokens prompt(552,1);
    test_ok(prefill_prompt(draft,{},prompt,notes,true,true));
    test_ok(prefill_prompt(neutral,{},prompt,notes,true,false));
    test_require(draft.calls==std::vector<std::string>({"prefix 551","checkpoint at 551","prefill 1"}) &&
                 neutral.calls==std::vector<std::string>({"prefill 551","checkpoint at 551","prefill 1"}),
                 "draft checkpoint must preserve the neutral split and draw order");
  }
  {  // A hit: the restored tokens are held and only the rest is processed, with the last token alone.
    CachedModel model;
    model.restored=3;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{"c"},input,held,notes));
    test_require(held==Tokens({1,2,3}) && model.position()==3,"the restored prefix is held");
    test_ok(prefill_prompt(model,PromptCache{"c"},std::span(input).subspan(model.position()),notes));
    test_require(model.calls==std::vector<std::string>({"load c","prefill 4","save c at 7","prefill 1"}),
                 "a miss past the cache saves the prompt without its last token");
  }
  {  // Nothing cached: the whole prompt but its last token is saved.
    CachedModel model;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{"c"},input,held,notes));
    test_require(held.empty(),"nothing restored");
    test_ok(prefill_prompt(model,PromptCache{"c"},input,notes));
    test_require(model.calls==std::vector<std::string>({"load c","prefill 7","save c at 7","prefill 1"}),"a cold prompt");
  }
  {  // Everything but the last token already cached: nothing new to save.
    CachedModel model;
    model.restored=7;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{"c"},input,held,notes));
    test_ok(prefill_prompt(model,PromptCache{"c"},std::span(input).subspan(model.position()),notes));
    test_require(model.calls==std::vector<std::string>({"load c","prefill 1"}),"a warm prompt is not saved again");
  }
  {  // A sequence already in progress is not replaced by the file.
    CachedModel model;
    model.held=4;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{"c"},input,held,notes));
    test_require(model.calls.empty(),"a running sequence skips the load");
  }
  {  // Read only: the file is used, never written.
    CachedModel model;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{"c",true},input,held,notes));
    test_ok(prefill_prompt(model,PromptCache{"c",true},input,notes));
    test_ok(save_sequence(model,PromptCache{"c",true,true},notes));
    test_require(model.calls==std::vector<std::string>({"load c","prefill 8"}),"a read-only cache is not written");
  }
  {  // With all, the sequence is saved again after the answer; without it, not.
    CachedModel model;
    model.held=9;
    test_ok(save_sequence(model,PromptCache{"c"},notes));
    test_ok(save_sequence(model,PromptCache{"c",false,true},notes));
    test_ok(save_sequence(model,PromptCache{"",false,true},notes));
    test_require(model.calls==std::vector<std::string>({"save c at 9"}),"the answer is saved only with prompt-cache-all");
  }
  {  // No file name, or a model without a cache: plain prefill.
    CachedModel model;
    Tokens held;
    test_ok(restore_prompt(model,PromptCache{},input,held,notes));
    test_ok(prefill_prompt(model,PromptCache{},input,notes));
    test_require(model.calls==std::vector<std::string>({"prefill 8"}),"no cache file");
    PlainModel plain;
    test_ok(restore_prompt(plain,PromptCache{"c"},input,held,notes));
    test_ok(prefill_prompt(plain,PromptCache{"c"},input,notes));
    test_require(plain.position()==8,"a model without save_state");
  }
}

// A model that drafts as told: each step adds to its running counts.
struct DraftingModel {
  uint32_t drafts=0, hits=0, next_drafts=0, next_hits=0;
  uint32_t drafted() const { return drafts; }
  uint32_t accepted() const { return hits; }
  Result<Tokens> speculate(uint32_t pending) { drafts+=next_drafts; hits+=next_hits; return Tokens{pending}; }
};

void draft_rate() {
  DraftingModel model;
  model.drafts=9, model.hits=5;  // an earlier reply
  ChatTurnStats stats;
  test_require(!accepted_per_round(stats),"no rate without a drafted step");
  for (const auto& [drafts,hits]:{std::pair{3u,3u},std::pair{0u,0u},std::pair{2u,0u}}) {
    model.next_drafts=drafts, model.next_hits=hits;
    test_require(test_value(speculate_counted(model,7,stats))==Tokens{7},"the step's tokens");
  }
  test_require(accepted_per_round(stats)==1.5,"accepted drafts per drafted step of this reply");
}

void utf8() {
  test_require(incomplete_utf8("ab")==0,"ASCII");
  test_require(incomplete_utf8("a\xc3")==1,"a lead byte");
  test_require(incomplete_utf8("a\xc3\xa9")==0,"a whole character");
  test_require(incomplete_utf8("\xe2\x82")==2,"two of three bytes");
  // Bytes that start no UTF-8 character are passed on at once.
  for (const char* invalid:{"\xc0","\xc1","\xf5","\xf8","\xff"})
    test_require(incomplete_utf8(invalid)==0,"an invalid byte was held back");
  test_require(incomplete_utf8("\xc2")==1 && incomplete_utf8("\xf4\x8f")==2,"the first and last lead bytes");
}
}

int main() {
  prefix();
  utf8();
  prompt_cache();
  draft_rate();
}

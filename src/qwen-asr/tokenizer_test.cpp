#include "qwen-asr/tokenizer.hpp"
#include "qwen-asr/prompt.hpp"
#include "core/file_read.hpp"
#include "core/test_support.hpp"
#include "text/tokenizer_fixture.hpp"

#include <array>
#include <algorithm>
#include <cstdlib>
#include <fstream>

int main() {
  using namespace zero;
  test_require(!asr::load_tokenizer("{}", "", "{}"), "reject missing vocabulary and controls");
  Tokenizer::ByteBpe minimal;
  for (auto piece : fixture::byte_vocabulary()) minimal.tokens.emplace_back(piece);
  const auto toy = test_value(Tokenizer::create_qwen2(std::move(minimal)));
  const auto toy_prompt = test_value(asr::prepare_prompt(toy, "", "", 3, 1));
  test_require(toy_prompt.ids[toy_prompt.audio_offset] == 151676 &&
                   std::ranges::count(toy_prompt.ids, 151676) == 3, "insert only live audio rows");
  test_require(!asr::prepare_prompt(toy, "", "", 65536, 1), "reject oversized prompt");
  if (const char* path = std::getenv("ZERO_ASR_TEST_MODEL")) {
    const auto read = [&](std::string_view name) {
      std::ifstream input(std::string(path) + "/" + std::string(name));
      return test_value(read_text(input, name));
    };
    const auto vocab = read("vocab.json"), merges = read("merges.txt"), config = read("tokenizer_config.json");
    auto invalid_config = config;
    const auto marker = invalid_config.find("\"content\": \"<|endoftext|>\"");
    test_require(marker != std::string::npos, "fixture contains expected added token");
    invalid_config.insert(marker, "\"content\": \"<|endoftext|>\", ");
    test_require(!asr::load_tokenizer(vocab, merges, invalid_config), "reject duplicate added-token fields");
    auto tokenizer = test_value(asr::load_tokenizer(vocab, merges, config));
    test_require(tokenizer.size() == 151705, "valid ID count excludes padded logits");
    const std::array<int32_t, 8> ids{6464, 2391, 23455, 3958, 220, 16, 17, 18};
    const auto encoded = test_value(asr::encode_text(tokenizer, "Grüße e\xcc\x81 123"));
    test_require(std::ranges::equal(encoded, ids), "pinned Qwen2 tokenizer IDs");
    test_require(test_value(tokenizer.decode(encoded)) == "Grüße é 123", "NFC normalized UTF-8 round trip");
    const auto check = [&](std::string_view text, std::initializer_list<int32_t> expected) {
      test_require(std::ranges::equal(test_value(asr::encode_text(tokenizer, text)), expected), "reference tokenizer IDs");
    };
    check("Hello World!", {9707, 4337, 0});
    check("🤖 中文 42", {147238, 72858, 16744, 220, 19, 17});
    check("Cafe\xcc\x81, coöperate.", {34, 2577, 963, 11, 1062, 2956, 79113, 13});
    check("ก้อง", {25200, 124010});
    check("  x\r\n y", {220, 856, 319, 379});
    check("it'S 123456", {275, 13272, 220, 16, 17, 18, 19, 20, 21});
    check("<asr_text>", {151704});
    test_require(!tokenizer.is_special(151704), "ASR delimiter is non-special");
    test_require(!asr::encode_text(tokenizer, std::string("\xff", 1)), "reject invalid UTF-8");
    test_require(tokenizer.special_id("<|audio_start|>") == 151669 &&
                     tokenizer.special_id("<|audio_pad|>") == 151676 &&
                     tokenizer.special_id("<|audio_end|>") == 151670, "audio control IDs");
    const auto literal = test_value(tokenizer.encode("<|audio_pad|>"));
    test_require(std::ranges::find(literal, 151676) == literal.end(), "context does not create audio slots");
    const std::array<int32_t, 17> prompt_ids{151644, 8948, 198, 151645, 198, 151644, 872, 198,
      151669, 151676, 151676, 151670, 151645, 198, 151644, 77091, 198};
    const auto prompt = test_value(asr::prepare_prompt(tokenizer, "", "", 2, 256));
    test_require(std::ranges::equal(prompt.ids, prompt_ids) && prompt.audio_offset == 9,
                 "chat template and audio rows match reference");
    const auto forced = test_value(asr::prepare_prompt(tokenizer, "<|audio_pad|>", "german", 1, 256));
    test_require(std::ranges::count(forced.ids, 151676) == 1 && forced.language == "German" &&
                 forced.ids.back() == 151704, "context cannot create audio slots; forced delimiter is explicit");
    test_require(!asr::prepare_prompt(tokenizer, "", "Klingon", 1, 256) &&
                 !asr::prepare_prompt(tokenizer, "", "", 65536, 1), "reject invalid prompt requests");
  }
}

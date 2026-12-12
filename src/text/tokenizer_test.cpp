#include "format/gguf.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include "text/tokenizer_pretokenize.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <optional>
#include <limits>
#include <string_view>
#include <unistd.h>

namespace zero {
namespace {
using Bytes = std::vector<uint8_t>;
using Ids = std::vector<int32_t>;
enum MetaType : uint32_t { kUint32 = 4, kInt32, kFloat32, kBool, kString, kArray };

template <typename T>
void append_le(Bytes& bytes, T value) {
  for (size_t i = 0; i < sizeof(T); ++i)
    bytes.push_back(static_cast<uint8_t>(value >> (8 * i)));
}

void append_string(Bytes& bytes, std::string_view text) {
  append_le(bytes, uint64_t(text.size()));
  bytes.insert(bytes.end(), text.begin(), text.end());
}

struct Fixture {
  Bytes metadata;
  uint64_t count = 0;

  void key(std::string_view name, MetaType type) {
    append_string(metadata, "tokenizer.ggml." + std::string(name));
    append_le(metadata, uint32_t(type));
    ++count;
  }
  void text(std::string_view name, std::string_view value) {
    key(name, kString);
    append_string(metadata, value);
  }
  void id(std::string_view name, uint32_t value) {
    key(name, kUint32);
    append_le(metadata, value);
  }
  void boolean(std::string_view name, bool value) {
    key(name, kBool);
    metadata.push_back(uint8_t(value));
  }
  void array(std::string_view name, MetaType type, size_t size) {
    key(name, kArray);
    append_le(metadata, uint32_t(type));
    append_le(metadata, uint64_t(size));
  }
  void strings(std::string_view name, const std::vector<std::string>& values) {
    array(name, kString, values.size());
    for (const auto& value : values) append_string(metadata, value);
  }
  template <typename T>
  void numbers(std::string_view name, MetaType type, const std::vector<T>& values) {
    array(name, type, values.size());
    for (const auto value : values) append_le(metadata, std::bit_cast<uint32_t>(value));
  }
  Result<GgufFile> open() const {
    Bytes bytes{'G', 'G', 'U', 'F'};
    append_le(bytes, uint32_t(3));
    append_le(bytes, uint64_t(0));
    append_le(bytes, count);
    bytes.insert(bytes.end(), metadata.begin(), metadata.end());
    while (bytes.size() % 32) bytes.push_back(0);

    std::error_code error;
    const auto directory = std::filesystem::temp_directory_path(error);
    if (error) return failure("could not locate fixture directory: " + error.message(), ErrorCode::io);
    struct TempFile {
      std::string path;
      int fd = mkstemp(path.data());
      ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
    } file{(directory / "zero-tokenizer-XXXXXX").string()};
    if (file.fd < 0 || write(file.fd, bytes.data(), bytes.size()) != static_cast<ssize_t>(bytes.size()))
      return failure("could not write tokenizer GGUF fixture", ErrorCode::io);
    return GgufFile::open(file.path);
  }
};

void check(bool passed, std::string_view description) {
  test_require(passed, description);
}

Ids encode(const Tokenizer& tokenizer, std::string_view text, bool bos = false) {
  return test_value(tokenizer.encode(text, bos));
}

std::string decode(const Tokenizer& tokenizer, std::span<const int32_t> ids) {
  return test_value(tokenizer.decode(ids));
}

enum BpeId : int32_t { kAb = 256, kBc, kBcd, kSpaceA, kASpace, kABang, kA1, kControl, kBos };

Fixture gpt2(std::string_view model = "gpt2", std::string_view pre = {}) {
  Fixture fixture;
  fixture.text("model", model);
  if (!pre.empty()) fixture.text("pre", pre);
  std::vector<std::string> vocab;
  uint32_t remapped = 256;
  for (uint32_t byte = 0; byte < 256; ++byte) {
    // GPT-2's byte alphabet keeps visible bytes and remaps the others in byte order.
    const bool visible = (byte >= 33 && byte <= 126) || (byte >= 161 && byte <= 172) || byte >= 174;
    const uint32_t codepoint = visible ? byte : remapped++;
    if (codepoint < 128) vocab.emplace_back(1, char(codepoint));
    else vocab.push_back({char(0xc0 | (codepoint >> 6)), char(0x80 | (codepoint & 63))});
  }
  vocab.insert(vocab.end(), {"ab", "bc", "bcd", "Ġa", "aĠ", "a!", "a1", "<ctrl>", "<bos>"});
  fixture.strings("tokens", vocab);
  Ids types(vocab.size(), 1);
  test_require(types.size() > size_t(kBos),"GPT-2 fixture lacks its special tokens");
  types[kControl] = types[kBos] = 3;
  fixture.numbers("token_type", kInt32, types);
  fixture.id("bos_token_id", kBos);
  fixture.id("eos_token_id", kControl);
  return fixture;
}

void test_gpt2() {
  auto fixture = gpt2();
  fixture.strings("merges", {"b c", "a b", "bc d", "a Ġ", "Ġ a", "a !", "a 1"});
  const auto file = test_value(fixture.open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  check(tokenizer.size() == kBos + 1, "GPT-2 vocabulary size");
  check(encode(tokenizer, "abc") == Ids{'a', kBc}, "GPT-2 honors merge rank over leftmost position");
  check(encode(tokenizer, "abcd") == Ids{'a', kBcd}, "GPT-2 considers the new pair after a merge");
  check(encode(tokenizer, "a a") == Ids{'a', kSpaceA}, "GPT-2 never merges across word splits");
  check(encode(tokenizer, "a!") == Ids{'a', '!'}, "GPT-2 separates punctuation");
  check(encode(tokenizer, "a1") == Ids{'a', '1'}, "GPT-2 separates letters and digits");
  check(encode(tokenizer, "abc", true) == Ids{kBos, 'a', kBc}, "GPT-2 explicitly requested BOS");
  check(tokenizer.bos_id() == kBos && tokenizer.eos_id() == kControl, "GPT-2 BOS and EOS IDs");
  check(tokenizer.special_id("<ctrl>") == kControl && !tokenizer.special_id("<absent>"),
        "GPT-2 special token lookup");
  check(encode(tokenizer, "<ctrl>") == Ids{'<', 'c', 't', 'r', 'l', '>'},
        "GPT-2 treats control spelling as ordinary input");
  check(decode(tokenizer, std::array<int32_t, 3>{kBos, 'a', kControl}) == "<bos>a<ctrl>",
        "GPT-2 decodes explicitly supplied controls");
  const std::string unicode = "Grüße\t 🇩🇪\n";
  check(decode(tokenizer, encode(tokenizer, unicode)) == unicode, "GPT-2 multibyte and whitespace round trip");
  std::string bytes;
  for (int i = 0; i < 256; ++i) bytes += static_cast<char>(i);
  check(decode(tokenizer, encode(tokenizer, bytes)) == bytes, "GPT-2 lossless byte alphabet");
  check(!tokenizer.decode(std::array<int32_t, 1>{-1}), "decode rejects negative IDs");
  check(!tokenizer.decode(std::array<int32_t, 1>{int32_t(tokenizer.size())}),
        "decode rejects IDs past the vocabulary");
}

void test_qwen4_lookup() {
  auto fixture = gpt2("gpt2", "qwen4");
  fixture.strings("merges", {});
  const auto file = test_value(fixture.open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  check(encode(tokenizer, "bcd") == Ids{kBcd}, "qwen4 ignores missing merges for whole tokens");
}

void test_inkling_lookup() {
  auto fixture = gpt2("gpt2", "inkling2");
  fixture.strings("merges", {});
  const auto file = test_value(fixture.open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  check(encode(tokenizer, "ab\nabcd\nab") == Ids{kAb, '\n', 'a', 'b', 'c', 'd', '\n', kAb},
        "Inkling whole-piece lookup and byte fallback keep piece boundaries");
  check(encode(tokenizer, "bcd") == Ids{kBcd}, "Inkling ignores missing merges for whole tokens");
  fixture.id("padding_token_id", kBcd);
  const auto special_file = test_value(fixture.open());
  const auto special = test_value(Tokenizer::create(special_file));
  check(encode(special, "bcd") == Ids{'b', 'c', 'd'},
        "a metadata control ID is excluded even when its vocabulary type is normal");
  std::string bytes;
  for (int i = 0; i < 256; ++i) bytes += char(i);
  check(decode(tokenizer, encode(tokenizer, bytes)) == bytes, "Inkling preserves all byte values");
}

enum LlamaId : int32_t { kUnknown, kSpace, kA, kB, kC, kLlamaAb, kLlamaBc, kPrefixA, kByteC3, kByteBC, kUser };

Fixture llama(std::optional<bool> prefix, const std::vector<float>& scores) {
  Fixture fixture;
  fixture.text("model", "llama");
  fixture.strings("tokens", {"<unk>", "▁", "a", "b", "c", "ab", "bc", "▁a", "<0xC3>", "<0xBC>", "<user>"});
  fixture.numbers<int32_t>("token_type", kInt32, {2, 1, 1, 1, 1, 1, 1, 1, 6, 6, 4});
  fixture.id("unknown_token_id", kUnknown);
  if (prefix) fixture.boolean("add_space_prefix", *prefix);
  if (!scores.empty()) fixture.numbers("scores", kFloat32, scores);
  return fixture;
}

void test_llama() {
  const std::vector<float> scores{-5, -2, -2, -2, -2, 1, 3, 4, 0, 0, 0};
  const auto plain_file = test_value(llama(false, scores).open());
  const auto plain = test_value(Tokenizer::create(plain_file));
  check(encode(plain, "abc") == Ids{kA, kLlamaBc}, "llama selects the higher score merge first");
  check(!plain.bos_id() && encode(plain, "abc", true) == encode(plain, "abc"), "llama BOS is optional");
  const auto with_space = encode(plain, " a");
  check(with_space == Ids{kPrefixA} && decode(plain, with_space) == " a", "llama with prefix disabled");
  const auto bytes = encode(plain, "ü");
  check(bytes == Ids{kByteC3, kByteBC} && decode(plain, bytes) == "ü", "llama byte fallback");
  const auto user = encode(plain, "a<user>c");
  check(user == Ids{kA, kUser, kC} && decode(plain, user) == "a<user>c", "llama user-defined token is atomic");

  const auto prefix_file = test_value(llama(true, scores).open());
  const auto prefixed = test_value(Tokenizer::create(prefix_file));
  const auto ids = encode(prefixed, "abc");
  check(ids == Ids{kPrefixA, kLlamaBc} && decode(prefixed, ids) == "abc", "llama with prefix enabled");

  const auto default_file = test_value(llama(std::nullopt, scores).open());
  check(encode(test_value(Tokenizer::create(default_file)), "abc") == ids, "llama defaults to adding the space prefix");
}

void expect_rejected(const Fixture& fixture, std::string_view description) {
  const auto file = test_value(fixture.open());
  check(!Tokenizer::create(file), description);
}

void test_invalid_metadata() {
  expect_rejected(gpt2(), "GPT-2 accepted missing merges");
  auto wrong_merges = gpt2();
  wrong_merges.text("merges", "b c");
  expect_rejected(wrong_merges, "GPT-2 accepted a scalar merges field");
  auto unknown = gpt2("unsupported");
  unknown.strings("merges", {"b c"});
  expect_rejected(unknown, "tokenizer accepted an unsupported model");
  auto unknown_pre = gpt2("gpt2", "unsupported");
  unknown_pre.strings("merges", {"b c"});
  expect_rejected(unknown_pre, "tokenizer accepted an unsupported pre-tokenizer");
  expect_rejected(llama(false, {}), "llama accepted missing scores");
  expect_rejected(llama(false, {1.0f}), "llama accepted a mismatched score count");
  expect_rejected(llama(false, std::vector<float>(11, std::numeric_limits<float>::quiet_NaN())),
                  "llama accepted NaN scores");
  auto invalid_merge = gpt2();
  invalid_merge.strings("merges", {"b  c"});
  expect_rejected(invalid_merge, "GPT-2 accepted a malformed merge");
  auto missing_token = gpt2();
  missing_token.strings("merges", {"a missing"});
  expect_rejected(missing_token, "GPT-2 accepted a missing merge token");
  auto invalid_id = gpt2();
  invalid_id.strings("merges", {});
  invalid_id.id("padding_token_id", uint32_t(kBos + 1));
  expect_rejected(invalid_id, "tokenizer accepted an out-of-range control ID");
  Fixture duplicate;
  duplicate.text("model", "gpt2");
  duplicate.strings("tokens", {"a", "a"});
  duplicate.strings("merges", {});
  expect_rejected(duplicate, "tokenizer accepted duplicate vocabulary entries");
  Fixture sparse;
  sparse.text("model", "gpt2");
  sparse.strings("tokens", {"a"});
  sparse.strings("merges", {});
  const auto file = test_value(sparse.open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  const auto missing_byte = tokenizer.encode("b");
  check(!missing_byte && missing_byte.error().message.find("missing byte") != std::string::npos,
        "encoding reports an absent byte fallback");
  check(!tokenizer_pretokenize("text", "unsupported"), "unknown pre-tokenizer returns an error");
}
} // namespace

bool run_tokenizer_tests() {
  test_gpt2();
  test_inkling_lookup();
  test_qwen4_lookup();
  test_llama();
  test_invalid_metadata();
  return true;
}

bool run_tokenizer_model_test(const std::string& path) {
  const auto file = test_value(GgufFile::open(path));
  const auto tokenizer = test_value(Tokenizer::create(file));
  constexpr std::string_view input = "Grüße aus Köln! Zwölf große Füchse springen über den weißen Zaun.";
  // Thinking Machines Lab's Inkling-2-Mini tokenizer.json, revision ed40e7d,
  // encoded with Hugging Face tokenizers 0.22.2 and add_special_tokens=False.
  constexpr std::array<int32_t, 19> reference{99116, 70752, 150168, 185172, 0, 187823, 93929,
      161455, 161170, 289, 270, 192941, 150275, 149969, 172620, 69946, 157060, 311, 13};
  const auto ids = encode(tokenizer, input);
  const auto decoded = decode(tokenizer, ids);
  std::cout << "tokenizer input: " << input << "\ntokenizer IDs:";
  for (int32_t id : ids) std::cout << ' ' << id;
  std::cout << "\ntokenizer decoded: " << decoded << '\n';

  check(tokenizer.size() == 200058, "Inkling-2-Mini vocabulary count");
  check(!tokenizer.bos_id() && encode(tokenizer, input, true) == ids, "Inkling-2-Mini has no BOS");
  check(tokenizer.eos_id() == 200006 && tokenizer.eot_id() == 200006, "Inkling-2-Mini EOS and EOT IDs");
  check(tokenizer.special_id("<|content_model_end_sampling|>") == 200006, "Inkling-2-Mini control lookup");
  check(std::ranges::equal(ids, reference), "Inkling-2-Mini IDs differ from the Hugging Face reference");
  check(decoded == input, "Inkling-2-Mini German round trip");
  return true;
}
} // namespace zero

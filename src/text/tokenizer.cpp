#include "text/tokenizer.hpp"
#include "core/startup_trace.hpp"

#include "format/gguf.hpp"
#include "text/tokenizer_pretokenize.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <limits>
#include <queue>

namespace zero {
namespace {

constexpr int32_t kNormal = 1, kUnknown = 2, kControl = 3, kUserDefined = 4, kByte = 6;
constexpr auto kNoSymbol = std::numeric_limits<size_t>::max();
constexpr std::string_view kSpaceMarker = "▁";

struct ByteAlphabet {
  std::array<std::string, 256> pieces;
  std::array<int16_t, 324> bytes;

  ByteAlphabet() {
    bytes.fill(-1);
    unsigned escaped = 256;
    for (unsigned byte = 0; byte < 256; ++byte) {
      const bool visible = (byte >= 33 && byte <= 126) || (byte >= 161 && byte <= 172) ||
                           byte >= 174;
      const auto codepoint = visible ? byte : escaped++;
      if (codepoint < 128) pieces[byte] += char(codepoint);
      else {
        pieces[byte] += char(0xc0 | (codepoint >> 6));
        pieces[byte] += char(0x80 | (codepoint & 0x3f));
      }
      bytes[codepoint] = static_cast<int16_t>(byte);
    }
  }
};

const ByteAlphabet& byte_alphabet() {
  static const ByteAlphabet alphabet;
  return alphabet;
}

uint64_t pair_key(int32_t left, int32_t right) {
  return (uint64_t(uint32_t(left)) << 32) | uint32_t(right);
}

size_t utf8_width(std::string_view text) {
  const auto lead = static_cast<unsigned char>(text.front());
  const size_t width = lead >= 0xc2 && lead < 0xe0 ? 2 :
                       lead >= 0xe0 && lead < 0xf0 ? 3 :
                       lead >= 0xf0 && lead <= 0xf4 ? 4 : 1;
  if (width > text.size()) return 1;
  for (size_t i = 1; i < width; ++i)
    if ((static_cast<unsigned char>(text[i]) & 0xc0) != 0x80) return 1;
  if (width > 1) {
    const auto second = static_cast<unsigned char>(text[1]);
    if ((lead == 0xe0 && second < 0xa0) || (lead == 0xed && second >= 0xa0) ||
        (lead == 0xf0 && second < 0x90) || (lead == 0xf4 && second >= 0x90))
      return 1;
  }
  return width;
}

std::optional<unsigned char> byte_token(std::string_view token) {
  if (token.size() != 6 || !token.starts_with("<0x") || token.back() != '>') return std::nullopt;
  unsigned byte = 0;
  const char* end = token.data() + 5;
  const auto [ptr, ec] = std::from_chars(token.data() + 3, end, byte, 16);
  if (ec != std::errc{} || ptr != end) return std::nullopt;
  return static_cast<unsigned char>(byte);
}

void decode_bpe_piece(std::string_view piece, std::string& text) {
  const auto& bytes = byte_alphabet().bytes;
  while (!piece.empty()) {
    const size_t width = utf8_width(piece);
    auto codepoint = static_cast<unsigned char>(piece.front()) + 0u;
    if (width == 2)
      codepoint = ((codepoint & 0x1fu) << 6) | (static_cast<unsigned char>(piece[1]) & 0x3fu);
    if (width <= 2 && codepoint < bytes.size() && bytes[codepoint] >= 0)
      text += char(bytes[codepoint]);
    else
      text.append(piece.substr(0, width));
    piece.remove_prefix(width);
  }
}

struct Symbol {
  size_t begin, end;
  int32_t id;
  bool locked = false;
  size_t previous = kNoSymbol, next = kNoSymbol;
};

struct Rule { int32_t id; double priority; };
struct Candidate {
  size_t left, right, left_end, right_end;
  Rule rule;
  bool operator<(const Candidate& other) const {
    if (rule.priority != other.rule.priority) return rule.priority < other.rule.priority;
    return left > other.left;
  }
};

// Both BPE variants use the same adjacency queue. End offsets invalidate
// candidates whose neighboring symbols grew, even if their indices survived.
template <typename FindRule>
void merge_symbols(std::vector<Symbol>& symbols, FindRule find_rule) {
  std::priority_queue<Candidate> queue;
  const auto offer = [&](size_t left) {
    if (left == kNoSymbol || symbols[left].next == kNoSymbol) return;
    const size_t right = symbols[left].next;
    const auto& a = symbols[left];
    const auto& b = symbols[right];
    if (!a.locked && !b.locked)
      if (const auto rule = find_rule(a, b))
        queue.push({left, right, a.end, b.end, *rule});
  };
  for (size_t i = 0; i < symbols.size(); ++i) {
    if (i) symbols[i].previous = i - 1;
    if (i + 1 < symbols.size()) symbols[i].next = i + 1;
    offer(i);
  }
  while (!queue.empty()) {
    const auto candidate = queue.top();
    queue.pop();
    auto& a = symbols[candidate.left];
    auto& b = symbols[candidate.right];
    if (a.next != candidate.right || a.end != candidate.left_end || b.end != candidate.right_end)
      continue;
    a.end = b.end;
    a.id = candidate.rule.id;
    a.next = b.next;
    b.next = kNoSymbol;
    if (a.next != kNoSymbol) symbols[a.next].previous = candidate.left;
    offer(a.previous);
    offer(candidate.left);
  }
}

} // namespace

Result<Tokenizer> Tokenizer::create(const GgufFile& file) {
  StartupScope startup("Build tokenizer and vocabulary");
  Tokenizer tokenizer;
  ZERO_CHECK(tokenizer.initialize(file));
  return tokenizer;
}

Result<Tokenizer> Tokenizer::create_qwen2(ByteBpe source) {
  if (source.tokens.empty() || source.tokens.size() > size_t(std::numeric_limits<int32_t>::max()) ||
      source.merges.size() > std::numeric_limits<uint32_t>::max())
    return failure("invalid Qwen2 tokenizer vocabulary or merges");
  Tokenizer tokenizer;
  tokenizer.bpe_ = true;
  tokenizer.pre_ = "qwen2";
  tokenizer.owned_tokens_ = std::make_shared<const std::vector<std::string>>(std::move(source.tokens));
  tokenizer.tokens_.reserve(tokenizer.owned_tokens_->size());
  for (const auto& token : *tokenizer.owned_tokens_) tokenizer.tokens_.push_back(token);
  tokenizer.types_.assign(tokenizer.tokens_.size(), kNormal);
  tokenizer.ids_.reserve(tokenizer.tokens_.size());
  for (size_t i = 0; i < tokenizer.tokens_.size(); ++i)
    if (!tokenizer.ids_.emplace(tokenizer.tokens_[i], static_cast<int32_t>(i)).second)
      return failure("duplicate Qwen2 tokenizer token at index " + std::to_string(i));
  for (const auto id : source.special_ids) {
    if (id < 0 || size_t(id) >= tokenizer.tokens_.size()) return failure("Qwen2 special ID out of range");
    const auto spelling = tokenizer.tokens_[size_t(id)];
    tokenizer.special_.emplace(spelling, id);
  }
  for (const auto id : source.added_ids) {
    if (id < 0 || size_t(id) >= tokenizer.tokens_.size() || tokenizer.tokens_[size_t(id)].empty() ||
        tokenizer.special_.contains(tokenizer.tokens_[size_t(id)]))
      return failure("Qwen2 added ID is invalid");
    tokenizer.added_ids_.push_back(id);
  }
  for (auto id : {source.bos, source.eos, source.pad})
    if (id && (*id < 0 || size_t(*id) >= tokenizer.tokens_.size() ||
               !tokenizer.special_.contains(tokenizer.tokens_[size_t(*id)])))
      return failure("Qwen2 named special ID is invalid");
  tokenizer.bos_ = source.bos;
  tokenizer.eos_ = source.eos;
  tokenizer.pad_ = source.pad;
  for (const auto& [spelling, id] : tokenizer.special_) {
    if (!spelling.empty()) tokenizer.special_prefix_[static_cast<unsigned char>(spelling.front())].push_back(spelling);
  }
  for (auto& candidates : tokenizer.special_prefix_)
    std::ranges::sort(candidates, std::greater{}, &std::string_view::size);
  for (const auto& [name, id] : {std::pair{"bos_token", source.bos}, {"eos_token", source.eos},
                                  {"pad_token", source.pad}})
    if (id) tokenizer.named_tokens_.emplace_back(name, tokenizer.tokens_[size_t(*id)]);
  tokenizer.byte_ids_.fill(-1);
  for (unsigned byte = 0; byte < tokenizer.byte_ids_.size(); ++byte)
    tokenizer.byte_ids_[byte] = tokenizer.normal_id(byte_alphabet().pieces[byte]);
  tokenizer.merges_.reserve(source.merges.size());
  std::string joined;
  for (size_t i = 0; i < source.merges.size(); ++i) {
    const std::string_view entry = source.merges[i];
    const size_t split = entry.find(' ');
    if (split == std::string_view::npos || split == 0 || split + 1 == entry.size() ||
        entry.find(' ', split + 1) != std::string_view::npos)
      return failure("invalid Qwen2 BPE merge at index " + std::to_string(i));
    const auto left = entry.substr(0, split), right = entry.substr(split + 1);
    joined.assign(left);
    joined.append(right);
    const auto a = tokenizer.normal_id(left), b = tokenizer.normal_id(right), id = tokenizer.normal_id(joined);
    if (a < 0 || b < 0 || id < 0)
      return failure("Qwen2 BPE merge references missing token at index " + std::to_string(i));
    tokenizer.merges_.try_emplace(pair_key(a, b), Merge{id, static_cast<uint32_t>(i)});
  }
  return tokenizer;
}

Status Tokenizer::initialize(const GgufFile& file) {
  const auto& metadata = file.metadata();
  const auto find = [&](const std::string& key) -> const GgufMetadata* {
    const auto it = metadata.find(key);
    return it == metadata.end() ? nullptr : &it->second;
  };
  const auto* model = find("tokenizer.ggml.model");
  if (!model || model->type != GgufMetadata::String) return failure("missing GGUF tokenizer model");
  bpe_ = model->text == "gpt2";
  if (!bpe_ && model->text != "llama")
    return failure("unsupported GGUF tokenizer model: " + std::string(model->text));
  if (const auto* pre = find("tokenizer.ggml.pre")) {
    if (pre->type != GgufMetadata::String) return failure("invalid GGUF pre-tokenizer type");
    pre_ = pre->text;
  }
  if (bpe_) { ZERO_CHECK(tokenizer_pretokenize({}, pre_)); }
  const auto* tokens = find("tokenizer.ggml.tokens");
  if (!tokens || tokens->type != GgufMetadata::Array || tokens->array_type != GgufMetadata::String || tokens->strings.empty() ||
      tokens->strings.size() > size_t(std::numeric_limits<int32_t>::max()))
    return failure("invalid GGUF tokenizer vocabulary");
  tokens_ = tokens->strings;
  types_.assign(tokens_.size(), kNormal);
  if (const auto* types = find("tokenizer.ggml.token_type")) {
    if (types->type != GgufMetadata::Array || types->array_type != GgufMetadata::I32 || types->array_size != tokens_.size())
      return failure("invalid GGUF tokenizer token types");
    for (size_t i = 0; i < types_.size(); ++i) {
      ZERO_ASSIGN(type, types->int32_at(i));
      types_[i] = type;
    }
  }
  ids_.reserve(tokens_.size());
  byte_ids_.fill(-1);
  for (size_t i = 0; i < tokens_.size(); ++i) {
    const auto id = static_cast<int32_t>(i);
    if (!ids_.emplace(tokens_[i], id).second)
      return failure("duplicate GGUF tokenizer token at index " + std::to_string(i));
    if (types_[i] == kUnknown || types_[i] == kControl || types_[i] == kUserDefined)
      special_.emplace(tokens_[i], id);
    if (types_[i] == kUnknown && !unk_) unk_ = id;
    if (types_[i] == kUserDefined && !tokens_[i].empty()) user_defined_.push_back(id);
    if (types_[i] == kByte)
      if (const auto byte = byte_token(tokens_[i])) byte_ids_[*byte] = id;
  }

  std::optional<int32_t> sep, cls, mask;
  for (const auto& [key, value] : metadata) {
    if (!key.starts_with("tokenizer.ggml.") || !key.ends_with("_token_id")) continue;
    const bool unsigned_id = value.type == GgufMetadata::U32 || value.type == GgufMetadata::U64;
    const bool signed_id = value.type == GgufMetadata::I32 || value.type == GgufMetadata::I64;
    if ((!unsigned_id && !signed_id) || (signed_id && value.signed_integer < 0))
      return failure("invalid GGUF tokenizer ID: " + key);
    const auto raw = unsigned_id ? value.integer : uint64_t(value.signed_integer);
    if (raw >= tokens_.size()) return failure("GGUF tokenizer ID out of range: " + key);
    const auto id = static_cast<int32_t>(raw);
    special_.emplace(tokens_[size_t(id)], id);
    if (key == "tokenizer.ggml.bos_token_id") bos_ = id;
    else if (key == "tokenizer.ggml.eos_token_id") eos_ = id;
    else if (key == "tokenizer.ggml.padding_token_id") pad_ = id;
    else if (key == "tokenizer.ggml.unknown_token_id") unk_ = id;
    else if (key == "tokenizer.ggml.separator_token_id" ||
             (key == "tokenizer.ggml.seperator_token_id" && !sep)) sep = id;
    else if (key == "tokenizer.ggml.cls_token_id") cls = id;
    else if (key == "tokenizer.ggml.mask_token_id") mask = id;
  }

  for (const auto& [spelling, id] : special_) {
    if (!spelling.empty()) special_prefix_[static_cast<unsigned char>(spelling.front())].push_back(spelling);
  }
  for (auto& candidates : special_prefix_)
    std::ranges::sort(candidates, std::greater{}, &std::string_view::size);
  for (const auto& [name, id] : {std::pair{"bos_token", bos_}, {"eos_token", eos_},
                                  {"pad_token", pad_}, {"unk_token", unk_}, {"sep_token", sep},
                                  {"cls_token", cls}, {"mask_token", mask}})
    if (id) named_tokens_.emplace_back(name, tokens_[size_t(*id)]);

  if (bpe_) {
    for (unsigned byte = 0; byte < byte_ids_.size(); ++byte) {
      const auto id = normal_id(byte_alphabet().pieces[byte]);
      if (id >= 0) byte_ids_[byte] = id;
    }
    const auto* merges = find("tokenizer.ggml.merges");
    if (!merges || merges->type != GgufMetadata::Array || merges->array_type != GgufMetadata::String ||
        merges->strings.size() > std::numeric_limits<uint32_t>::max())
      return failure("missing or invalid GGUF tokenizer merges");
    merges_.reserve(merges->strings.size());
    std::string joined;
    for (size_t i = 0; i < merges->strings.size(); ++i) {
      const auto entry = merges->strings[i];
      const size_t split = entry.find(' ');
      if (split == std::string_view::npos || split == 0 || split + 1 == entry.size() ||
          entry.find(' ', split + 1) != std::string_view::npos)
        return failure("invalid GGUF BPE merge at index " + std::to_string(i));
      const auto left = entry.substr(0, split), right = entry.substr(split + 1);
      joined.assign(left);
      joined.append(right);
      const int32_t a = normal_id(left), b = normal_id(right), id = normal_id(joined);
      if (a < 0 || b < 0 || id < 0)
        return failure("GGUF BPE merge references missing token at index " + std::to_string(i));
      merges_.try_emplace(pair_key(a, b), Merge{id, static_cast<uint32_t>(i)});
    }
  } else {
    const auto* scores = find("tokenizer.ggml.scores");
    if (!scores || scores->type != GgufMetadata::Array || scores->array_type != GgufMetadata::F32 ||
        scores->array_size != tokens_.size())
      return failure("missing or invalid GGUF SentencePiece scores");
    scores_.reserve(tokens_.size());
    for (size_t i = 0; i < tokens_.size(); ++i) {
      ZERO_ASSIGN(score, scores->float32_at(i));
      if (std::isnan(score)) return failure("invalid GGUF SentencePiece token score");
      scores_.push_back(score);
    }
    const auto* prefix = find("tokenizer.ggml.add_space_prefix");
    if (prefix && prefix->type != GgufMetadata::Bool) return failure("invalid GGUF SentencePiece space prefix");
    add_space_prefix_ = !prefix || prefix->boolean;
    std::stable_sort(user_defined_.begin(), user_defined_.end(), [&](int32_t a, int32_t b) {
      return tokens_[size_t(a)].size() > tokens_[size_t(b)].size();
    });
  }
  return {};
}

std::string_view Tokenizer::match_special(std::string_view text, bool include_trailing_prefix) const {
  if (!text.empty()) {
    const auto& candidates = special_prefix_[static_cast<unsigned char>(text.front())];
    for (auto spelling : candidates)
      if (text.starts_with(spelling)) return spelling;
    if (include_trailing_prefix && std::ranges::any_of(candidates, [&](auto s) { return s.starts_with(text); }))
      return text;
  }
  return {};
}

std::optional<int32_t> Tokenizer::special_id(std::string_view piece) const {
  const auto found = special_.find(piece);
  return found == special_.end() ? std::nullopt : std::optional{found->second};
}

int32_t Tokenizer::normal_id(std::string_view piece) const {
  const auto found = ids_.find(piece);
  return found == ids_.end() || types_[size_t(found->second)] != kNormal || special_.contains(piece)
      ? -1 : found->second;
}

Result<int32_t> Tokenizer::byte_id(unsigned char byte) const {
  if (byte_ids_[byte] >= 0) return byte_ids_[byte];
  if (unk_) return *unk_;
  return failure("GGUF tokenizer is missing byte " + std::to_string(byte));
}

Result<std::vector<int32_t>> Tokenizer::encode(std::string_view text, bool add_bos) const {
  std::vector<int32_t> ids;
  if (add_bos && bos_) ids.push_back(*bos_);
  while (!text.empty() && !added_ids_.empty()) {
    size_t pos = text.size(), length = 0;
    int32_t match = -1;
    for (const auto id : added_ids_) {
      const auto spelling = tokens_[size_t(id)];
      const auto found = text.find(spelling);
      if (found != std::string_view::npos && (found < pos || (found == pos && spelling.size() > length))) {
        pos = found;
        length = spelling.size();
        match = id;
      }
    }
    if (match < 0) break;
    if (pos) ZERO_CHECK(encode_bpe(text.substr(0, pos), ids));
    ids.push_back(match);
    text.remove_prefix(pos + length);
  }
  if (!text.empty()) {
    if (bpe_) { ZERO_CHECK(encode_bpe(text, ids)); }
    else { ZERO_CHECK(encode_spm(text, ids)); }
  }
  return ids;
}

Status Tokenizer::encode_bpe(std::string_view text, std::vector<int32_t>& ids) const {
  const auto& alphabet = byte_alphabet().pieces;
  ZERO_ASSIGN(pieces, tokenizer_pretokenize(text, pre_));
  for (const auto piece : pieces) {
    if (pre_ == "qwen4") {
      // These tokenizers accept a whole pre-token from the vocabulary
      // before applying pair ranks, matching their ignore_merges setting.
      std::string encoded;
      for (char byte : piece) encoded += alphabet[static_cast<unsigned char>(byte)];
      if (const int32_t id = normal_id(encoded); id >= 0) {
        ids.push_back(id);
        continue;
      }
    }
    std::vector<Symbol> symbols;
    symbols.reserve(piece.size());
    for (size_t i = 0; i < piece.size(); ++i) {
      ZERO_ASSIGN(id, byte_id(static_cast<unsigned char>(piece[i])));
      symbols.push_back({i, i + 1, id});
    }
    merge_symbols(symbols, [&](const Symbol& a, const Symbol& b) -> std::optional<Rule> {
      const auto found = merges_.find(pair_key(a.id, b.id));
      if (found == merges_.end()) return std::nullopt;
      return Rule{found->second.id, -double(found->second.rank)};
    });
    for (auto i = size_t{0}; i < symbols.size(); i = symbols[i].next) ids.push_back(symbols[i].id);
  }
  return {};
}

Status Tokenizer::encode_spm(std::string_view text, std::vector<int32_t>& ids) const {
  std::string normalized;
  std::vector<Symbol> symbols;
  const auto append_piece = [&](std::string_view piece, int32_t id, bool locked = false) {
    const size_t begin = normalized.size();
    normalized.append(piece);
    symbols.push_back({begin, normalized.size(), id, locked});
  };
  if (add_space_prefix_) append_piece(kSpaceMarker, normal_id(kSpaceMarker));
  while (!text.empty()) {
    const auto user = std::find_if(user_defined_.begin(), user_defined_.end(), [&](int32_t id) {
      return text.starts_with(tokens_[size_t(id)]);
    });
    if (user != user_defined_.end()) {
      append_piece(tokens_[size_t(*user)], *user, true);
      text.remove_prefix(tokens_[size_t(*user)].size());
    } else {
      const auto width = utf8_width(text);
      const auto piece = text.front() == ' ' ? kSpaceMarker : text.substr(0, width);
      append_piece(piece, normal_id(piece));
      text.remove_prefix(width);
    }
  }
  const std::string_view source = normalized;
  merge_symbols(symbols, [&](const Symbol& a, const Symbol& b) -> std::optional<Rule> {
    const int32_t id = normal_id(source.substr(a.begin, b.end - a.begin));
    if (id < 0) return std::nullopt;
    return Rule{id, scores_[size_t(id)]};
  });
  for (auto i = size_t{0}; i < symbols.size(); i = symbols[i].next) {
    const auto& symbol = symbols[i];
    if (symbol.id >= 0) ids.push_back(symbol.id);
    else {
      for (char byte : source.substr(symbol.begin, symbol.end - symbol.begin)) {
        ZERO_ASSIGN(id, byte_id(static_cast<unsigned char>(byte)));
        ids.push_back(id);
      }
    }
  }
  return {};
}

Result<std::string> Tokenizer::decode(std::span<const int32_t> ids) const {
  std::string text, normalized;
  bool strip_prefix = add_space_prefix_;
  const auto flush_spm = [&] {
    if (normalized.empty()) return;
    std::string_view piece = normalized;
    if (strip_prefix && piece.starts_with(kSpaceMarker)) piece.remove_prefix(kSpaceMarker.size());
    strip_prefix = false;
    for (size_t space; (space = piece.find(kSpaceMarker)) != std::string_view::npos;) {
      text.append(piece.substr(0, space));
      text += ' ';
      piece.remove_prefix(space + kSpaceMarker.size());
    }
    text.append(piece);
    normalized.clear();
  };
  for (int32_t id : ids) {
    if (id < 0 || size_t(id) >= tokens_.size()) return failure("GGUF tokenizer ID out of range");
    const auto piece = tokens_[size_t(id)];
    if (special_.contains(piece)) {
      flush_spm();
      text.append(piece);
      if (types_[size_t(id)] == kUserDefined) strip_prefix = false;
      continue;
    }
    if (types_[size_t(id)] == kByte) {
      if (const auto byte = byte_token(piece)) {
        (bpe_ ? text : normalized) += char(*byte);
        continue;
      }
    }
    if (bpe_) decode_bpe_piece(piece, text);
    else normalized.append(piece);
  }
  flush_spm();
  return text;
}

} // namespace zero

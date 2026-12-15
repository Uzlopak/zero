#include "serve/grammar.hpp"

namespace zero::serve {
namespace {
struct Bytes { const char* data; size_t size; };
using Words = void (*)(void*, const uint32_t*, size_t);
using Error = void (*)(void*, const char*, size_t);
extern "C" bool zero_grammar_compile(Bytes, bool, Words, void*, Error, void*);
extern "C" bool zero_grammar_expand(Bytes, Error, void*);
void receive_words(void* output, const uint32_t* words, size_t count) {
  static_cast<ByteGrammar*>(output)->words.assign(words, words + count);
}
void receive_error(void* output, const char* bytes, size_t count) {
  static_cast<std::string*>(output)->assign(bytes, count);
}
}
Result<ByteGrammar> compile_grammar(std::string_view schema, bool thinking) {
  ByteGrammar program;
  std::string error;
  if (!zero_grammar_compile({schema.data(), schema.size()}, thinking, receive_words, &program, receive_error, &error))
    return failure("GPU schema: " + error, ErrorCode::unsupported);
  const auto& w = program.words;
  if (w.size() < 4 || !w[0] || w[0] > 8193 || !w[1] || w[1] >= w[0] || w.size() != 4 + size_t(w[0]) * 257)
    return failure("GPU schema compiler returned an invalid program", ErrorCode::internal);
  for (size_t i = 4; i < 4 + w[0]; ++i)
    if (w[i] > 1 || (i == 4 && w[i])) return failure("GPU schema compiler returned invalid acceptance flags", ErrorCode::internal);
  for (size_t i = 4 + w[0]; i < w.size(); ++i)
    if (w[i] >= w[0]) return failure("GPU schema compiler returned an invalid transition", ErrorCode::internal);
  return program;
}
Result<std::string> expand_grammar_schema(std::string_view schema) {
  std::string text;
  if (!zero_grammar_expand({schema.data(),schema.size()},receive_error,&text))
    return failure("GPU schema: "+text,ErrorCode::unsupported);
  return text;
}
}

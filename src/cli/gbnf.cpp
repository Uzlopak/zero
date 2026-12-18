#include "cli/gbnf.hpp"
#include "core/file_read.hpp"
#include "text/tokenizer.hpp"
#include <fstream>

namespace zero {
namespace {
struct Bytes { const char* data; size_t size; };
using Words = void (*)(void*, const uint32_t*, size_t);
using ErrorSink = void (*)(void*, const char*, size_t);
using Resolve = int32_t (*)(const void*,Bytes);
extern "C" bool zero_gbnf_compile(Bytes,uint32_t,uint32_t,Resolve,const void*,Words,void*,ErrorSink,void*);
int32_t resolve(const void* context,Bytes text) {
  if (!context) return -1;
  const auto& tokenizer=*static_cast<const Tokenizer*>(context);
  const std::string_view value(text.data,text.size);
  if (const auto id=tokenizer.special_id(value)) return *id;
  const auto ids=tokenizer.encode(value);
  if (!ids || ids->size()!=1) return -1;
  const auto decoded=tokenizer.decode(*ids);
  return decoded && *decoded==value ? ids->front() : -1;
}
}

Result<ByteGrammar> compile_gbnf(std::string_view source,uint32_t depth,const Tokenizer* tokenizer) {
  ByteGrammar program;
  std::string error;
  const auto receive=[](void* out,const uint32_t* words,size_t size) {
    static_cast<ByteGrammar*>(out)->words.assign(words,words+size);
  };
  const auto diagnostic=[](void* out,const char* text,size_t size) {
    static_cast<std::string*>(out)->assign(text,size);
  };
  const auto vocab=tokenizer?uint32_t(tokenizer->size()):uint32_t(INT32_MAX);
  if (!zero_gbnf_compile({source.data(),source.size()},depth,vocab,resolve,tokenizer,receive,&program,diagnostic,&error))
    return failure("GBNF: "+error,ErrorCode::unsupported);
  if (!program.valid()) return failure("invalid GPU grammar program",ErrorCode::internal);
  return program;
}

Result<CliConstraint> load_cli_grammar(const std::string& path,uint32_t depth,const Tokenizer* tokenizer) {
  const std::string label="--grammar-file "+path;
  std::ifstream input(path,std::ios::binary);
  if (!input) return failure("cannot open "+label,ErrorCode::io);
  ZERO_ASSIGN(source,read_text(input,label));
  auto compiled=compile_gbnf(source,depth,tokenizer);
  if (!compiled) return failure(label+": "+compiled.error().message,compiled.error().code);
  return CliConstraint{std::make_shared<const ByteGrammar>(std::move(*compiled)),{}};
}
}

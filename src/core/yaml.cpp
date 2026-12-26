#include "core/yaml.hpp"
#include <algorithm>
#include <csetjmp>
#include <cstdio>
#include <cstdlib>
#include <cstring>

namespace zero {
namespace {
struct ParseError {
  std::jmp_buf jump;
  char message[512]{};
  size_t line=0, column=0;  // 0: unknown
};
// The parse running on this thread, for the checks that the library reports through its process-wide callbacks.
thread_local ParseError* parsing=nullptr;

[[noreturn]] void report(ryml::csubstr message, void* data) {
  auto& error=*static_cast<ParseError*>(data);
  const size_t size=std::min(message.len,sizeof(error.message)-1);
  if (size) std::memcpy(error.message,message.str,size);
  error.message[size]='\0';
  std::longjmp(error.jump,1);
}
void basic_error(ryml::csubstr message, const ryml::ErrorDataBasic&, void* data) {
  report(message,data);
}
void parse_error(ryml::csubstr message, const ryml::ErrorDataParse& where, void* data) {
  auto& error=*static_cast<ParseError*>(data);
  if (where.ymlloc.line!=ryml::npos) error.line=where.ymlloc.line, error.column=where.ymlloc.col;
  report(message,data);
}
void visit_error(ryml::csubstr message, const ryml::ErrorDataVisit&, void* data) {
  report(message,data);
}
// Outside a parse there is nothing to return to: a wrong access to a parsed tree ends the process.
void process_error(ryml::csubstr message, const ryml::ErrorDataBasic&, void*) {
  if (parsing) report(message,parsing);
  std::fprintf(stderr,"YAML: %.*s\n",int(message.len),message.str);
  std::abort();
}
bool install_process_error() {
  auto callbacks=ryml::get_callbacks();
  callbacks.m_error_basic=process_error;
  ryml::set_callbacks(callbacks);
  return true;
}
void* allocate(size_t size, void*, void* data) {
  void* memory=std::malloc(size);
  if (!memory) report("cannot allocate YAML storage",data);
  return memory;
}
void release(void* memory, size_t, void*) { std::free(memory); }

bool parse_guarded(ParseError& error, ryml::Tree& tree, ryml::Parser& parser,
                   std::string_view source) {
  // ryml supports nonlocal error callbacks. All owning objects live in the caller,
  // outside this jump boundary, so errors retain normal destruction and RAII cleanup.
  if (setjmp(error.jump)) return false;
  ryml::parse_in_arena(&parser,ryml::csubstr(source.data(),source.size()),&tree);
  return true;
}
}

Result<ryml::Tree> parse_yaml(std::string_view source) {
  [[maybe_unused]] static const bool installed=install_process_error();
  ParseError error{};
  ryml::Callbacks callbacks;
  callbacks.m_user_data=&error;
  callbacks.m_allocate=allocate;
  callbacks.m_free=release;
  callbacks.m_error_basic=basic_error;
  callbacks.m_error_parse=parse_error;
  callbacks.m_error_visit=visit_error;
  ryml::Tree tree(0,0,callbacks);
  ryml::EventHandlerTree handler(callbacks);
  ryml::Parser parser(&handler);
  parsing=&error;
  const bool parsed=parse_guarded(error,tree,parser,source);
  parsing=nullptr;
  if (!parsed) {
    const std::string where=error.line
        ? "line "+std::to_string(error.line)+", column "+std::to_string(error.column)+": " : "";
    return failure("invalid YAML: "+where+error.message);
  }
  // Default callbacks use the same malloc/free pair and carry no stack context.
  tree.callbacks(ryml::Callbacks{});
  return tree;
}
}

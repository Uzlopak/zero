#include "core/yaml.hpp"
#include <algorithm>
#include <csetjmp>
#include <cstdlib>
#include <cstring>

namespace zero {
namespace {
struct ParseError {
  std::jmp_buf jump;
  char message[512]{};
};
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
void parse_error(ryml::csubstr message, const ryml::ErrorDataParse&, void* data) {
  report(message,data);
}
void visit_error(ryml::csubstr message, const ryml::ErrorDataVisit&, void* data) {
  report(message,data);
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
  if (!parse_guarded(error,tree,parser,source)) return failure("invalid YAML: "+std::string(error.message));
  // Default callbacks use the same malloc/free pair and carry no stack context.
  tree.callbacks(ryml::Callbacks{});
  return tree;
}
}

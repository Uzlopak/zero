#include "cli/gbnf.hpp"
#include "core/test_support.hpp"
#include "reference/base/grammar.hpp"

#include <filesystem>
#include <fstream>
#include <unistd.h>

namespace {
using namespace zero;
void check(std::string_view grammar,std::initializer_list<std::string_view> yes,
           std::initializer_list<std::string_view> no) {
  const auto program=test_value(compile_gbnf(grammar));
  test_require(program.valid() && !program.words[2],"GBNF compiles to an ordinary GPU byte grammar");
  for (const auto text:yes) test_require(grammar_accepts(program,text),"rejected valid GBNF answer");
  for (const auto text:no) test_require(!grammar_accepts(program,text),"accepted invalid GBNF answer");
}
}

int main() {
  check(R"(# category and optional suffix
    root ::= (label | "#") ("-" digits)? # preserve quoted hashes
    digits ::= [0-9]{2,3}
    label ::= "yes" | "no"
  )",{"yes","no-10","#-000","#"},{"","n","no-x","no-1234","yes-9","YES"});
  check(R"(root ::= "\x41\u03b2\U0001F600" [ぁ-ゟ]+ [^\n"]* "\n")",
      {"Aβ😀あ\n","Aβ😀あいab\n"},{"Aβ😀\n","Aβ😀あ\"\n","Aβ😀あ\nextra"});
  check(R"(root ::= ("a." | "[b]"){1,} [+\-] "\\\"" )",
      {"a.+\\\"","a.[b]-\\\""},{"[b]+\"","aX+\\\"","+\\\""});
  check(R"(root ::= "xy"{2} ("!" | "") )",{"xyxy","xyxy!"},{"xy","xyxy!!"});
  for (const auto* invalid:{
      "", "other ::= \"x\"", "root ::= a", "root ::= root", "root ::= a\na ::= root",
      "root ::= \"x\"\nroot ::= \"y\"", "root ::= (\"x\"", "root ::= \"a\" |",
      "root ::= [z-a]", "root ::= []", "root ::= [^]", "root ::= [ab", "root ::= \"abc",
      "root ::= \"\\q\"", "root ::= \"\\x0\"", "root ::= \"\\uD800\"", "root ::= \"\\U00110000\"",
      "root ::= <[3-1]>", "root ::= <[]>", "root ::= <[1,]>", "root ::= <unknown>", "root ::= [a-z]??", "root ::= \"a\"{9,3}", "root ::= \"a\"{999999999999}",
      "root ::= (\"x\"{900}){900}", "root ::= \"x\"\nunused ::= unused"}) {
    const auto result=compile_gbnf(invalid);
    test_require(!result && !result.error().message.empty(),"invalid grammar requires a diagnostic");
  }
  const auto nested=R"GBNF(root ::= "x"
    | "(" root ")" # cannot be closed with a bracket
    | "[" root "]"
  )GBNF";
  const auto three=test_value(compile_gbnf(nested,3));
  for (const auto* valid:{"x","(x)","[x]","[(x)]","([x])","[[x]]","((x))"})
    test_require(grammar_accepts(three,valid),"recursive rule with independent return paths");
  for (const auto* invalid:{"[x)","[(x])","([x)]","[[[x]]]","[[]]","(x","x]"})
    test_require(!grammar_accepts(three,invalid),"depth limit, mismatched delimiter or incomplete term");
  const auto list=test_value(compile_gbnf(R"GBNF(root ::= "a" | "[" root ("," root)* "]")GBNF",4));
  test_require(grammar_accepts(list,"[[[a],a],a,[a,a,a]]") && !grammar_accepts(list,"[[[[a]]]]"),
      "siblings reuse the parent depth");
  const auto indirect=test_value(compile_gbnf("root ::= \"a\" | b\nb ::= \"(\" root \")\"",3));
  test_require(grammar_accepts(indirect,"(a)") && !grammar_accepts(indirect,"((a))"),"indirect recursion");
  test_require(!compile_gbnf("root ::= root",4) && !compile_gbnf("root ::= missing",1),"empty or unresolved grammar");
  check("root ::= (\n  \"a\" # comment\n  | \"b\"\n) .", {"aπ","b?"},{"a","aab"});
  const auto recursion=compile_gbnf("root ::= item\nitem ::= \"x\" root?");
  test_require(recursion && recursion->stack() && recursion->valid(),"recursive rules use device stacks");
  auto nested_program=test_value(compile_gbnf(nested));
  test_require(nested_program.stack() && nested_program.valid(),"nested grammar without depth flag");
  nested_program.words[1]+=1;
  test_require(!nested_program.valid(),"branch into instruction body");
  auto token_program=test_value(compile_gbnf("root ::= <[1,3-5]> !<[2]>"));
  test_require(token_program.stack() && token_program.valid(),"whole-token rules");
  token_program.words.pop_back();
  test_require(!token_program.valid(),"truncated token program");
  for (auto invalid:{"root ::= root | \"x\"", "root ::= \"x\" root", "root ::= a root | \"x\"\na ::= \"\"",
                     "root ::= <[2]> (\"\")*", "root ::= <[2147483648]>"})
    test_require(!compile_gbnf(invalid),"unsafe recursion or invalid token");
  test_require(!compile_gbnf("root ::= "+std::string(512,'(')+"\"x\""+std::string(512,')')),"nesting bound");
  test_require(!compile_gbnf(std::string("root ::= \"") + char(0xff) + '"'),"UTF-8 check");
  std::error_code error;
  const auto dir=std::filesystem::temp_directory_path(error)/("zero-cli-gbnf-"+std::to_string(getpid()));
  test_require(!error && std::filesystem::create_directory(dir,error),"create grammar fixture directory");
  const auto path=(dir/"reply.gbnf").string();
  test_require(!load_cli_grammar(path),"missing grammar file");
  std::ofstream(path)<<"root ::= \"ok\"";
  const auto loaded=test_value(load_cli_grammar(path));
  test_require(loaded.program && grammar_accepts(*loaded.program,"ok"),"loaded grammar file");
  std::filesystem::remove_all(dir,error);
  test_require(!error,"remove grammar fixtures");
}

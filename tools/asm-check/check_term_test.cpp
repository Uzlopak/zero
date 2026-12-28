#include "core/test_support.hpp"
#include "check_term.hpp"
#include <string>
using namespace zero;

int main() {
  test_require(term_key("n")==ViewKey::next && term_key("p")==ViewKey::previous && term_key("f")==ViewKey::file &&
      term_key("e")==ViewKey::edit && term_key("q")==ViewKey::quit && term_key("\x03")==ViewKey::quit,"the letters");
  test_require(term_key("j")==ViewKey::down && term_key("k")==ViewKey::up && term_key("\x1b[B")==ViewKey::down &&
      term_key("\x1b[A")==ViewKey::up,"scrolling");
  test_require(term_key("x")==ViewKey::other && term_key("\x1b")==ViewKey::other && term_key("")==ViewKey::other,"the rest");
  const auto plain=editor_command("vim",12,"a b.asm");
  test_require(plain==std::vector<std::string>{"vim","+12","a b.asm"},"a path with a space stays one argument");
  test_require(editor_command(" code  -w ",3,"x")==std::vector<std::string>{"code","-w","+3","x"},"an editor with options");
  test_require(editor_command("",3,"x").empty() && editor_command("  ",3,"x").empty(),"no editor");
  return 0;
}

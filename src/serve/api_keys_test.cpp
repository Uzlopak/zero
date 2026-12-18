#include "serve/api_keys.hpp"
#include "core/test_support.hpp"
#include <fstream>
#include <unistd.h>

using namespace zero;
int main() {
  const auto file="keys-"+std::to_string(getpid())+".txt";
  std::ofstream(file)<<"# comment\r\n\nkey1\r\nkey2\n";
  const auto keys=test_value(serve::read_api_keys(file));
  test_require(keys==std::vector<std::string>{"key1","key2"},"multiple keys and comments");
  for(const auto body:{"# no keys\n\n","abc def\n","key\n\tinvalid\n"}) {
    std::ofstream(file)<<body;
    const auto rejected=serve::read_api_keys(file);
    test_require(!rejected&&!rejected.error().message.contains("abc"),"bad file must fail without revealing its contents");
  }
  std::remove(file.c_str());
  test_require(!serve::read_api_keys(file),"missing key file");
}

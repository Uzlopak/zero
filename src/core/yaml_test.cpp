#include "core/yaml.hpp"
#include "core/test_support.hpp"
#include <thread>
#include <vector>

int main() {
  using namespace zero;
  auto tree=test_value(parse_yaml("name: 'it''s YAML'\r\ncount: 128 # comment\r\n"));
  const auto root=tree.crootref();
  test_require(root.is_map() && root["name"].val()=="it's YAML","quoted scalar and CRLF");
  test_require(root["count"].val()=="128","comment stripped");
  auto owned=test_value(parse_yaml(std::string("key: owned")));
  test_require(owned.crootref()["key"].val()=="owned","tree owns source storage");
  auto moved=std::move(owned);
  test_require(moved.crootref()["key"].val()=="owned","tree remains valid after move");
  // Exercise cleanup after both arena growth and parser-stack growth fail on input.
  const std::string invalid=std::string(200,'[')+"}\n";
  for (const auto& text : {std::string("kernels: [}"), invalid}) {
    const auto error=parse_yaml(text);
    test_require(!error && error.error().code==ErrorCode::invalid_argument,"parse errors are Results");
    test_require(error.error().message.find("YAML")!=std::string::npos,"error identifies YAML");
    test_require(bool(parse_yaml("ok: true")),"failed parse leaves next parse usable");
  }
  std::vector<std::thread> threads;
  for (int i=0; i<4; ++i) threads.emplace_back([&] {
    test_require(!parse_yaml(invalid),"concurrent invalid YAML");
    auto parsed=test_value(parse_yaml("value: valid"));
    test_require(parsed.crootref()["value"].val()=="valid","concurrent valid YAML");
  });
  for (auto& thread : threads) thread.join();
}

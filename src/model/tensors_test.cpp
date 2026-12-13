// What the trunk's tensor check requires of a file, on the small fixture model.
#include "model/tensors.hpp"
#include "model/test_support.hpp"

int main() {
  using namespace zero;
  const auto open=[](const std::vector<Tensor>& tensors) {
    const auto path=model({},tensors);
    auto file=test_value(GgufFile::open(path));
    std::remove(path.c_str());
    return file;
  };
  const auto whole=open(trunk());
  const Qwen4Config config=test_value(Qwen4Config::create(whole));
  test_ok(qwen4_check_tensors(whole,config));

  // Every tensor of the trunk is required, at its own shape.
  for (size_t i=0;i<trunk().size();++i) {
    auto tensors=trunk();
    const std::string name=tensors[i].name;
    tensors[i].shape.back()+=1;
    test_require(!qwen4_check_tensors(open(tensors),config),"accepted a wrong shape of "+name);
    tensors.erase(tensors.begin()+std::ptrdiff_t(i));
    test_require(!qwen4_check_tensors(open(tensors),config),"accepted a file without "+name);
  }
  auto unknown=trunk();
  unknown.front().type=99;
  const Status format=qwen4_check_tensors(open(unknown),config);
  test_require(!format && format.error().code==ErrorCode::unsupported,"accepted an unknown format");

  // A config made by hand that lists too few layers is refused, not read past.
  Qwen4Config broken=config;
  broken.recurrent.pop_back();
  test_require(!qwen4_check_tensors(whole,broken),"accepted a short list of recurrent layers");
  broken=config;
  broken.ple.layer=broken.layers;
  test_require(!qwen4_check_tensors(whole,broken),"accepted a PLE layer past the last");
  return 0;
}

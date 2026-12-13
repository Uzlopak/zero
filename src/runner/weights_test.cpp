// Qwen4ZeWeights over a small generated GGUF: what it uploads, keeps and refuses. Needs the GPU, not any kernel.
#include "format/q8_codec.hpp"
#include "runner/weights.hpp"
#include "core/test_support.hpp"

#include <array>
#include <bit>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>
#include <type_traits>
#include <vector>

using namespace zero;
// The graphs hold pointers into it, so it stays where it was made.
static_assert(!std::is_copy_constructible_v<Qwen4ZeWeights> && !std::is_move_constructible_v<Qwen4ZeWeights>);

namespace {
template<class T> void put(std::string& out, T value) {
  const auto bytes=std::bit_cast<std::array<char,sizeof(T)>>(value);
  out.append(bytes.data(),bytes.size());
}
struct Tensor { std::string name; uint64_t width, rows; uint32_t type; std::string data; };
// A GGUF of the tensors, without metadata, each at a multiple of 32 bytes.
std::string write(const std::vector<Tensor>& tensors) {
  std::string out="GGUF", data;
  put(out,uint32_t(3)); put(out,uint64_t(tensors.size())); put(out,uint64_t(0));
  for (const auto& t:tensors) {
    put(out,uint64_t(t.name.size())); out+=t.name;
    put(out,uint32_t(2)); put(out,t.width); put(out,t.rows);
    put(out,t.type); put(out,uint64_t(data.size()));
    data+=t.data;
    data.resize((data.size()+31)/32*32,'\0');
  }
  out.resize((out.size()+31)/32*32,'\0');
  out+=data;
  const auto path=(std::filesystem::temp_directory_path()/"zero_weights_test.gguf").string();
  std::ofstream(path,std::ios::binary).write(out.data(),std::streamsize(out.size()));
  return path;
}
template<class T> std::string bytes_of(const std::vector<T>& values) {
  return {reinterpret_cast<const char*>(values.data()),values.size()*sizeof(T)};
}
std::vector<uint8_t> read(ZeContext& context, const ZeBuffer& buffer) {
  std::vector<uint8_t> out(buffer.size());
  test_ok(context.copy(out.data(),buffer.mapped(),out.size()));
  return out;
}
bool holds(ZeContext& context, const ZeBuffer& buffer, const void* want, size_t bytes) {
  return buffer.size()==bytes && std::memcmp(read(context,buffer).data(),want,bytes)==0;
}
}

int main() {
  const std::vector<float> plain{1.f,2.f,3.f,4.f,5.f,6.f,7.f,8.f};          // 2 rows of 4
  const std::vector<uint16_t> halves{0x3c00,0x4000,0xc000,0x3800};           // 1, 2, -2, 0.5
  std::vector<uint8_t> quantized(2*34);                                     // 2 rows of one Q8_0 block
  for (size_t i=0;i<quantized.size();++i) quantized[i]=uint8_t(i%34<2?0x3c*(i%34):i);
  const auto path=write({{"plain",4,2,0,bytes_of(plain)},{"half",4,1,1,bytes_of(halves)},
      {"q8",32,2,8,bytes_of(quantized)}});
  auto file=test_value(GgufFile::open(path));
  std::filesystem::remove(path);
  auto context=test_value(ZeContext::create());
  Qwen4ZeWeights weights(*context,file);
  test_require(!weights.device_bytes() && weights.states().empty(),"a new set of weights holds something");

  // A tensor is uploaded once, as stored; a wrong name, format or shape is refused.
  const ZeBuffer* first=test_value(weights.plain("plain",GgufType::F32,2,4));
  test_require(holds(*context,*first,plain.data(),32) && first->weights(),"the stored bytes differ");
  test_require(test_value(weights.plain("plain",GgufType::F32,2,4))==first && weights.device_bytes()==32,
               "a tensor was uploaded twice");
  test_require(!weights.plain("absent",GgufType::F32,2,4),"a missing tensor was found");
  test_require(!weights.plain("half",GgufType::F32,1,4),"a tensor of another format was accepted");
  test_require(!weights.source("plain",GgufType::F32,3,4),"a tensor of another shape was accepted");
  // rows * row bytes would wrap to the tensor's 32 bytes.
  test_require(!weights.source("plain",GgufType::F32,(size_t(1)<<60)+2,4),"a row count that wraps was accepted");
  test_require(!weights.q8("plain",2,32),"a plain tensor was handed out as Q8_0");
  test_require(!weights.grouped("half",GgufType::F16,1,4),"a format without a grouped layout was accepted");

  const std::vector<float> widened{1.f,2.f,-2.f,0.5f};
  test_require(holds(*context,*test_value(weights.widened("half",1,4)),widened.data(),16),"FP16 was widened wrongly");

  const auto split=test_value(pack_q8_rows(quantized));
  const Qwen4ZeQ8 q8=test_value(weights.q8("q8",2,32));
  test_require(holds(*context,*q8.words,split.payload.data(),split.payload.size()*4) &&
               holds(*context,*q8.scales,split.scales.data(),split.scales.size()*4),"the Q8_0 split differs");
  test_require(test_value(weights.q8("q8",2,32)).words==q8.words,"Q8_0 was uploaded twice");

  // State is zero-filled, found again by name and listed in the order made; scratch is not listed.
  test_require(!weights.cache("b"),"state nobody made was found");
  const ZeBuffer* b=test_value(weights.state("b",64));
  const ZeBuffer* a=test_value(weights.state("a",128));
  const ZeBuffer* scratch=test_value(weights.zeros(96));
  const std::vector<uint8_t> zeros(128);
  test_require(holds(*context,*a,zeros.data(),128) && holds(*context,*scratch,zeros.data(),96) && !a->weights(),
               "state and scratch must be zero-filled and are no weights");
  test_require(test_value(weights.state("b",64))==b && test_value(weights.cache("b"))==b,"state was not found again");
  test_require(weights.states().size()==2 && weights.states()[0].first=="b" && weights.states()[1].second==a,
               "the saved buffers are wrong");
  test_require(!weights.state("b",128),"state was handed out at another size");
  test_require(!weights.zeros(0),"an empty buffer was accepted");
  return 0;
}

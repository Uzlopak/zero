// Qwen4ZeWeights over a small generated GGUF: what it uploads, keeps and refuses. Needs the GPU, not any kernel.
#include "format/q8_codec.hpp"
#include "format/qwen4_decode.hpp"
#include "layers/dense.hpp"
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
std::string noise(size_t bytes) {
  std::string out(bytes,0);
  for (size_t i=0;i<bytes;++i) out[i]=char(i*37+i/251);
  return out;
}
std::span<const uint8_t> span_of(const std::string& s) { return {reinterpret_cast<const uint8_t*>(s.data()),s.size()}; }
// What an upload hands out holds its bytes once finish() has returned.
template<class T> T done(Qwen4ZeWeights& weights, Result<T> uploaded) {
  T value=test_value(std::move(uploaded));
  test_ok(weights.finish());
  return value;
}

void routers(ZeContext& context) {
  constexpr size_t rows=17, width=256;
  std::vector<uint16_t> high(rows*width);
  std::vector<uint32_t> words(rows*width);
  for (size_t i=0;i<words.size();++i) {
    high[i]=uint16_t(i*359);
    words[i]=uint32_t(high[i])<<16;
  }
  auto full=words;
  full.back()|=1;
  const std::vector<uint32_t> tail(144,0x3f800000u);
  const auto path=write({{"exact",width,rows,0,bytes_of(words)},{"full",width,rows,0,bytes_of(full)},
                         {"tail",tail.size(),1,0,bytes_of(tail)}});
  auto file=test_value(GgufFile::open(path));
  std::filesystem::remove(path);
  std::shared_ptr<Qwen4ZeWeights> weights=test_value(Qwen4ZeWeights::create(context,file,5000));
  const auto* compact=done(*weights,weights->router("exact",rows,width));
  test_require(holds(context,*compact,high.data(),high.size()*2),"high words differ");
  test_require(weights->device_bytes()==high.size()*2,"router allocated a second copy");
  test_require(!weights->plain("exact",GgufType::F32,rows,width),"compact router returned as FP32");
  const auto* plain=done(*weights,weights->router("full",rows,width));
  test_require(test_value(weights->plain("full",GgufType::F32,rows,width))==plain &&
               holds(context,*plain,full.data(),full.size()*4),"last low bit must force full router");
  test_require(weights->device_bytes()==high.size()*2+full.size()*4,"duplicate fallback router");
  test_require(holds(context,*done(*weights,weights->router("tail",1,tail.size())),tail.data(),tail.size()*4),
               "router with a partial tile must keep all FP32 words");
  auto child=test_value(Qwen4ZeWeights::sequence(weights));
  test_require(test_value(child->router("exact",rows,width))==compact &&
               test_value(child->router("full",rows,width))==plain && !child->device_bytes(),
               "sequences must inherit both router layouts");
}

// Tensors of several staging chunks give the bytes the whole-tensor packers give.
void chunked(ZeContext& context) {
  constexpr size_t rows=40, width=512;
  const auto type=[](GgufType t) { return uint32_t(t); };
  const std::string q4=noise(rows*2*144), iq=noise(rows*2*136), q6=noise(rows*210), eight=noise(131*3*34),
      q5=noise(rows*2*176), tiled=noise(rows*(width/32)*34), big=noise(9u<<20), halves=noise(6000*2);
  const auto path=write({{"q4",width,rows,type(GgufType::Q4_K),q4},{"q5",width,rows,type(GgufType::Q5_K),q5},{"iq",width,rows,type(GgufType::IQ4_XS),iq},
      {"q6",256,rows,type(GgufType::Q6_K),q6},{"eight",96,131,8,eight},{"tiled",width,rows,8,tiled},{"big",big.size()/4,1,0,big},
      {"half",halves.size()/2,1,1,halves}});
  auto file=test_value(GgufFile::open(path));
  std::filesystem::remove(path);
  for (const size_t staging:{size_t(5000),size_t(64)<<20}) {
    auto owned=test_value(Qwen4ZeWeights::create(context,file,staging));
    auto& weights=*owned;
    std::vector<uint8_t> want(q4.size());
    test_ok(qwen4_ze_interleave_q4k(span_of(q4),rows,width,want));
    test_require(holds(context,*done(weights,weights.grouped("q4",GgufType::Q4_K,rows,width)),want.data(),want.size()),
                 "chunked Q4_K interleave differs");
    want.assign(q5.size(),0);
    test_ok(qwen4_ze_interleave_q5k(span_of(q5),rows,width,want));
    test_require(holds(context,*done(weights,weights.interleaved("q5",rows,width)),want.data(),want.size()),
                 "chunked Q5_K interleave differs");
    want.assign(iq.size(),0);
    test_ok(qwen4_ze_interleave_iq4xs(span_of(iq),rows,width,want));
    test_require(holds(context,*done(weights,weights.grouped("iq",GgufType::IQ4_XS,rows,width)),want.data(),want.size()),
                 "chunked IQ4_XS interleave differs");
    want.assign(rows*212,0xff);
    test_ok(qwen4_ze_pack(GgufType::Q6_K,span_of(q6),want));
    test_require(holds(context,*done(weights,weights.packed("q6",GgufType::Q6_K,rows,256)),want.data(),want.size()),
                 "chunked Q6_K padding differs");
    const auto split=test_value(pack_q8_interleaved(span_of(eight),96));
    const Qwen4ZeQ8 q8=done(weights,weights.q8("eight",131,96));
    test_require(holds(context,*q8.words,split.payload.data(),split.payload.size()*4) &&
                 holds(context,*q8.scales,split.scales.data(),split.scales.size()*4),"chunked Q8_0 split differs");
    const auto tiles=test_value(pack_q8_tiles(span_of(tiled),width));
    const Qwen4ZeQ8 q8_tiled=done(weights,weights.q8_tiled("tiled",rows,width));
    test_require(holds(context,*q8_tiled.words,tiles.payload.data(),tiles.payload.size()*4) &&
                 holds(context,*q8_tiled.scales,tiles.scales.data(),tiles.scales.size()*4),"chunked Q8_0 tiles differ");
    test_require(test_value(weights.q8_tiled("tiled",rows,width)).scales==q8_tiled.scales,"Q8_0 tiles were uploaded twice");
    test_require(!weights.q8("tiled",rows,width) && !weights.q8_tiled("eight",131,96),"a Q8_0 matrix changed its order");
    test_require(holds(context,*done(weights,weights.plain("big",GgufType::F32,1,big.size()/4)),big.data(),big.size()),
                 "a chunked plain tensor differs");
    std::vector<float> values(halves.size()/2);
    test_ok(qwen4_decode_row(GgufType::F16,span_of(halves),values));
    test_require(holds(context,*done(weights,weights.widened("half",1,values.size())),values.data(),values.size()*4),
                 "chunked FP16 widening differs");
  }
  auto narrow=test_value(Qwen4ZeWeights::create(context,file,100));
  test_require(!narrow->grouped("q4",GgufType::Q4_K,rows,width),"a row group larger than the staging was accepted");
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
  auto owned=test_value(Qwen4ZeWeights::create(*context,file));
  auto& weights=*owned;
  test_require(!weights.device_bytes() && weights.states().empty(),"a new set of weights holds something");

  // A tensor is uploaded once, as stored; a wrong name, format or shape is refused.
  const ZeBuffer* first=done(weights,weights.plain("plain",GgufType::F32,2,4));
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
  test_require(holds(*context,*done(weights,weights.widened("half",1,4)),widened.data(),16),"FP16 was widened wrongly");

  const auto split=test_value(pack_q8_interleaved(quantized,32));
  const Qwen4ZeQ8 q8=done(weights,weights.q8("q8",2,32));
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
  std::shared_ptr<Qwen4ZeWeights> shared=std::move(owned);
  test_require(!Qwen4ZeWeights::sequence(nullptr),"null sequence weight owner");
  auto child=test_value(Qwen4ZeWeights::sequence(shared));
  test_require(test_value(child->plain("plain",GgufType::F32,2,4))==first,
               "sequences must share immutable device weights");
  test_require(test_value(child->q8("q8",2,32)).scales==q8.scales,"Q8 scales must be shared too");
  test_require(!child->cache("b"),"sequence inherited another sequence's state");
  const auto* child_b=test_value(child->state("b",64));
  test_require(child_b!=b&&holds(*context,*child_b,zeros.data(),64),"sequence state needs independent zeroed storage");
  test_ok(context->fill_zero(b->mapped(),64));
  const uint32_t marker=0x12345678;
  test_ok(context->copy(child_b->mapped(),&marker,sizeof(marker)));
  test_require(holds(*context,*b,zeros.data(),64)&&child->states().size()==1,"one sequence changed another");
  shared.reset();
  test_require(holds(*context,*test_value(child->plain("plain",GgufType::F32,2,4)),plain.data(),32),
               "shared weights must outlive the original sequence handle");
  chunked(*context);
  routers(*context);
  return 0;
}

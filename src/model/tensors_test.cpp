// What the trunk's tensor check requires of a file, on the small fixture model.
#include "model/tensors.hpp"
#include "model/test_support.hpp"
#include "format/qwen4_decode.hpp"

namespace {
using namespace zero;
Result<GgufFile> open(const std::vector<Tensor>& tensors) {
  const auto path=model({},tensors);
  auto file=GgufFile::open(path);
  test_require(std::remove(path.c_str())==0,"remove tensor fixture");
  return file;
}
void rejected(Status status, ErrorCode code, std::string_view detail) {
  test_require(!status && status.error().code==code && status.error().message.contains(detail),
               "expected rejection: "+std::string(detail));
}
void check_rejected(const std::vector<Tensor>& tensors, const Qwen4Config& config,
                    std::string_view name, ErrorCode code=ErrorCode::validation) {
  const auto file=test_value(open(tensors));
  rejected(qwen4_check_tensors(file,config),code,name);
}

void shapes(const Qwen4Config& config) {
  const auto valid=trunk();
  for (size_t i=0;i<valid.size();++i) {
    const auto& original=valid[i];
    auto tensors=valid;
    tensors[i].shape.push_back(1);
    check_rejected(tensors,config,original.name);
    tensors[i]=original;
    tensors[i].shape.pop_back(); // F32 rank zero parses; the trunk requires rank one or more.
    check_rejected(tensors,config,original.name);
    for (size_t dimension=0;dimension<original.shape.size();++dimension) {
      tensors[i]=original;
      ++tensors[i].shape[dimension];
      check_rejected(tensors,config,original.name);
    }
    tensors.erase(tensors.begin()+std::ptrdiff_t(i));
    check_rejected(tensors,config,original.name);
  }
  check_rejected({},config,"token_embd.weight");
  auto empty=valid;
  empty.front().shape.front()=0;
  check_rejected(empty,config,empty.front().name);
}

void formats(const Qwen4Config& config) {
  const auto valid=trunk();
  for (size_t i=0;i<valid.size();++i) {
    auto tensors=valid;
    tensors[i].type=99;
    check_rejected(tensors,config,tensors[i].name,ErrorCode::unsupported);
    // The frontend accepts any GGUF-known format at a compatible row width.
    // Backend loaders enforce their own supported formats for each tensor role.
    struct Format { uint32_t type; uint64_t block; };
    for (const auto [type,block]:{Format{0,1},{1,1},{30,1},{8,32},{12,256},
                                  {13,256},{14,256},{23,256},{40,64}}) {
      if (tensors[i].shape.front()%block) continue;
      tensors[i].type=type;
      test_ok(qwen4_check_tensors(test_value(open(tensors)),config));
    }
  }
  // Known storage does not promise that a chosen backend can decode it.
  test_require(!qwen4_row_bytes(GgufType::NVFP4,128),"reference accepted unsupported NVFP4 weights");
  for (const auto type:{GgufType::F32,GgufType::F16,GgufType::BF16,GgufType::Q8_0})
    test_require(bool(qwen4_row_bytes(type,128)),"reference rejected a supported weight format");
}

void parser_boundary() {
  auto duplicate=trunk();
  duplicate.push_back(duplicate.front());
  const auto duplicated=open(duplicate);
  test_require(!duplicated && duplicated.error().code==ErrorCode::validation &&
      duplicated.error().message.contains("duplicate GGUF tensor name: token_embd.weight"),
      "GGUF parser accepted serialized duplicate tensor names");
  // Whole-block validation belongs to GGUF, before the model shape checker.
  auto malformed=trunk();
  malformed.front().type=uint32_t(GgufType::Q8_0);
  ++malformed.front().shape.front();
  const auto unaligned=open(malformed);
  test_require(!unaligned && unaligned.error().code==ErrorCode::validation &&
      unaligned.error().message.contains("whole blocks"),"GGUF parser accepted a partial quantized row");
  const auto path=model({},trunk());
  test_require(::truncate(path.c_str(),24)==0,"truncate serialized GGUF fixture");
  const auto truncated=GgufFile::open(path);
  test_require(std::remove(path.c_str())==0,"remove truncated GGUF fixture");
  test_require(!truncated && truncated.error().code==ErrorCode::validation &&
      truncated.error().message.contains("truncated GGUF"),"GGUF parser accepted a truncated directory");
}

void extras(const Qwen4Config& config) {
  auto tensors=trunk();
  const auto draft="blk."+std::to_string(config.layers)+".";
  tensors.push_back({draft+"attn_q.weight",{1}});
  tensors.push_back({draft+"nextn.eh_proj.weight",{1,1}});
  tensors.push_back({"rope_freqs.weight",{4}});
  tensors.push_back({"per_layer_token_embd.weight",{1}});
  test_ok(qwen4_check_tensors(test_value(open(tensors)),config));
}
}

int main() {
  using namespace zero;
  const auto whole=test_value(open(trunk()));
  const Qwen4Config config=test_value(Qwen4Config::create(whole));
  test_ok(qwen4_check_tensors(whole,config));
  shapes(config);
  formats(config);
  parser_boundary();
  extras(config);

  // A config made by hand that lists too few layers is refused, not read past.
  Qwen4Config broken=config;
  broken.recurrent.pop_back();
  rejected(qwen4_check_tensors(whole,broken),ErrorCode::validation,"layer patterns");
  broken=config;
  broken.ple.layer=broken.layers;
  rejected(qwen4_check_tensors(whole,broken),ErrorCode::validation,"layer patterns");
  broken=config;
  broken.layers=0;
  rejected(qwen4_check_tensors(whole,broken),ErrorCode::validation,"layer patterns");
  return 0;
}

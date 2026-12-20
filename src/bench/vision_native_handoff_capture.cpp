#include "format/gguf.hpp"
#include "runner/ze.hpp"
#include <fstream>
#include <iostream>
namespace {
using namespace zero;
template<class T> Result<std::vector<T>> read(const std::string& path) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if (!in) return failure("cannot open "+path,ErrorCode::io);
  auto n=in.tellg();
  if(n<=0 || size_t(n)%sizeof(T)) return failure("invalid capture "+path);
  std::vector<T> out(size_t(n)/sizeof(T));
  if(!in.seekg(0).read(reinterpret_cast<char*>(out.data()),n)) return failure("cannot read "+path,ErrorCode::io);
  return out;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=7) return failure("usage: vision_native_handoff_capture MODEL PLE KERNELS DECODE_PREFIX ROWS OUTPUT_PREFIX");
  const std::string prefix=argv[4];
  ZERO_ASSIGN(ids,read<int32_t>(prefix+".tokens.i32"));
  ZERO_ASSIGN(positions,read<VisionPosition>(prefix+".positions.u32"));
  ZERO_ASSIGN(rows,read<float>(argv[5]));
  constexpr uint32_t capacity=2048;
  if(ids.size()>=capacity || positions.size()<capacity || rows.size()%2048) return failure("capture shape");
  positions.resize(capacity);
  VisionPrompt prompt; prompt.tokens=std::move(ids); prompt.positions=std::move(positions); prompt.embeddings=std::move(rows);
  const std::vector<uint32_t> tokens(prompt.tokens.begin(),prompt.tokens.end());
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options; options.positions=capacity; options.max_expert_cache=0; options.model_path=argv[1];
  ZERO_ASSIGN(runner,Qwen4Ze::create(file,engram,argv[3],options));
  if(!runner->expert_cache_file().empty() || runner->expert_load_metrics()->loaded!=uint64_t(config.layers)*config.experts)
    return failure("all experts must be resident");
  ZERO_CHECK(runner->set_vision(prompt)); ZERO_CHECK(runner->prefill(tokens));
  ZERO_ASSIGN(logits,runner->logits()); ZERO_ASSIGN(token,runner->selected());
  if(runner->expert_reads().experts) return failure("expert read");
  std::ofstream out(std::string(argv[6])+".logits.f32",std::ios::binary);
  if(!out.write(reinterpret_cast<const char*>(logits.data()),std::streamsize(logits.size()*sizeof(float)))) return failure("logit write");
  std::cout << "selected=" << token << " logits=" << logits.size() << '\n';
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }

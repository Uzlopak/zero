// The DFlash 2 block pass on Level Zero against Dflash2Reference with the released weights: random taps ingested
// as context, a block of 8 embeddings at the next position, the normed hidden rows of the last layer.
#include "dflash2/model.hpp"
#include "reference/dflash2/reference.hpp"
#include "dflash2/test_support.hpp"
#include "dflash2/ze.hpp"
#include "runner/test_support.hpp"

#include <cstdlib>
#include <filesystem>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_test KERNEL_DIR");
  const char* overridden=std::getenv("ZERO_DFLASH2_DIR");
  const std::string directory=overridden?overridden:"/home/aras/models/Qwen4-35B-A3B-DFlash2";
  if (!std::filesystem::exists(directory+"/model.safetensors")) {
    std::cerr<<"SKIP dflash2_ze: no checkpoint in "<<directory<<'\n';
    return 0;
  }
  auto model=test_value(Dflash2Model::open(directory));
  const auto weights=test_value(model.weights());
  const auto& c=weights.config;
  auto context=test_value(ZeContext::create());
  // Weights that disagree with their config would be read past their ends: refused before any upload.
  {
    Dflash2Weights broken=weights;
    broken.layers.pop_back();
    test_require(!Dflash2Ze::create(*context,argv[1],broken,2048),"a missing layer was accepted");
    broken=weights;
    broken.layers.back().down.pop_back();
    test_require(!Dflash2Ze::create(*context,argv[1],broken,2048),"a short tensor was accepted");
  }
  auto drafter=test_value(Dflash2Ze::create(*context,argv[1],weights,2048));
  auto reference=test_value(Dflash2Reference::create(weights));
  constexpr uint32_t context_rows=11;   // not a multiple of the 8-row tile
  Dflash2Rng rng(4);
  const auto taps=rng.values(size_t(context_rows)*c.targets.size()*c.hidden,1.f);
  const auto embeddings=rng.values(size_t(c.block)*c.hidden,1.f);
  test_ok(reference.ingest(taps,context_rows,0));
  const auto want=test_value(reference.forward(embeddings,c.block,context_rows));
  const auto taps_b=qwen4_test_upload(*context,taps);
  test_ok(drafter.ingest(taps_b,context_rows,0));
  const auto embeddings_b=qwen4_test_upload(*context,embeddings);
  test_ok(drafter.forward(embeddings_b,context_rows));
  std::vector<float> got;
  test_ok(drafter.read_hidden(got));
  qwen4_test_close("block hidden rows",got,want);
  // A profile counts the weights each dispatch reads.
  ZeProfile profile;
  drafter.set_profile(&profile);
  test_ok(drafter.forward(embeddings_b,context_rows));
  drafter.set_profile(nullptr);
  size_t weight_bytes=0;
  for (const auto& [name,cost]:profile) weight_bytes+=cost.weight_bytes;
  test_require(weight_bytes>0,"no dispatch reported weight bytes");
  // A second block from the next position reads the same ring (the batch follows the position).
  const auto taps2=rng.values(size_t(3)*c.targets.size()*c.hidden,1.f);
  test_ok(reference.ingest(taps2,3,context_rows));
  const auto want2=test_value(reference.forward(embeddings,c.block,context_rows+3));
  test_ok(drafter.ingest(qwen4_test_upload(*context,taps2),3,context_rows));
  test_ok(drafter.forward(embeddings_b,context_rows+3));
  test_ok(drafter.read_hidden(got));
  qwen4_test_close("second block",got,want2);
  // The same row count again at a later position with new taps (a repeated ingest reuses its recorded batch), then a wider one.
  uint32_t at=context_rows+3;
  for (const uint32_t more:{3u,3u,17u}) {
    const auto next=rng.values(size_t(more)*c.targets.size()*c.hidden,1.f);
    test_ok(reference.ingest(next,more,at));
    test_ok(drafter.ingest(qwen4_test_upload(*context,next),more,at));
    const uint32_t end=at+more;
    const auto expected=test_value(reference.forward(embeddings,c.block,end));
    test_ok(drafter.forward(embeddings_b,end));
    test_ok(drafter.read_hidden(got));
    qwen4_test_close("block after ingesting "+std::to_string(more)+" rows",got,expected);
    at=end;
  }
}

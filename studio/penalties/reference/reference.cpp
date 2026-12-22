// What `penalties` computes: the three dispatches of Qwen4Penalties::prepare, run in order on the case's stages.
// Mode 0 zeroes counts for id < vocab. Mode 1 adds one to counts[row][token] for each token of the row's
// window of history (window = params[1] ending at the row's own input; tokens >= vocab are skipped).
// Mode 2 copies each logit to original, then for id < vocab with a nonzero count and a finite logit
// divides (positive) or multiplies (otherwise) by the repeat penalty, subtracts presence, subtracts
// frequency * count, and maps a non-finite result to +inf. Rows are the grid's y extent.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
using Bytes=std::vector<char>;

uint32_t word(const Bytes& bytes,size_t index) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

void put(Bytes& bytes,size_t index,uint32_t value) { std::memcpy(bytes.data()+index*4,&value,4); }

float as_float(uint32_t bits) { return std::bit_cast<float>(bits); }
}

Result<std::vector<char>> studio_reference_penalties(const StudioCase& spec, const StudioBytes& inputs) {
  std::map<std::string,Bytes> state;
  for (const auto& b:spec.buffers) {
    const auto input=inputs.find(b.name);
    state[b.name]=input!=inputs.end()?input->second:Bytes(b.bytes,0);
  }
  for (const auto& stage:spec.stages) {
    if (stage.args.size()!=7 || stage.kernel!="penalties")
      return failure("studio: penalties takes history, params, counts, logits, original, vocab, mode");
    Bytes* buffers[5];
    for (size_t i=0;i<5;++i) {
      const auto it=state.find(stage.args[i]);
      if (it==state.end()) return failure("studio: penalties argument "+stage.args[i]+" is not a buffer");
      buffers[i]=&it->second;
    }
    Bytes& history=*buffers[0];
    const Bytes& params=*buffers[1];
    Bytes& counts=*buffers[2];
    Bytes& logits=*buffers[3];
    Bytes& original=*buffers[4];
    ZERO_ASSIGN(vocab,parse_number<uint32_t>(stage.args[5],"vocab"));
    ZERO_ASSIGN(mode,parse_number<uint32_t>(stage.args[6],"mode"));
    const size_t rows=stage.launch.grid[1];
    if (!vocab || !rows || spec.elements!=rows*vocab)
      return failure("studio: penalties needs elements = rows * vocab, rows from the grid's y");
    if (counts.size()<rows*vocab*4 || logits.size()<rows*vocab*4 || original.size()<rows*vocab*4 || params.size()<20)
      return failure("studio: penalties buffers are smaller than rows * vocab");
    if (mode!=1 && stage.launch.grid[0]*128<vocab)
      return failure("studio: penalties grid does not cover vocab");
    if (mode==0) {
      for (size_t i=0;i<rows*vocab;++i) put(counts,i,0);
    } else if (mode==1) {
      const size_t length=word(params,0), window=word(params,1);
      if (length<rows) continue;
      if (length*4>history.size()) return failure("studio: penalties history is shorter than its length");
      for (size_t row=0;row<rows;++row) {
        const size_t end=length-rows+row+1;
        const size_t start=end-std::min(end,window);
        for (size_t i=start;i<end;++i) {
          const uint32_t token=word(history,i);
          if (token<vocab) put(counts,row*vocab+token,word(counts,row*vocab+token)+1);
        }
      }
    } else if (mode==2) {
      const float repeat=as_float(word(params,2)), presence=as_float(word(params,3)), frequency=as_float(word(params,4));
      for (size_t i=0;i<rows*vocab;++i) {
        const float x=as_float(word(logits,i));
        put(original,i,word(logits,i));
        const uint32_t count=word(counts,i);
        if (!count || !std::isfinite(x)) continue;
        float score=x>0.f?x/repeat:x*repeat;
        score=score-presence;
        score=score-frequency*static_cast<float>(count);
        put(logits,i,std::bit_cast<uint32_t>(std::isfinite(score)?score:std::numeric_limits<float>::infinity()));
      }
    } else {
      return failure("studio: penalties mode must be 0, 1 or 2");
    }
  }
  std::vector<char> out;
  for (const auto& id:spec.outputs) {
    const auto it=state.find(id);
    if (it==state.end()) return failure("studio: penalties output "+id+" is not a buffer");
    out.insert(out.end(),it->second.begin(),it->second.end());
  }
  return out;
}
}

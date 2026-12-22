// What `asr_pcm16_to_f32` computes: for i < frames, out[i] = sample / 32768 for mono, or
// (left + right) / 65536 for stereo, with samples read as signed 16-bit PCM. Both scales are powers of two and the
// sum of two samples fits in 17 bits, so every result is exact. The rest of out stays zero.
#include "studio/reference.hpp"
#include <cstdint>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_asr_pcm16_to_f32(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: asr_pcm16_to_f32 takes input, output, frames, channels");
  const auto input=inputs.find(args[0]);
  ZERO_ASSIGN(frames,parse_number<uint32_t>(args[2],"frames"));
  ZERO_ASSIGN(channels,parse_number<uint32_t>(args[3],"channels"));
  if (input==inputs.end() || (channels!=1 && channels!=2))
    return failure("studio: asr_pcm16_to_f32 needs PCM input and 1 or 2 channels");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=size_t(frames)*channels*sizeof(int16_t);
  if (spec.elements!=frames || size_t(frames)*4>size || need>input->second.size())
    return failure("studio: asr_pcm16_to_f32 needs elements = frames, within its buffers");
  std::vector<char> out(size,0);
  const float scale=channels==2 ? 1.f/65536.f : 1.f/32768.f;
  for (size_t i=0;i<frames;++i) {
    int32_t value=0;
    for (uint32_t c=0;c<channels;++c) {
      int16_t sample;
      std::memcpy(&sample,input->second.data()+(i*channels+c)*sizeof(int16_t),sizeof(int16_t));
      value+=sample;
    }
    const float y=float(value)*scale;
    std::memcpy(out.data()+i*4,&y,4);
  }
  return out;
}
}

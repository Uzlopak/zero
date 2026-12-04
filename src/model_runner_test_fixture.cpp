#include "test_support.hpp"
#include "model_runner_test_fixture.hpp"
#include "q8_codec.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <functional>
#include <numeric>
#include <span>
#include <utility>
#include <unistd.h>

namespace zero::model_runner_test {
namespace {

using Bytes = std::vector<uint8_t>;
constexpr uint32_t alignment = 32;
enum MetadataType : uint32_t { U32 = 4, I32 = 5, F32 = 6, Bool = 7, String = 8, Array = 9 };

template<class UInt>
void append(Bytes& bytes, UInt value) {
  for (size_t i = 0; i < sizeof(UInt); ++i)
    bytes.push_back(uint8_t(value >> (8 * i)));
}

void append_string(Bytes& bytes, std::string_view value) {
  append(bytes, uint64_t(value.size()));
  bytes.insert(bytes.end(), value.begin(), value.end());
}

void align(Bytes& bytes) {
  bytes.resize((bytes.size() + alignment - 1) / alignment * alignment);
}

struct Metadata {
  Bytes bytes;
  uint64_t count = 0;

  void key(std::string_view name, MetadataType type) {
    append_string(bytes, name);
    append(bytes, uint32_t(type));
    ++count;
  }

  void model_key(std::string_view name, MetadataType type) {
    key("inkling2_loop." + std::string(name), type);
  }
};

struct IntegerOverride {std::string_view key;uint32_t type;uint64_t bits;bool array;};

void integer_entry(Metadata& m,std::string_view key,uint32_t value,bool layer,
                   const IntegerOverride* replacement) {
  const bool replace=replacement && replacement->key==key;
  const bool array=replace?replacement->array:layer;
  const uint32_t type=replace?replacement->type:layer?5u:4u;
  const uint64_t bits=replace?replacement->bits:value;
  const uint32_t width=type<=1?1u:type<=3?2u:type<=5?4u:(type==10 || type==11)?8u:0u;
  test_require(width!=0,"integer fixture requires an integer metadata type");
  m.model_key(key,array?Array:static_cast<MetadataType>(type));
  if (array) {append(m.bytes,type);append(m.bytes,uint64_t(layers));}
  for (uint32_t element=0;element<(array?layers:1u);++element)
    for (uint32_t byte=0;byte<width;++byte) m.bytes.push_back(uint8_t(bits>>(8u*byte)));
}

Metadata metadata(uint32_t positions, uint32_t expert_top,float route_scale,
                  const IntegerOverride* replacement) {
  Metadata m;
  m.key("general.architecture", String);
  append_string(m.bytes, "inkling2_loop");
  m.key("general.alignment", U32);
  append(m.bytes, alignment);

  using Integer = std::pair<std::string_view, uint32_t>;
  for (const auto& [key, value] : {
           Integer{"embedding_length", hidden}, {"block_count", layers}, {"context_length", positions},
           {"feed_forward_length", intermediate}, {"expert_feed_forward_length", intermediate},
           {"expert_count", experts}, {"expert_used_count", expert_top}, {"attn_res.block_size", block_size},
           {"loop.start", loop_start}, {"loop.end", loop_end}, {"loop.count", passes},
           {"loop.gate_rank", rank}, {"shortconv.l_cache", taps}, {"vocab_size", vocab},
           {"vocab_size_unpadded", unpadded_vocab}, {"attention.key_length", head_dim},
           {"attention.value_length", head_dim}, {"attention.key_length_swa", head_dim},
           {"attention.value_length_swa", head_dim}, {"attention.sliding_window", window},
           {"attention.relative_length", relative_width}, {"attention.relative_extent", relative_extent},
           {"attention.log_scale_floor", log_floor}, {"rope.dimension_count", 0}}) {
    integer_entry(m,key,value,false,replacement);
  }

  using Real = std::pair<std::string_view, float>;
  for (const auto& [key, value] : {
           Real{"attention.layer_norm_rms_epsilon", epsilon}, {"attention.qk_clip", qk_clip},
           {"attention.relative_clip", relative_clip}, {"attention.log_scale_alpha", log_alpha},
           {"activation.situ_beta", situ_beta}, {"activation.situ_linear_beta", situ_linear_beta},
           {"expert_weights_scale", route_scale}, {"final_logit_softcapping", logit_cap}}) {
    m.model_key(key, F32);
    const uint32_t bits=replacement && replacement->key==key?
        uint32_t(replacement->bits):std::bit_cast<uint32_t>(value);
    append(m.bytes, bits);
  }

  m.model_key("loop.varying", Bool);
  m.bytes.push_back(0);
  for (const auto& [key, value] : {Integer{"attention.head_count", heads},
                                 {"attention.head_count_kv", kv_heads}}) {
    integer_entry(m,key,value,true,replacement);
  }
  m.model_key("attention.sliding_window_pattern", Array);
  append(m.bytes, uint32_t(Bool));
  append(m.bytes, uint64_t(layers));
  for (uint32_t layer = 0; layer < layers; ++layer)
    m.bytes.push_back(layer % block_size != block_size - 1);
  return m;
}

struct Tensors {
  Bytes directory, data;
  uint64_t count = 0;
  uint32_t seed = 0x4fb192b3u;

  uint32_t sample() {
    seed = 1664525u * seed + 1013904223u;
    return seed >> 16;
  }

  void add(std::string_view name, GgufType type, std::initializer_list<uint64_t> dims,
           float amplitude = 0.0f, float center = 0.0f) {
    align(data);
    append_string(directory, name);
    append(directory, uint32_t(dims.size()));
    for (auto dim : dims) append(directory, dim);
    append(directory, uint32_t(type));
    append(directory, uint64_t(data.size()));
    ++count;

    const size_t elements = std::accumulate(dims.begin(), dims.end(), size_t(1),
                                            std::multiplies<>{});
    switch (type) {
      case GgufType::F32:
      case GgufType::BF16:
        for (size_t i = 0; i < elements; ++i) {
          const float value = center + float(int(sample()) - 32768) * (amplitude / 32768.0f);
          const auto bits = std::bit_cast<uint32_t>(value);
          if (type == GgufType::F32) append(data, bits);
          else append(data, uint16_t(bits >> 16));
        }
        break;
      case GgufType::Q8_0: {
        constexpr std::array<uint16_t, 3> scales{0x1d00, 0x1e00, 0x2000};
        // Keep the expert outputs large enough to affect logits after depth mixing.
        const uint32_t range = dims.size() == 3 ? 63 : 31;
        for (size_t block = 0; block < elements / 32; ++block) {
          append(data, scales[sample() % scales.size()]);
          for (uint32_t i = 0; i < 32; ++i)
            data.push_back(uint8_t(int(sample() % (2 * range + 1)) - int(range)));
        }
        break;
      }
      case GgufType::NVFP4: {
        constexpr std::array<uint8_t, 6> scales{0x07, 0x17, 0x19, 0x1c, 0x20, 0x22};
        const size_t start = data.size();
        for (size_t block = 0; block < elements / 64; ++block) {
          for (uint32_t group = 0; group < 4; ++group)
            data.push_back(scales[sample() % scales.size()]);
          for (uint32_t byte = 0; byte < 32; ++byte) data.push_back(uint8_t(sample()));
        }
        constexpr std::array<uint8_t, 36> known{
            0x01, 0x18, 0x25, 0x00,
            0xf1, 0x4e, 0x26, 0x79, 0xdd, 0x93, 0x35, 0x5c,
            0xb6, 0x86, 0x72, 0x04, 0x38, 0xc3, 0x1e, 0xfa,
            0xa5, 0x72, 0x0b, 0x83, 0x66, 0xa0, 0x9c, 0x2d,
            0xf7, 0x77, 0xff, 0x7f, 0xf7, 0x77, 0xff, 0x7f};
        std::ranges::copy(known, data.data() + start);
        break;
      }
      default:
        test_require(false, "unexpected fixture tensor type");
    }
  }
};

void add_layer(Tensors& tensors, uint32_t layer, bool bf16_dense) {
  using enum GgufType;
  const std::string prefix = "blk." + std::to_string(layer) + '.';
  auto weight = [&](std::string_view name, GgufType type, std::initializer_list<uint64_t> dims,
                    float amplitude = 0.0f, float center = 0.0f) {
    if (bf16_dense && type == Q8_0) { type = BF16; amplitude = 0.08f; }
    tensors.add(prefix + std::string(name) + ".weight", type, dims, amplitude, center);
  };
  constexpr uint32_t q_width = heads * head_dim, kv_width = kv_heads * head_dim;
  const bool full = layer % block_size == block_size - 1;
  weight("attn_q", Q8_0, {hidden, q_width});
  weight("attn_k", Q8_0, {hidden, kv_width});
  weight("attn_v", Q8_0, {hidden, kv_width});
  weight("attn_gate", Q8_0, {hidden, q_width});
  weight("attn_output", Q8_0, {q_width, hidden});
  weight("attn_rel", Q8_0, {hidden, relative_width * heads});
  weight("attn_rel_bias", F32, {relative_width, full ? relative_extent : window}, 0.85f);
  weight("attn_sink_proj", BF16, {hidden, heads}, 0.22f);
  weight("attn_q_clip", F32, {head_dim, heads}, 0.2f, 1.0f);
  weight("attn_rel_clip", F32, {relative_width, heads}, 0.2f, 1.0f);
  weight("attn_k_conv", F32, {taps, kv_width}, 0.48f);
  weight("attn_v_conv", F32, {taps, kv_width}, 0.48f);
  weight("attn_post_conv", F32, {taps, hidden}, 0.48f);
  if (layer) weight("attn_res_query", F32, {hidden, full ? 3u : 1u}, 0.45f);
  if (full) {
    for (const auto* branch : {"q", "k", "v"})
      weight(std::string("attn_") + branch + "_inp_norm", F32, {hidden}, 0.2f, 1.0f);
    weight("attn_k_conv_proj", BF16, {hidden, taps * kv_heads}, 0.13f);
    weight("attn_v_conv_proj", BF16, {hidden, taps * kv_heads}, 0.13f);
  } else {
    weight("attn_norm", F32, {hidden}, 0.2f, 1.0f);
  }

  weight("ffn_norm", F32, {hidden}, 0.2f, 1.0f);
  weight("ffn_res_query", F32, {hidden}, 0.45f);
  weight("ffn_post_conv", F32, {taps, hidden}, 0.48f);
  weight("ffn_gate_inp", F32, {hidden, experts}, 0.11f);
  const auto expert_type = bf16_dense || layer < 20 ? NVFP4 : Q8_0;
  weight("ffn_gate_up_exps", expert_type, {hidden, 2 * intermediate, experts});
  weight("ffn_down_exps", expert_type, {intermediate, hidden, experts});
  tensors.add(prefix + "exp_probs_b.bias", F32, {experts}, 0.18f);
  if (expert_type == NVFP4) {
    tensors.add(prefix + "ffn_gate_up_exps.scale", F32, {experts}, 0.26f, 0.9f);
    tensors.add(prefix + "ffn_down_exps.scale", F32, {experts}, 0.28f, 0.9f);
  }
  if (layer >= loop_start && layer < loop_end) {
    weight("loop_msg_query", F32, {hidden, 4}, 0.55f);
    for (const auto* branch : {"q", "k", "v", "ffn"}) {
      const std::string ctrl = std::string("loop_") + branch + "_ctrl_";
      weight(ctrl + "down", F32, {2 * hidden, rank}, 0.13f);
      weight(ctrl + "gain", F32, {rank, hidden}, 0.32f);
      weight(ctrl + "forget", F32, {rank, hidden}, 0.32f);
    }
  }
}

Bytes file_bytes(uint32_t positions, uint32_t expert_top, bool bf16_dense,float route_scale,
                 std::string_view extra_scale,const IntegerOverride* replacement=nullptr) {
  Tensors tensors;
  const auto dense_type = bf16_dense ? GgufType::BF16 : GgufType::Q8_0;
  tensors.add("token_embd.weight", dense_type, {hidden, vocab}, 0.15f);
  tensors.add("token_embd_norm.weight", GgufType::F32, {hidden}, 0.17f, 1.0f);
  tensors.add("output_res_query.weight", GgufType::F32, {hidden}, 0.65f);
  tensors.add("output_norm.weight", GgufType::F32, {hidden}, 0.19f, 1.0f);
  tensors.add("output.weight", dense_type, {hidden, vocab}, 0.15f);
  for (uint32_t layer = 0; layer < layers; ++layer) add_layer(tensors, layer, bf16_dense);
  if (!extra_scale.empty()) tensors.add(std::string(extra_scale),GgufType::F32,{1},0.f,2.f);
  const auto m = metadata(positions, expert_top,route_scale,replacement);
  Bytes bytes{'G', 'G', 'U', 'F'};
  append(bytes, uint32_t(3));
  append(bytes, tensors.count);
  append(bytes, m.count);
  bytes.insert(bytes.end(), m.bytes.begin(), m.bytes.end());
  bytes.insert(bytes.end(), tensors.directory.begin(), tensors.directory.end());
  align(bytes);
  bytes.insert(bytes.end(), tensors.data.begin(), tensors.data.end());
  return bytes;
}

void decode_nvfp4(std::span<const uint8_t, 36> block, std::span<float, 64> out) {
  constexpr float fp4[]{0, 0.5f, 1, 1.5f, 2, 3, 4, 6};
  // A block begins with four UE4M3 scales. Each next eight bytes encode a
  // 16-value group, with low nibbles in its first half and high in its second.
  for (size_t group = 0; group < 4; ++group) {
    const unsigned encoded = block[group];
    const unsigned exponent = (encoded >> 3) & 15;
    const unsigned fraction = encoded & 7;
    float scale = 0.0f;
    if (encoded != 0x7f)
      scale = exponent == 0 ? std::ldexp(float(fraction), -9)
                            : std::ldexp(float(8 + fraction), int(exponent) - 10);
    for (size_t i = 0; i < 16; ++i) {
      const unsigned packed = block[4 + group * 8 + i % 8];
      const unsigned code = (packed >> (i < 8 ? 0 : 4)) & 15;
      out[group * 16 + i] = (code & 8 ? -scale : scale) * fp4[code & 7];
    }
  }
}

GgufFile open_bytes(const Bytes& bytes) {
  struct TemporaryPath {
    std::string name;
    ~TemporaryPath() { unlink(name.c_str()); }
  };
  std::error_code error;
  const auto directory = std::filesystem::temp_directory_path(error);
  test_require(!error, "could not locate the synthetic GGUF temporary directory");
  auto name = (directory / "zero-runner-XXXXXX").string();
  const int fd = mkstemp(name.data());
  if (fd < 0) test_require(false, "could not create the synthetic GGUF");
  const TemporaryPath path{std::move(name)};
  auto* file = fdopen(fd, "wb");
  if (!file) {
    close(fd);
    test_require(false, "could not open the synthetic GGUF for writing");
  }
  const bool written = fwrite(bytes.data(), 1, bytes.size(), file) == bytes.size();
  if (fclose(file) != 0 || !written)
    test_require(false, "could not write the synthetic GGUF");
  return test_value(GgufFile::open(path.name));
}

}  // namespace

GgufFile open_fixture(uint32_t positions,uint32_t expert_top,bool missing_router,bool bf16_dense,
                     float route_scale,std::string_view extra_scale) {
  auto bytes = file_bytes(positions, expert_top, bf16_dense,route_scale,extra_scale);
  if (missing_router) {
    constexpr std::string_view name="blk.0.ffn_gate_inp.weight";
    const auto found=std::search(bytes.begin(),bytes.end(),name.begin(),name.end());
    test_require(found!=bytes.end(),"missing-router fixture has no router");
    *found='x';
  }
  return open_bytes(bytes);
}

GgufFile open_loop_down_fixture() {
  Tensors tensors;
  for (const auto* name : {"exact", "inexact"})
    tensors.add(name,GgufType::F32,{4608,64},0.f,-0.75f);
  // One nonzero low bit at the end must preserve the entire second F32 tensor.
  tensors.data[tensors.data.size()-4] |= 1u;
  Bytes bytes{'G','G','U','F'};
  append(bytes,uint32_t(3)); append(bytes,tensors.count); append(bytes,uint64_t(0));
  bytes.insert(bytes.end(),tensors.directory.begin(),tensors.directory.end());
  align(bytes);
  bytes.insert(bytes.end(),tensors.data.begin(),tensors.data.end());
  return open_bytes(bytes);
}

GgufFile open_integer_fixture(std::string_view key,uint32_t type,uint64_t bits,bool layer_array) {
  const IntegerOverride replacement{key,type,bits,layer_array};
  return open_bytes(file_bytes(16,top,false,expert_scale,{},&replacement));
}

GgufFile open_float_fixture(std::string_view key,float value) {
  const IntegerOverride replacement{key,6,std::bit_cast<uint32_t>(value),false};
  return open_bytes(file_bytes(16,top,false,expert_scale,{},&replacement));
}

std::vector<float> decode_fixture_tensor(const GgufFile& file, const GgufTensor& tensor) {
  const auto width = uint32_t(tensor.shape.front());
  const size_t count = std::accumulate(tensor.shape.begin(), tensor.shape.end(), size_t(1),
                                       std::multiplies<>{});
  const std::span<const uint8_t> raw(file.data() + tensor.byte_offset, tensor.byte_size);
  std::vector<float> out(count);
  switch (tensor.type) {
    case GgufType::F32:
      for (size_t i = 0; i < count; ++i) {
        uint32_t bits = 0;
        for (size_t j = 0; j < 4; ++j) bits |= uint32_t(raw[4 * i + j]) << (8 * j);
        out[i] = std::bit_cast<float>(bits);
      }
      break;
    case GgufType::BF16:
      for (size_t i = 0; i < count; ++i)
        out[i] = std::bit_cast<float>(uint32_t(raw[2 * i]) << 16 | uint32_t(raw[2 * i + 1]) << 24);
      break;
    case GgufType::Q8_0: {
      const size_t stride = test_value(q8_row_bytes(width));
      for (size_t row = 0; row < count / width; ++row)
        test_ok(q8_decode_row(raw.subspan(row * stride, stride), std::span(out).subspan(row * width, width)));
      break;
    }
    case GgufType::NVFP4:
      for (size_t block = 0; block < count / 64; ++block)
        decode_nvfp4(std::span<const uint8_t, 36>(raw.data() + 36 * block, 36),
                     std::span<float, 64>(out.data() + 64 * block, 64));
      break;
    default:
      test_require(false, "unexpected fixture tensor type");
  }
  return out;
}

}  // namespace zero::model_runner_test

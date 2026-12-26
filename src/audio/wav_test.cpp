#include "audio/wav.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <span>
#include <sys/mman.h>
#include <unistd.h>
#include <vector>

namespace {
using Bytes = std::vector<uint8_t>;
using zero::audio::parse_wav;
using zero::test_require;
using zero::test_value;

void set_u32(Bytes& bytes, size_t offset, uint32_t value) {
  test_require(offset <= bytes.size() && bytes.size() - offset >= 4, "u32 fixture bounds");
  for (size_t i = 0; i < 4; ++i) bytes[offset + i] = uint8_t(value >> (8 * i));
}
void set_u16(Bytes& bytes, size_t offset, uint16_t value) {
  test_require(offset <= bytes.size() && bytes.size() - offset >= 2, "u16 fixture bounds");
  bytes[offset] = uint8_t(value);
  bytes[offset + 1] = uint8_t(value >> 8);
}

void append_chunk(Bytes& bytes, std::string_view id, std::span<const uint8_t> data) {
  bytes.insert(bytes.end(), id.begin(), id.end());
  const size_t size_offset = bytes.size();
  bytes.resize(size_offset + 4);
  set_u32(bytes, size_offset, static_cast<uint32_t>(data.size()));
  bytes.insert(bytes.end(), data.begin(), data.end());
  if (data.size() % 2 == 1) bytes.push_back(0);
}

const Bytes kRiff = {'R', 'I', 'F', 'F', 0, 0, 0, 0, 'W', 'A', 'V', 'E'};
const Bytes kPcmFormat = {
    1, 0, 1, 0, 0x80, 0x3e, 0, 0, 0x00, 0x7d, 0, 0, 2, 0, 16, 0};
const Bytes kSamples = {0, 0x80, 0xff, 0x7f, 0, 0};

Bytes wave(const Bytes& format, const Bytes& samples) {
  Bytes bytes = kRiff;
  append_chunk(bytes, "fmt ", format);
  append_chunk(bytes, "data", samples);
  set_u32(bytes, 4, static_cast<uint32_t>(bytes.size() - 8));
  return bytes;
}

void check_pcm() {
  const auto bytes = wave(kPcmFormat, kSamples);
  const auto pcm = test_value(parse_wav(bytes, 3));
  test_require(pcm.sample_rate == 16000 && pcm.channels == 1 && pcm.stride == 2 &&
                   pcm.frames == 3, "PCM metadata");
  test_require(pcm.bytes.data() == bytes.data() + 44 && pcm.bytes.size() == kSamples.size(),
               "borrow the exact PCM payload");
  test_require(pcm.bytes[0] == 0 && pcm.bytes[1] == 0x80 &&
                   pcm.bytes[2] == 0xff && pcm.bytes[3] == 0x7f,
               "preserve signed PCM sample bytes");
  const auto over = parse_wav(bytes, 2);
  test_require(!over && over.error().code == zero::ErrorCode::validation && !parse_wav(bytes, 0),
               "reject over the frame budget");
}

void check_stereo_and_rates() {
  for (const uint32_t rate : {44100u, 48000u}) {
    auto format = kPcmFormat;
    set_u16(format, 2, 2);
    set_u32(format, 4, rate);
    set_u32(format, 8, rate * 4);
    set_u16(format, 12, 4);
    auto bytes = wave(format, Bytes{0, 0x80, 0xff, 0x7f, 0, 0, 1, 0});
    const auto pcm = test_value(parse_wav(bytes, 2));
    test_require(pcm.sample_rate == rate && pcm.channels == 2 && pcm.stride == 4 && pcm.frames == 2,
                 "borrow interleaved stereo PCM at its original sample rate");
    test_require(pcm.bytes.data() == bytes.data() + 44, "stereo samples are not copied");
    test_require(!parse_wav(wave(format, Bytes{0, 0, 0, 0, 0, 0}), 2), "reject partial stereo frame");
    set_u32(format, 8, rate * 2);
    test_require(!parse_wav(wave(format, Bytes{0, 0, 0, 0}), 2), "reject inconsistent stereo byte rate");
  }
}

void check_chunks_and_silence() {
  Bytes bytes = kRiff;
  append_chunk(bytes, "JUNK", Bytes{1, 2, 3});
  Bytes format = kPcmFormat;
  format.insert(format.end(), {0, 0});
  append_chunk(bytes, "fmt ", format);
  append_chunk(bytes, "LIST", Bytes{1, 0, 2, 0});
  const size_t data_start = bytes.size() + 8;
  append_chunk(bytes, "data", Bytes{0, 0, 0, 0});
  append_chunk(bytes, "JUNK", Bytes{0});
  set_u32(bytes, 4, static_cast<uint32_t>(bytes.size() - 8));
  const auto pcm = test_value(parse_wav(bytes, 2));
  test_require(pcm.frames == 2 && pcm.bytes.size() == 4 &&
                   pcm.bytes.data() == bytes.data() + data_start &&
                   pcm.bytes[0] == 0 && pcm.bytes[3] == 0, "valid silence with ancillary chunks");
}

// Each prefix ends against an unreadable page, so that a read past it faults in any build.
void check_prefixes(const Bytes& good) {
  const auto page = size_t(sysconf(_SC_PAGESIZE));
  void* const memory = mmap(nullptr, 2 * page, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  test_require(memory != MAP_FAILED && good.size() <= page, "map a guarded buffer");
  uint8_t* const end = static_cast<uint8_t*>(memory) + page;
  test_require(!mprotect(end, page, PROT_NONE), "guard page");
  for (size_t size = 0; size < good.size(); ++size) {
    std::copy_n(good.begin(), size, end - size);
    test_require(!parse_wav({end - size, size}, 3), "reject any truncated prefix");
  }
  test_require(!munmap(memory, 2 * page), "unmap the guarded buffer");
}

void check_bad_structure() {
  const auto good = wave(kPcmFormat, kSamples);
  check_prefixes(good);
  for (size_t offset : {size_t(0), size_t(8)}) {
    Bytes bad = good;
    bad[offset] = 'X';
    test_require(!parse_wav(bad, 3), "require little-endian RIFF/WAVE");
  }
  for (size_t offset : {size_t(4), size_t(16), size_t(40)}) {
    Bytes bad = good;
    set_u32(bad, offset, UINT32_MAX);
    test_require(!parse_wav(bad, 3), "reject out-of-bounds RIFF or chunk");
  }
  Bytes bad = good;
  append_chunk(bad, "JUNK", Bytes{1});
  bad.pop_back();
  set_u32(bad, 4, static_cast<uint32_t>(bad.size() - 8));
  test_require(!parse_wav(bad, 3), "require pad byte even after data");
  bad = good;
  bad.push_back(0);
  set_u32(bad, 4, static_cast<uint32_t>(bad.size() - 8));
  test_require(!parse_wav(bad, 3), "reject a partial chunk header");
  for (const auto name : {"fmt ", "data"}) {
    bad = good;
    append_chunk(bad, name, std::string_view(name) == "data" ? kSamples : kPcmFormat);
    set_u32(bad, 4, static_cast<uint32_t>(bad.size() - 8));
    test_require(!parse_wav(bad, 10), "reject a duplicate fmt or data chunk");
  }
  bad = kRiff;
  append_chunk(bad, "data", kSamples);
  set_u32(bad, 4, static_cast<uint32_t>(bad.size() - 8));
  test_require(!parse_wav(bad, 3), "require a format chunk");
  bad = kRiff;
  append_chunk(bad, "fmt ", kPcmFormat);
  set_u32(bad, 4, static_cast<uint32_t>(bad.size() - 8));
  test_require(!parse_wav(bad, 3), "require a data chunk");
}

void check_bad_format() {
  for (size_t offset : {size_t(0), size_t(2), size_t(4), size_t(8), size_t(12), size_t(14)}) {
    Bytes bad = kPcmFormat;
    bad[offset] ^= 1;
    test_require(!parse_wav(wave(bad, kSamples), 3), "reject incompatible PCM format field");
  }
  test_require(!parse_wav(wave(Bytes(15), kSamples), 3), "reject truncated format");
  Bytes bad = kPcmFormat;
  bad.insert(bad.end(), {1, 0});
  test_require(!parse_wav(wave(bad, kSamples), 3), "reject inconsistent format extension");
  test_require(!parse_wav(wave(kPcmFormat, {}), 3), "reject empty data");
  test_require(!parse_wav(wave(kPcmFormat, Bytes{0, 0, 0}), 3), "reject incomplete sample");
}

// A format whose byte rate and alignment agree with its channels and rate, so that only those two can be wrong.
Bytes pcm_format(uint16_t channels, uint32_t rate) {
  Bytes format = kPcmFormat;
  set_u16(format, 2, channels);
  set_u32(format, 4, rate);
  set_u32(format, 8, rate * channels * 2);
  set_u16(format, 12, uint16_t(channels * 2));
  return format;
}

bool refused(const Bytes& format, zero::ErrorCode code) {
  const auto pcm = parse_wav(wave(format, kSamples), 3);
  return !pcm && pcm.error().code == code;
}

void check_limits() {
  for (const uint32_t rate : {8000u, 192000u})
    test_require(test_value(parse_wav(wave(pcm_format(1, rate), kSamples), 3)).sample_rate == rate, "rate limits");
  for (const uint32_t rate : {0u, 7999u, 192001u, 0x80000000u})
    test_require(refused(pcm_format(1, rate), zero::ErrorCode::unsupported), "rate outside 8 to 192 kHz");
  for (const uint16_t channels : {uint16_t(0), uint16_t(3)})
    test_require(refused(pcm_format(channels, 16000), zero::ErrorCode::unsupported), "neither mono nor stereo");
}

// WAVEFORMATEXTENSIBLE: tag 0xFFFE, then an extension of 22 bytes holding the valid bits, a speaker mask and the
// sample format's GUID, which for PCM is 00000001-0000-0010-8000-00aa00389b71.
Bytes extensible(Bytes format) {
  set_u16(format, 0, 0xfffe);
  const Bytes extension = {22, 0, 16, 0, 4, 0, 0, 0,
                           1, 0, 0, 0, 0, 0, 0x10, 0, 0x80, 0, 0, 0xaa, 0, 0x38, 0x9b, 0x71};
  format.insert(format.end(), extension.begin(), extension.end());
  return format;
}

void check_extensible() {
  for (const uint16_t channels : {uint16_t(1), uint16_t(2)}) {
    const Bytes bytes = wave(extensible(pcm_format(channels, 16000)), Bytes{1, 2, 3, 4});
    const auto pcm = test_value(parse_wav(bytes, 2));
    test_require(pcm.channels == channels && pcm.sample_rate == 16000 && pcm.frames == 4u / (2 * channels) &&
                     pcm.bytes.data() == bytes.data() + 68, "extensible PCM16");
  }
  const Bytes good = extensible(kPcmFormat);
  // Valid bits, the sub-format's tag (3 is float) and the end of its GUID.
  for (const auto& [offset, value] : {std::pair<size_t, uint8_t>{18, 12}, {24, 3}, {39, 0}}) {
    Bytes bad = good;
    bad[offset] = value;
    test_require(refused(bad, zero::ErrorCode::unsupported), "extensible but not PCM16");
  }
  Bytes bad = good;
  set_u16(bad, 16, 20);
  test_require(refused(bad, zero::ErrorCode::validation), "extension size");
  bad = good;
  set_u16(bad, 0, 1);
  test_require(refused(bad, zero::ErrorCode::validation), "a PCM tag has no such extension");
  bad = kPcmFormat;
  set_u16(bad, 0, 0xfffe);
  test_require(refused(bad, zero::ErrorCode::unsupported), "the extensible tag without its extension");
  test_require(refused(extensible(pcm_format(3, 16000)), zero::ErrorCode::unsupported),
               "extensible keeps the channel rule");
}
}

int main() {
  check_limits();
  check_extensible();
  check_pcm();
  check_stereo_and_rates();
  check_chunks_and_silence();
  check_bad_structure();
  check_bad_format();
}

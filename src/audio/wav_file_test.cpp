#include "audio/wav_file.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cerrno>
#include <cstdlib>
#include <fcntl.h>
#include <string>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
using audio::WavFile;

bool says(const Error& error, std::string_view text) { return error.message.find(text) != std::string::npos; }

void write_file(const char* path, std::span<const uint8_t> bytes) {
  const int fd=open(path,O_WRONLY|O_TRUNC);
  test_require(fd>=0 && write(fd,bytes.data(),bytes.size())==ssize_t(bytes.size()),"write WAV");
  close(fd);
}

// Every refusal names the file, and a failed system call says why.
void errors(const char* path) {
  const auto missing=WavFile::open("build/no-such-audio.wav");
  test_require(!missing && missing.error().code==ErrorCode::io && missing.error().native_code==ENOENT &&
      says(missing.error(),"build/no-such-audio.wav") && says(missing.error(),"No such file"),"a missing file");
  const auto directory=WavFile::open(".");
  test_require(!directory && says(directory.error(),"not a regular file: ."),"a directory");
  const auto empty=WavFile::open(path);
  test_require(!empty && empty.error().code==ErrorCode::validation && says(empty.error(),path),"an empty file");
  constexpr std::string_view text="not audio at all";
  write_file(path,{reinterpret_cast<const uint8_t*>(text.data()),text.size()});
  const auto other=WavFile::open(path);
  test_require(!other && other.error().code==ErrorCode::validation && says(other.error(),"invalid WAV") &&
      says(other.error(),path),"a file that is not a WAV");
}

void small(const char* path) {
  constexpr char wav[]="RIFF\x26\0\0\0WAVEfmt \x10\0\0\0\1\0\1\0\x80\x3e\0\0\0\x7d\0\0\2\0\x10\0data\2\0\0\0\1\2";
  write_file(path,{reinterpret_cast<const uint8_t*>(wav),sizeof(wav)-1});
  auto file=test_value(WavFile::open(path));
  auto moved=std::move(file);
  test_require(moved.pcm_offset() == 44, "PCM starts after the RIFF chunks");
  test_ok(moved.discard(0, 1));
  test_require(!moved.discard(1, 2) && !moved.discard(1, 0), "reject invalid mapping ranges");
  auto view=moved.pcm();
  test_require(view.frames==1 && view.bytes[0]==1 && view.bytes[1]==2,"borrowed PCM survives a file move");
}

// Discarding any interval of a file several pages long succeeds and leaves every sample as it was.
void pages(const char* path, uint16_t channels) {
  constexpr uint32_t frames=10000;
  const uint32_t stride=2u*channels, data=frames*stride;
  std::vector<uint8_t> bytes={'R','I','F','F',0,0,0,0,'W','A','V','E','f','m','t',' ',16,0,0,0,1,0,uint8_t(channels),0,
      0x80,0x3e,0,0,0,0,0,0,uint8_t(stride),0,16,0,'d','a','t','a',0,0,0,0};
  const auto put=[&](size_t at,uint32_t value) { for (size_t i=0;i<4;++i) bytes[at+i]=uint8_t(value>>(8*i)); };
  put(4,36+data); put(28,16000*stride); put(40,data);
  for (uint32_t i=0;i<data;++i) bytes.push_back(uint8_t(i*31+i/257));
  write_file(path,bytes);
  const auto file=test_value(WavFile::open(path));
  const auto unchanged=[&] { return std::ranges::equal(file.pcm().bytes,std::span(bytes).subspan(44)); };
  test_require(file.pcm().frames==frames && unchanged(),"a file over several pages");
  for (const uint32_t step:{1u,999u,2048u,4096u,frames}) {
    for (uint32_t begin=0;begin<frames;begin+=step) test_ok(file.discard(begin,std::min(frames,begin+step)));
    test_require(unchanged(),"discarded pages read back");
  }
  test_ok(file.discard(frames,frames));
  test_require(!file.discard(0,frames+1),"an interval past the end");
}
}

int main() {
  char path[]="/tmp/zero-wav-XXXXXX";
  const int fd=mkstemp(path);
  test_require(fd>=0,"create WAV fixture");
  close(fd);
  errors(path);
  small(path);
  pages(path,1);
  pages(path,2);
  unlink(path);
}

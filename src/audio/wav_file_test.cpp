#include "audio/wav_file.hpp"
#include "core/test_support.hpp"
#include <cstdio>
#include <unistd.h>

int main() {
  using namespace zero;
  using audio::WavFile;
  test_require(!WavFile::open("build/no-such-audio.wav") && !WavFile::open("."),"invalid WAV file");
  char path[]="/tmp/zero-wav-XXXXXX";
  const int fd=mkstemp(path);
  test_require(fd>=0,"create WAV fixture");
  test_require(!WavFile::open(path),"empty WAV");
  constexpr char wav[]="RIFF\x26\0\0\0WAVEfmt \x10\0\0\0\1\0\1\0\x80\x3e\0\0\0\x7d\0\0\2\0\x10\0data\2\0\0\0\1\2";
  test_require(write(fd,wav,sizeof(wav)-1)==ssize_t(sizeof(wav)-1),"write WAV");
  close(fd);
  auto file=test_value(WavFile::open(path));
  unlink(path);
  auto moved=std::move(file);
  test_require(moved.pcm_offset() == 44, "PCM starts after the RIFF chunks");
  test_ok(moved.discard(0, 1));
  test_require(!moved.discard(1, 2) && !moved.discard(1, 0), "reject invalid mapping ranges");
  auto view=moved.pcm();
  test_require(view.frames==1 && view.bytes[0]==1 && view.bytes[1]==2,"borrowed PCM survives file move and unlink");
}

#pragma once
#include "model/projector.hpp"
#include <fstream>

namespace zero {
// The quality check and projector benchmark use the same local-only fixtures.
[[nodiscard]] inline Result<ImageBytes> vision_fixture(const char* path) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  const auto size=in.tellg();
  if (size<=0 || size>std::streamoff(max_image_bytes)) return failure("invalid image fixture "+std::string(path));
  ImageBytes image(static_cast<size_t>(size));
  if (!in.seekg(0).read(reinterpret_cast<char*>(image.data()),size))
    return failure("could not read image fixture "+std::string(path),ErrorCode::io);
  return image;
}

// Different JPEG comments give distinct byte keys without more test assets.
[[nodiscard]] inline Result<ImageBytes> tagged_jpeg(const ImageBytes& jpeg,uint8_t tag) {
  if (jpeg.size()<2 || jpeg[0]!=0xff || jpeg[1]!=0xd8) return failure("expected newspaper JPEG");
  ImageBytes copy{0xff,0xd8,0xff,0xfe,0,3,tag};
  copy.insert(copy.end(),jpeg.begin()+2,jpeg.end());
  return copy;
}
}

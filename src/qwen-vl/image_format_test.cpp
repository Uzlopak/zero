#include "qwen-vl/image_format.hpp"
#include "core/test_support.hpp"
#include <array>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;
using enum ImageFormat;
using Bytes = std::vector<uint8_t>;

struct Fixture {
  ImageFormat format;
  std::string_view filename, mime;
  size_t broken_size;
  uint32_t width, height;
  Bytes bytes;
};

const Fixture kFixtures[] = {
    {bmp, "a.bmp", "image/bmp", 14, 1, 1, {
        'B','M',58,0,0,0, 0,0,0,0, 54,0,0,0, 40,0,0,0, 1,0,0,0, 1,0,0,0,
        1,0,24,0, 0,0,0,0, 4,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0}},
    {etc2, "a.pkm", "image/x-pkm", 8, 4, 4, {
        'P','K','M',' ','2','0',0,1, 0,4,0,4,0,4,0,4, 0,0,0,0,0,0,0,0}},
    {gif, "a.gif", "image/gif", 11, 1, 1, {
        'G','I','F','8','9','a',1,0,1,0,0x80,0,0, 0,0,0,0xff,0xff,0xff,
        0x2c,0,0,0,0,1,0,1,0,0, 2,2,0x44,1,0,0x3b}},
    {handsum, "a.handsum", "image/x-handsum", 2, 16, 16, {0xfe, 0xd6, 0x0f}},
    {jpeg, "a.JpEg", "image/jpeg", 99, 1, 1, {
        0xff,0xd8,0xff,0xe0,0x00,0x10,0x4a,0x46,0x49,0x46,0x00,0x01,0x01,0x00,0x00,0x01,
        0x00,0x01,0x00,0x00,0xff,0xdb,0x00,0x43,0x00,0x08,0x06,0x06,0x07,0x06,0x05,0x08,
        0x07,0x07,0x07,0x09,0x09,0x08,0x0a,0x0c,0x14,0x0d,0x0c,0x0b,0x0b,0x0c,0x19,0x12,
        0x13,0x0f,0x14,0x1d,0x1a,0x1f,0x1e,0x1d,0x1a,0x1c,0x1c,0x20,0x24,0x2e,0x27,0x20,
        0x22,0x2c,0x23,0x1c,0x1c,0x28,0x37,0x29,0x2c,0x30,0x31,0x34,0x34,0x34,0x1f,0x27,
        0x39,0x3d,0x38,0x32,0x3c,0x2e,0x33,0x34,0x32,0xff,0xc0,0x00,0x0b,0x08,0x00,0x01,
        0x00,0x01,0x01,0x01,0x11,0x00,0xff,0xc4,0x00,0x14,0x00,0x01,0x00,0x00,0x00,0x00,
        0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x08,0xff,0xc4,0x00,0x14,
        0x10,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
        0x00,0x00,0xff,0xda,0x00,0x08,0x01,0x01,0x00,0x00,0x3f,0x00,0x3f,0xbf,0xff,0xd9}},
    {nie, "a.nie", "image/x-nie", 11, 1, 1, {
        'n',0xc3,0xaf,'E',0xff,'b','n','4', 1,0,0,0, 1,0,0,0, 0,0,0,255}},
    {netpbm, "a.ppm", "image/x-portable-pixmap", 7, 2, 1, {'P','6','\n','2',' ','1','\n','2','5','5','\n',0,0,0,1,2,3}},
    {png, "a.PNG", "IMAGE/PNG", 29, 1, 1, {
        0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a,0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,
        0x00,0x00,0x00,0x01,0x00,0x00,0x00,0x01,0x08,0x00,0x00,0x00,0x00,0x3a,0x7e,0x9b,
        0x55,0x00,0x00,0x00,0x0a,0x49,0x44,0x41,0x54,0x78,0xda,0x63,0x60,0x00,0x00,0x00,
        0x02,0x00,0x01,0xe5,0x27,0xde,0xfc,0x00,0x00,0x00,0x00,0x49,0x45,0x4e,0x44,0xae,
        0x42,0x60,0x82}},
    {qoi, "a.qoi", "image/qoi", 11, 1, 1, {'q','o','i','f',0,0,0,1,0,0,0,1,3,0,0xc0,0,0,0,0,0,0,0,1}},
    {tga, "a.tga", "image/x-tga", 17, 1, 1, {0,0,2,0,0,0,0,0,0,0,0,0,1,0,1,0,24,0,0,0,0}},
    {thumbhash, "a.thumbhash", "image/x-thumbhash", 7, 32, 32, {0xc3,0xbe,0xfe,0,0,0,7,0}},
    {wbmp, "a.wbmp", "image/vnd.wap.wbmp", 3, 1, 1, {0,0,1,1,0x80}},
    {webp, "a.webp", "image/webp", 24, 1, 1, {
        0x52,0x49,0x46,0x46,0x1a,0x00,0x00,0x00,0x57,0x45,0x42,0x50,0x56,0x50,0x38,0x4c,
        0x0e,0x00,0x00,0x00,0x2f,0x00,0x00,0x00,0x00,0x07,0x10,0x11,0xfd,0x0f,0x44,0x44,
        0xff,0x03}},
};

void check_formats() {
  test_require(image_formats().size() == std::size(kFixtures), "complete Wuffs still-image format table");
  for (const auto& fixture : kFixtures) {
    const auto& [format, filename, mime, broken_size, width, height, bytes] = fixture;
    const auto labels = ImageLabels{filename, mime};
    const auto header = test_value(inspect_image(bytes));
    test_require(header == ImageHeader{format, width, height}, filename);
    test_require(test_value(inspect_image(bytes, labels)) == header, "labels preserve byte-derived identity");
    test_require(test_value(inspect_image(bytes, {"no_extension", ""})) == header, "extensionless label changes identity");
    test_require(test_value(inspect_image(bytes, {"file.unknown", ""})) == header, "unrecognized extension changes identity");

    const ImageLabels conflicting = format == png ? ImageLabels{"a.jpg", "image/jpeg"} : ImageLabels{"a.png", "image/png"};
    test_require(!inspect_image(bytes, conflicting), "conflicting filename and MIME");
    test_require(!inspect_image(bytes, {conflicting.filename, mime}), "conflicting filename");
    test_require(!inspect_image(bytes, {filename, conflicting.mime_type}), "conflicting MIME");
    test_require(test_value(inspect_image(bytes, labels)) == header, "correct labels after conflict");
    test_require(!inspect_image(std::span(bytes).first(broken_size), labels), "truncated header");
  }
}

void check_malformed() {
  test_require(!inspect_image({}), "empty image");
  test_require(!inspect_image(std::array<uint8_t, 4>{'P','5','x',0}), "unknown Netpbm signature");
  test_require(!inspect_image(std::array<uint8_t, 6>{'I','I',42,0,0,0}, {"a.png", "image/png"}), "unsupported TIFF");
  const auto pgm = std::array<uint8_t, 12>{'P','5','\n','1',' ','1','\n','2','5','5','\n',0};
  test_require(test_value(inspect_image(pgm, {"a.pgm", "image/x-portable-graymap"})).format == netpbm, "binary PGM");
  test_require(!inspect_image(pgm, {"a.ppm", "image/x-portable-graymap"}), "PGM mislabeled as PPM");
  test_require(!inspect_image(pgm, {"a.pgm", "image/x-portable-pixmap"}), "PGM with PPM MIME");
  test_require(!inspect_image(pgm, {"a.pgm", "text/plain"}), "unsupported MIME");

  const auto qoi_header = [](uint32_t width, uint32_t height) {
    return std::array<uint8_t, 14>{'q','o','i','f',
        uint8_t(width >> 24),uint8_t(width >> 16),uint8_t(width >> 8),uint8_t(width),
        uint8_t(height >> 24),uint8_t(height >> 16),uint8_t(height >> 8),uint8_t(height),3,0};
  };
  test_require(!inspect_image(qoi_header(0, 1)), "zero width");
  test_require(!inspect_image(qoi_header(1, 0)), "zero height");
  test_require(!inspect_image(qoi_header(0xffffffffu, 0xffffffffu)), "overflow-safe image bounds");
  test_require(!inspect_image(qoi_header(8000, 4001)), "more than 32 million pixels");
  test_require(test_value(inspect_image(qoi_header(8000, 4000))).width == 8000, "32 million pixel boundary");
  test_require(!inspect_image(qoi_header(201, 1)) && !inspect_image(qoi_header(1, 201)), "maximum aspect ratio");
  test_require(test_value(inspect_image(qoi_header(1, 200))).height == 200, "200 to 1 aspect ratio boundary");
  const auto small = qoi_header(1, 2);
  Bytes padded(small.begin(), small.end());
  padded.resize((16u << 20) + 1);
  test_require(test_value(inspect_image(std::span(padded).first(16u << 20))) == ImageHeader{qoi, 1, 2},
               "16 MiB compressed size boundary");
  test_require(!inspect_image(padded), "valid header above compressed size limit");

  const auto animated_nie = std::array<uint8_t, 16>{
      'n',0xc3,0xaf,'A',0xff,'b','n','4', 1,0,0,0, 1,0,0,0};
  test_require(!inspect_image(animated_nie), "animated NIE container signature");
  const auto animated_webp = std::array<uint8_t, 30>{
      'R','I','F','F',22,0,0,0,'W','E','B','P','V','P','8','X',10,0,0,0,2,0,0,0,0,0,0,0,0,0};
  test_require(!inspect_image(animated_webp), "animated WebP header");
}
}  // namespace

int main() {
  check_formats();
  check_malformed();
}

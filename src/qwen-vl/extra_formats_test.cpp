#include "qwen-vl/decode.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <fstream>
#include <iterator>
#include <vector>

using namespace zero;
using namespace zero::vl;

int main() {
  // 2x1, 24-bit BMP: red then blue, with two bytes of row padding.
  constexpr std::array<uint8_t, 62> bmp{
    'B','M',62,0,0,0,0,0,0,0,54,0,0,0,40,0,0,0,
    2,0,0,0,1,0,0,0,1,0,24,0,0,0,0,0,8,0,0,0,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
    0,0,255,255,0,0,0,0};
  constexpr std::array<uint8_t, 6> expected{255,0,0,0,0,255};
  DecodeWorkspace workspace;
  const auto image = test_value(decode_image(bmp, workspace, {.filename="fixture.bmp", .mime_type="image/bmp"}));
  test_require(image.header == ImageHeader{ImageFormat::bmp, 2, 1}, "BMP dimensions");
  test_require(image.channels == 3 && image.stride == 6, "BMP layout");
  test_require(std::ranges::equal(image.pixels, expected), "BMP pixels");
  test_require(!decode_image(std::span(bmp).first(59), workspace), "truncated BMP");
  test_require(!decode_image(bmp, workspace, {.filename="wrong.png", .mime_type={}}), "BMP conflicting filename");
  test_require(!decode_image(bmp, workspace, {.filename={}, .mime_type="image/png"}), "BMP conflicting MIME");
  auto invalid = bmp;
  invalid[18] = 0;
  test_require(!decode_image(invalid, workspace), "zero BMP width");
  invalid = bmp;
  invalid[28] = 0;
  test_require(!decode_image(invalid, workspace), "invalid BMP depth");
  invalid = bmp;
  invalid[18] = 201;
  test_require(!decode_image(invalid, workspace), "BMP aspect ratio limit");
  invalid = bmp;
  std::fill_n(invalid.begin() + 22, 4, uint8_t{0xff});
  const auto top_down = test_value(decode_image(invalid, workspace));
  test_require(std::ranges::equal(top_down.pixels, expected), "top-down BMP pixels");
  std::vector<uint8_t> indexed(bmp.begin(), bmp.begin() + 54);
  indexed[2] = 66;
  indexed[10] = 62;
  indexed[28] = 8;
  indexed[34] = 4;
  indexed[46] = 2;
  indexed.insert(indexed.end(), {0, 0, 255, 0, 255, 0, 0, 0, 0, 1, 0, 0});
  const auto palette = test_value(decode_image(indexed, workspace));
  test_require(std::ranges::equal(palette.pixels, expected), "indexed BMP palette pixels");
  test_require(!decode_image(std::span(indexed).first(indexed.size() - 3), workspace),
               "truncated indexed BMP pixels");
  std::vector<uint8_t> alpha(130, 0);
  std::copy_n(bmp.begin(), 54, alpha.begin());
  alpha[2] = 130;
  alpha[10] = 122;
  alpha[14] = 108;
  alpha[28] = 32;
  alpha[30] = 3;
  alpha[56] = 255;  // red mask 0x00ff0000
  alpha[59] = 255;  // green mask 0x0000ff00
  alpha[62] = 255;  // blue mask 0x000000ff
  alpha[69] = 255;  // alpha mask 0xff000000
  constexpr std::array<uint8_t, 8> alpha_input{50,100,200,0,50,100,200,128};
  std::ranges::copy(alpha_input, alpha.begin() + 122);
  constexpr std::array<uint8_t, 8> alpha_expected{200,100,50,0,200,100,50,128};
  const auto transparent = test_value(decode_image(alpha, workspace));
  test_require(transparent.channels == 4 && std::ranges::equal(transparent.pixels, alpha_expected),
               "BMP retains straight RGB and alpha");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused = test_value(decode_image(bmp, workspace));
  test_require(std::ranges::equal(reused.pixels, expected), "BMP overwrites poisoned workspace");

  constexpr std::array<uint8_t, 24> tga{
      0,0,2,0,0,0,0,0,0,0,0,0,2,0,1,0,24,0x20,
      0,0,255,255,0,0};
  const auto tga_image = test_value(decode_image(tga, workspace, {.filename="fixture.tga", .mime_type="image/x-tga"}));
  test_require(tga_image.header == ImageHeader{ImageFormat::tga, 2, 1}, "TGA dimensions");
  test_require(tga_image.channels == 3 && std::ranges::equal(tga_image.pixels, expected), "TGA pixels");
  test_require(!decode_image(std::span(tga).first(tga.size() - 1), workspace), "truncated TGA pixels");
  test_require(!decode_image(tga, workspace, {.filename="wrong.bmp", .mime_type={}}), "TGA conflicting filename");
  test_require(!decode_image(tga, workspace, {.filename={}, .mime_type="image/bmp"}), "TGA conflicting MIME");
  std::vector<uint8_t> tga_alpha(tga.begin(), tga.begin() + 18);
  tga_alpha[16] = 32;
  tga_alpha[17] = 0x28;
  tga_alpha.insert(tga_alpha.end(), alpha_input.begin(), alpha_input.end());
  const auto tga_transparent = test_value(decode_image(tga_alpha, workspace));
  test_require(tga_transparent.channels == 4 && std::ranges::equal(tga_transparent.pixels, alpha_expected),
               "TGA retains straight RGB and alpha");
  std::vector<uint8_t> tga_rle(tga.begin(), tga.begin() + 18);
  tga_rle[2] = 10;
  tga_rle.push_back(1);
  tga_rle.insert(tga_rle.end(), tga.begin() + 18, tga.end());
  const auto rle = test_value(decode_image(tga_rle, workspace));
  test_require(std::ranges::equal(rle.pixels, expected), "TGA RLE pixels");
  test_require(!decode_image(std::span(tga_rle).first(tga_rle.size() - 1), workspace), "truncated TGA RLE");
  auto bad_tga = tga;
  bad_tga[12] = 0;
  test_require(!decode_image(bad_tga, workspace), "zero TGA width");
  bad_tga = tga;
  bad_tga[12] = 201;
  test_require(!decode_image(bad_tga, workspace), "TGA aspect ratio limit");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused_tga = test_value(decode_image(tga_alpha, workspace));
  test_require(std::ranges::equal(reused_tga.pixels, alpha_expected), "TGA overwrites poisoned workspace");

  constexpr std::array<uint8_t, 17> ppm{'P','6','\n','2',' ','1','\n','2','5','5','\n',
                                         255,0,0,0,0,255};
  const auto ppm_image = test_value(decode_image(ppm, workspace, {.filename="fixture.ppm", .mime_type="image/x-portable-pixmap"}));
  test_require(ppm_image.header == ImageHeader{ImageFormat::netpbm, 2, 1}, "PPM dimensions");
  test_require(ppm_image.channels == 3 && std::ranges::equal(ppm_image.pixels, expected), "PPM pixels");
  test_require(!decode_image(std::span(ppm).first(ppm.size() - 1), workspace), "truncated PPM pixels");
  test_require(!decode_image(ppm, workspace, {.filename="fixture.pgm", .mime_type={}}), "PPM grayscale label conflict");
  test_require(!decode_image(ppm, workspace, {.filename={}, .mime_type="image/x-portable-graymap"}), "PPM grayscale MIME conflict");
  constexpr std::array<uint8_t, 13> pgm{'P','5','\n','2',' ','1','\n','2','5','5','\n', 17, 200};
  constexpr std::array<uint8_t, 6> gray{17,17,17,200,200,200};
  const auto pgm_image = test_value(decode_image(pgm, workspace, {.filename="fixture.pgm", .mime_type="image/x-portable-graymap"}));
  test_require(pgm_image.header == ImageHeader{ImageFormat::netpbm, 2, 1}, "PGM dimensions");
  test_require(pgm_image.channels == 3 && std::ranges::equal(pgm_image.pixels, gray), "PGM grayscale pixels");
  test_require(!decode_image(pgm, workspace, {.filename="fixture.ppm", .mime_type={}}), "PGM pixmap label conflict");
  test_require(!decode_image(std::span(pgm).first(pgm.size() - 1), workspace), "truncated PGM pixels");
  constexpr std::array<uint8_t, 17> pgm16{'P','5','\n','2',' ','1','\n','6','5','5','3','5','\n', 0,0,255,255};
  constexpr std::array<uint8_t, 6> gray16{0,0,0,255,255,255};
  const auto pgm16_image = test_value(decode_image(pgm16, workspace));
  test_require(std::ranges::equal(pgm16_image.pixels, gray16), "16-bit PGM endpoint pixels");
  auto bad_ppm = ppm;
  bad_ppm[3] = '0';
  test_require(!decode_image(bad_ppm, workspace), "zero Netpbm width");
  bad_ppm = ppm;
  bad_ppm[7] = '0';
  bad_ppm[8] = '0';
  bad_ppm[9] = '0';
  test_require(!decode_image(bad_ppm, workspace), "zero Netpbm sample maximum");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused_pgm = test_value(decode_image(pgm, workspace));
  test_require(std::ranges::equal(reused_pgm.pixels, gray), "Netpbm overwrites poisoned workspace");

  constexpr std::array<uint8_t, 30> qoi{'q','o','i','f',0,0,0,2,0,0,0,1,3,0,
      0xfe,255,0,0,0xfe,0,0,255,0,0,0,0,0,0,0,1};
  const auto qoi_image = test_value(decode_image(qoi, workspace, {.filename="fixture.qoi", .mime_type="image/qoi"}));
  test_require(qoi_image.header == ImageHeader{ImageFormat::qoi, 2, 1}, "QOI dimensions");
  constexpr std::array<uint8_t, 8> qoi_opaque{255,0,0,255,0,0,255,255};
  test_require(qoi_image.channels == 4 && std::ranges::equal(qoi_image.pixels, qoi_opaque), "QOI pixels");
  test_require(!decode_image(std::span(qoi).first(qoi.size() - 3), workspace), "truncated QOI");
  test_require(!decode_image(qoi, workspace, {.filename="wrong.bmp", .mime_type={}}), "QOI conflicting filename");
  test_require(!decode_image(qoi, workspace, {.filename={}, .mime_type="image/bmp"}), "QOI conflicting MIME");
  constexpr std::array<uint8_t, 32> qoi_alpha{'q','o','i','f',0,0,0,2,0,0,0,1,4,0,
      0xff,200,100,50,0,0xff,200,100,50,128,0,0,0,0,0,0,0,1};
  const auto qoi_transparent = test_value(decode_image(qoi_alpha, workspace));
  test_require(qoi_transparent.channels == 4 && std::ranges::equal(qoi_transparent.pixels, alpha_expected),
               "QOI retains straight RGB and alpha");
  auto qoi_informational_channels = qoi_alpha;
  qoi_informational_channels[12] = 3;
  const auto qoi_unhinted_alpha = test_value(decode_image(qoi_informational_channels, workspace));
  test_require(qoi_unhinted_alpha.channels == 4 && std::ranges::equal(qoi_unhinted_alpha.pixels, alpha_expected),
               "QOI channels hint does not discard alpha");
  auto bad_qoi = qoi;
  bad_qoi[7] = 0;
  test_require(!decode_image(bad_qoi, workspace), "zero QOI width");
  bad_qoi = qoi;
  bad_qoi[7] = 201;
  test_require(!decode_image(bad_qoi, workspace), "QOI aspect ratio limit");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused_qoi = test_value(decode_image(qoi_alpha, workspace));
  test_require(std::ranges::equal(reused_qoi.pixels, alpha_expected), "QOI overwrites poisoned workspace");
  constexpr std::array<uint8_t, 27> qoi_run{'q','o','i','f',0,0,0,2,0,0,0,1,3,0,
      0xfe,255,0,0,0xc0,0,0,0,0,0,0,0,1};
  constexpr std::array<uint8_t, 8> twice_red{255,0,0,255,255,0,0,255};
  const auto run = test_value(decode_image(qoi_run, workspace));
  test_require(std::ranges::equal(run.pixels, twice_red), "QOI run opcode");
  auto qoi_index = qoi_run;
  qoi_index[18] = 50;
  const auto index = test_value(decode_image(qoi_index, workspace));
  test_require(std::ranges::equal(index.pixels, twice_red), "QOI index opcode");

  constexpr std::array<uint8_t, 5> wbmp{0,0,2,1,0x80};
  constexpr std::array<uint8_t, 6> monochrome{255,255,255,0,0,0};
  const auto wbmp_image = test_value(decode_image(wbmp, workspace, {.filename="fixture.wbmp", .mime_type="image/vnd.wap.wbmp"}));
  test_require(wbmp_image.header == ImageHeader{ImageFormat::wbmp, 2, 1}, "WBMP dimensions");
  test_require(wbmp_image.channels == 3 && std::ranges::equal(wbmp_image.pixels, monochrome), "WBMP pixels");
  test_require(!decode_image(std::span(wbmp).first(wbmp.size() - 1), workspace), "truncated WBMP pixels");
  test_require(!decode_image(wbmp, workspace, {.filename="wrong.tga", .mime_type={}}), "WBMP conflicting filename");
  test_require(!decode_image(wbmp, workspace, {.filename={}, .mime_type="image/x-tga"}), "WBMP conflicting MIME");
  constexpr std::array<uint8_t, 6> wbmp_unaligned{0,0,9,1,0x80,0x80};
  constexpr std::array<uint8_t, 27> mono9{255,255,255,0,0,0,0,0,0,0,0,0,0,0,0,
                                         0,0,0,0,0,0,0,0,0,255,255,255};
  const auto wbmp9 = test_value(decode_image(wbmp_unaligned, workspace));
  test_require(std::ranges::equal(wbmp9.pixels, mono9), "WBMP row padding and bit order");
  auto bad_wbmp = wbmp;
  bad_wbmp[2] = 0;
  test_require(!decode_image(bad_wbmp, workspace), "zero WBMP width");
  bad_wbmp = wbmp;
  bad_wbmp[2] = 201;
  test_require(!decode_image(bad_wbmp, workspace), "invalid WBMP variable length width");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused_wbmp = test_value(decode_image(wbmp, workspace));
  test_require(std::ranges::equal(reused_wbmp.pixels, monochrome), "WBMP overwrites poisoned workspace");

  constexpr std::array<uint8_t, 24> etc2{'P','K','M',' ','2','0',0,1,0,4,0,4,0,4,0,4,
                                         0,0,0,0,0,0,0,0};
  const auto etc2_image = test_value(decode_image(etc2, workspace, {.filename="fixture.pkm", .mime_type="image/x-pkm"}));
  test_require(etc2_image.header == ImageHeader{ImageFormat::etc2, 4, 4}, "ETC2 preview dimensions");
  test_require(etc2_image.channels == 3 && etc2_image.pixels.size() == 48 &&
               std::ranges::all_of(etc2_image.pixels, [](uint8_t v) { return v == 2; }), "ETC2 zero block pixels");
  test_require(!decode_image(std::span(etc2).first(etc2.size() - 1), workspace), "truncated ETC2 block");
  test_require(!decode_image(etc2, workspace, {.filename="wrong.wbmp", .mime_type={}}), "ETC2 conflicting filename");
  test_require(!decode_image(etc2, workspace, {.filename={}, .mime_type="image/vnd.wap.wbmp"}), "ETC2 conflicting MIME");
  std::array<uint8_t, 32> etc2_alpha{};
  std::copy_n(etc2.begin(), 16, etc2_alpha.begin());
  etc2_alpha[7] = 3;
  etc2_alpha[13] = 3;
  etc2_alpha[15] = 2;
  const auto etc2_transparent = test_value(decode_image(etc2_alpha, workspace));
  test_require(etc2_transparent.header == ImageHeader{ImageFormat::etc2, 3, 2}, "ETC2 cropped preview dimensions");
  constexpr std::array<uint8_t, 24> etc2_alpha_expected{2,2,2,0,2,2,2,0,2,2,2,0,
                                                         2,2,2,0,2,2,2,0,2,2,2,0};
  test_require(etc2_transparent.channels == 4 && std::ranges::equal(etc2_transparent.pixels, etc2_alpha_expected),
               "ETC2 alpha block retains RGB");
  test_require(!decode_image(std::span(etc2_alpha).first(etc2_alpha.size() - 1), workspace), "truncated ETC2 alpha block");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto reused_etc2 = test_value(decode_image(etc2_alpha, workspace));
  test_require(std::ranges::equal(reused_etc2.pixels, etc2_alpha_expected), "ETC2 overwrites poisoned workspace");
  struct EtcVariant { uint8_t type, bytes, channels; std::array<uint8_t, 4> pixel; };
  constexpr std::array<EtcVariant, 10> etc_variants{{
      {1,8,3,{2,2,2,255}}, {3,16,4,{2,2,2,0}}, {4,8,4,{0,0,0,255}},
      {5,8,4,{0,0,0,255}}, {6,16,4,{0,0,0,255}}, {7,8,4,{127,127,127,255}},
      {8,16,4,{127,127,0,255}}, {9,8,3,{2,2,2,255}},
      {10,16,4,{2,2,2,0}}, {11,8,4,{0,0,0,255}},
  }};
  for (const auto& variant : etc_variants) {
    std::vector<uint8_t> input(16 + variant.bytes, 0);
    std::copy_n(etc2.begin(), 16, input.begin());
    input[7] = variant.type;
    const auto decoded = test_value(decode_image(input, workspace));
    test_require(decoded.header == ImageHeader{ImageFormat::etc2, 4, 4} && decoded.channels == variant.channels,
                 "PKM representation dimensions and layout");
    for (size_t i = 0; i < decoded.pixels.size(); ++i)
      test_require(decoded.pixels[i] == variant.pixel[i % variant.channels], "PKM representation pixel");
    test_require(!decode_image(std::span(input).first(input.size() - 1), workspace), "truncated PKM representation");
  }
  auto etc1 = etc2;
  etc1[4] = '1';
  etc1[7] = 0;
  const auto etc1_image = test_value(decode_image(etc1, workspace));
  test_require(etc1_image.channels == 3 &&
               std::ranges::all_of(etc1_image.pixels, [](uint8_t v) { return v == 2; }), "PKM 1.0 ETC1 pixels");

  // The pinned Wuffs upstream fixtures record the final RGB pixel and preview size.
  std::ifstream handsum_file("tests/vision/extra-formats/bricks-color.c3q4.handsum", std::ios::binary);
  test_require(bool(handsum_file), "open Handsum fixture");
  const std::vector<uint8_t> handsum_bytes((std::istreambuf_iterator<char>(handsum_file)), {});
  const auto handsum_image = test_value(decode_image(handsum_bytes, workspace,
      {.filename="fixture.handsum", .mime_type="image/x-handsum"}));
  test_require(handsum_image.header == ImageHeader{ImageFormat::handsum, 16, 12}, "Handsum preview dimensions");
  test_require(handsum_image.channels >= 3 && handsum_image.pixels[handsum_image.pixels.size() - handsum_image.channels] == 11 &&
               handsum_image.pixels[handsum_image.pixels.size() - handsum_image.channels + 1] == 51 &&
               handsum_image.pixels[handsum_image.pixels.size() - handsum_image.channels + 2] == 125,
               "Handsum final preview pixel");
  test_require(!decode_image(std::span(handsum_bytes).first(handsum_bytes.size() - 1), workspace), "truncated Handsum");
  test_require(!decode_image(handsum_bytes, workspace, {.filename="wrong.pkm", .mime_type={}}), "Handsum conflicting filename");
  test_require(!decode_image(handsum_bytes, workspace, {.filename={}, .mime_type="image/x-pkm"}), "Handsum conflicting MIME");
  struct HandsumFixture { const char* name; std::array<uint8_t, 3> last; };
  constexpr std::array<HandsumFixture, 3> handsum_fixtures{{
      {"bricks-gray.c1q1.handsum", {4,4,4}}, {"bricks-gray.c1q3.handsum", {16,16,16}},
      {"bricks-color.c3q2.handsum", {49,61,88}},
  }};
  for (const auto& fixture : handsum_fixtures) {
    std::ifstream in(std::string("tests/vision/extra-formats/") + fixture.name, std::ios::binary);
    test_require(bool(in), "open Handsum variant");
    const std::vector<uint8_t> bytes((std::istreambuf_iterator<char>(in)), {});
    std::ranges::fill(workspace.pixels, uint8_t{0xa5});
    std::ranges::fill(workspace.scratch, uint8_t{0x5a});
    const auto preview = test_value(decode_image(bytes, workspace));
    test_require(preview.header == ImageHeader{ImageFormat::handsum, 16, 12}, "Handsum variant preview size");
    const auto last = preview.pixels.subspan(preview.pixels.size() - preview.channels, 3);
    test_require(std::ranges::equal(last, fixture.last), "Handsum variant final pixel after poison");
    test_require(!decode_image(std::span(bytes).first(bytes.size() - 1), workspace), "truncated Handsum variant");
  }

  // NIE stores BGRA pixels in row-major order; 8-byte samples are little endian.
  constexpr std::array<uint8_t, 24> nie4{0x6e,0xc3,0xaf,'E',0xff,'b','n','4',2,0,0,0,1,0,0,0,
                                         50,100,200,0,50,100,200,128};
  const auto nie_image = test_value(decode_image(nie4, workspace, {.filename="fixture.nie", .mime_type="image/x-nie"}));
  test_require(nie_image.header == ImageHeader{ImageFormat::nie, 2, 1}, "NIE dimensions");
  test_require(nie_image.channels == 4 && std::ranges::equal(nie_image.pixels, alpha_expected), "NIE straight alpha pixels");
  test_require(!decode_image(std::span(nie4).first(nie4.size() - 1), workspace), "truncated NIE pixels");
  test_require(!decode_image(nie4, workspace, {.filename="wrong.pkm", .mime_type={}}), "NIE conflicting filename");
  test_require(!decode_image(nie4, workspace, {.filename={}, .mime_type="image/x-pkm"}), "NIE conflicting MIME");
  auto nia = nie4;
  nia[3] = 'A';
  test_require(!decode_image(nia, workspace), "animated NIA rejected");
  constexpr std::array<uint8_t, 32> nie8{0x6e,0xc3,0xaf,'E',0xff,'b','n','8',2,0,0,0,1,0,0,0,
      50,50,100,100,200,200,0,0,50,50,100,100,200,200,128,128};
  const auto nie16_image = test_value(decode_image(nie8, workspace));
  test_require(nie16_image.channels == 4 && std::ranges::equal(nie16_image.pixels, alpha_expected), "16-bit NIE straight alpha pixels");
  auto nie_premul = nie4;
  nie_premul[6] = 'p';
  nie_premul[19] = 255;
  nie_premul[23] = 255;
  constexpr std::array<uint8_t, 8> nie_opaque{200,100,50,255,200,100,50,255};
  const auto nie_premul_image = test_value(decode_image(nie_premul, workspace));
  test_require(std::ranges::equal(nie_premul_image.pixels, nie_opaque), "premultiplied NIE opaque pixels");
  auto nie16_premul = nie8;
  nie16_premul[6] = 'p';
  nie16_premul[22] = nie16_premul[23] = 255;
  nie16_premul[30] = nie16_premul[31] = 255;
  const auto nie16_premul_image = test_value(decode_image(nie16_premul, workspace));
  test_require(std::ranges::equal(nie16_premul_image.pixels, nie_opaque), "16-bit premultiplied NIE opaque pixels");
  auto nie_half = nie4;
  nie_half[6] = 'p';
  std::copy_n(std::array<uint8_t, 4>{25,50,100,128}.begin(), 4, nie_half.begin() + 16);
  std::copy_n(std::array<uint8_t, 4>{25,50,100,128}.begin(), 4, nie_half.begin() + 20);
  constexpr std::array<uint8_t, 8> nie_half_expected{199,99,49,128,199,99,49,128};
  const auto nie_half_image = test_value(decode_image(nie_half, workspace));
  test_require(std::ranges::equal(nie_half_image.pixels, nie_half_expected), "premultiplied NIE half-alpha pixels");
  auto nie16_half = nie8;
  nie16_half[6] = 'p';
  constexpr std::array<uint8_t, 8> nie_half16_pixel{25,25,50,50,100,100,128,128};
  std::ranges::copy(nie_half16_pixel, nie16_half.begin() + 16);
  std::ranges::copy(nie_half16_pixel, nie16_half.begin() + 24);
  const auto nie16_half_image = test_value(decode_image(nie16_half, workspace));
  test_require(std::ranges::equal(nie16_half_image.pixels, nie_half_expected), "16-bit premultiplied NIE half-alpha pixels");
  auto bad_nie = nie4;
  bad_nie[8] = 0;
  test_require(!decode_image(bad_nie, workspace), "zero NIE width");
  bad_nie = nie4;
  bad_nie[8] = 201;
  test_require(!decode_image(bad_nie, workspace), "NIE aspect ratio limit");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto nie_reused = test_value(decode_image(nie4, workspace));
  test_require(std::ranges::equal(nie_reused.pixels, alpha_expected), "NIE overwrites poisoned workspace");

  std::ifstream thumb_file("tests/vision/extra-formats/upstream.thumbhash", std::ios::binary);
  test_require(bool(thumb_file), "open ThumbHash fixture");
  const std::vector<uint8_t> thumb_bytes((std::istreambuf_iterator<char>(thumb_file)), {});
  const auto thumb_image = test_value(decode_image(thumb_bytes, workspace,
      {.filename="fixture.thumbhash", .mime_type="image/x-thumbhash"}));
  test_require(thumb_image.header == ImageHeader{ImageFormat::thumbhash, 32, 23}, "ThumbHash preview dimensions");
  constexpr std::array<uint8_t, 3> thumb_last{86,99,46};
  test_require(std::ranges::equal(thumb_image.pixels.subspan(thumb_image.pixels.size() - thumb_image.channels, 3), thumb_last),
               "ThumbHash final preview pixel");
  test_require(!decode_image(std::span(thumb_bytes).first(thumb_bytes.size() - 1), workspace), "truncated ThumbHash");
  test_require(!decode_image(thumb_bytes, workspace, {.filename="wrong.nie", .mime_type={}}), "ThumbHash conflicting filename");
  test_require(!decode_image(thumb_bytes, workspace, {.filename={}, .mime_type="image/x-nie"}), "ThumbHash conflicting MIME");
}

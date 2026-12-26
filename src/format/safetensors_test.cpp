#include "format/safetensors.hpp"
#include "core/test_support.hpp"

#include <cstdio>
#include <cstring>
#include <filesystem>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
namespace {
// An anonymous temporary file; the returned descriptor path stays valid while open.
struct TempFile {
  std::FILE* file = std::tmpfile();
  std::string path;
  TempFile(const TempFile&) = delete;
  TempFile& operator=(const TempFile&) = delete;
  explicit TempFile(std::span<const uint8_t> bytes) {
    test_require(file != nullptr, "temporary file");
    test_require(std::fwrite(bytes.data(), 1, bytes.size(), file) == bytes.size() &&
                 std::fflush(file) == 0, "temporary file write");
    path = "/proc/self/fd/" + std::to_string(fileno(file));
  }
  ~TempFile() { std::fclose(file); }
};

std::vector<uint8_t> image(std::string_view header, size_t data_bytes, uint64_t claimed = 0) {
  std::vector<uint8_t> bytes;
  const uint64_t length = claimed ? claimed : header.size();
  for (unsigned i = 0; i < 8; ++i) bytes.push_back(uint8_t(length >> (8 * i)));
  bytes.insert(bytes.end(), header.begin(), header.end());
  for (size_t i = 0; i < data_bytes; ++i) bytes.push_back(uint8_t(i + 1));
  return bytes;
}

void check_good_file() {
  const std::string header =
      "{\"__metadata__\":{\"format\":\"pt\"},"
      "\"b.weight\":{\"dtype\":\"BF16\",\"shape\":[2,3],\"data_offsets\":[8,20]},"
      "\"a\":{\"dtype\":\"F32\",\"shape\":[2],\"data_offsets\":[0,8]}}   ";
  const auto bytes = image(header, 20);
  const TempFile temp(bytes);
  auto file = test_value(SafeTensorsFile::open(temp.path));
  test_require(file.tensors().size() == 2 && file.tensors()[0].name == "a", "sorted tensors");
  const auto* b = test_value(file.find("b.weight"));
  test_require(b->dtype == "BF16" && b->shape == std::vector<uint64_t>{2, 3} && b->elements() == 6 &&
               b->bytes.size() == 12 && b->bytes[0] == 9 && b->bytes[11] == 20, "tensor view");
  test_require(!file.find("c"), "missing tensor found");
  // The views survive a move of the owner.
  const auto moved = std::move(file);
  test_require(test_value(moved.find("a"))->bytes[0] == 1, "moved mapping");
}

void check_native_fp8() {
  const TempFile temp(image(
      "{\"weight\":{\"dtype\":\"F8_E4M3\",\"shape\":[1,2],\"data_offsets\":[0,2]}}", 2));
  const auto file=test_value(SafeTensorsFile::open(temp.path));
  const auto* tensor=test_value(file.find("weight"));
  test_require(tensor->dtype=="F8_E4M3" && tensor->elements()==2 && tensor->bytes.size()==2,
               "native FP8 byte view");
}

void check_empty_tensor_order() {
  const std::string empty="\"empty\":{\"dtype\":\"F32\",\"shape\":[0],\"data_offsets\":[0,0]}";
  const std::string full="\"full\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[0,4]}";
  for (bool empty_first : {true,false}) {
    const auto header="{"+(empty_first?empty+","+full:full+","+empty)+"}";
    const TempFile temp(image(header,4));
    const auto file=test_value(SafeTensorsFile::open(temp.path));
    const auto* zero=test_value(file.find("empty"));
    const auto* data=test_value(file.find("full"));
    test_require(zero->elements()==0 && zero->bytes.empty() && data->bytes.size()==4 &&
                 data->bytes[0]==1 && data->bytes[3]==4,
                 "empty tensor at a shared offset depends on JSON order");
  }
}

// A scalar has one element; a zero dimension has none, however large the dimensions after it.
void check_shapes() {
  const TempFile temp(image(
      "{\"s\":{\"dtype\":\"F32\",\"shape\":[],\"data_offsets\":[0,4]},"
      "\"y\":{\"dtype\":\"F32\",\"shape\":[4294967296,4294967296,0],\"data_offsets\":[4,4]},"
      "\"z\":{\"dtype\":\"F32\",\"shape\":[0,4294967296,4294967296],\"data_offsets\":[4,4]}}", 4));
  const auto file=test_value(SafeTensorsFile::open(temp.path));
  const auto* scalar=test_value(file.find("s"));
  test_require(scalar->shape.empty() && scalar->elements()==1 && scalar->bytes.size()==4,"scalar tensor");
  for (const auto* name:{"y","z"})
    test_require(test_value(file.find(name))->elements()==0,"elements with a zero dimension");
}

void check_move_assignment() {
  const TempFile first(image("{\"a\":{\"dtype\":\"U8\",\"shape\":[1],\"data_offsets\":[0,1]}}", 1));
  const TempFile second(image("{\"b\":{\"dtype\":\"U8\",\"shape\":[2],\"data_offsets\":[0,2]}}", 2));
  auto file=test_value(SafeTensorsFile::open(first.path));
  auto other=test_value(SafeTensorsFile::open(second.path));
  file=std::move(other);
  test_require(!file.find("a") && test_value(file.find("b"))->bytes[1]==2,"move-assigned mapping");
}

void check_rejected(std::string_view name, const std::vector<uint8_t>& bytes) {
  const TempFile temp(bytes);
  const auto result = SafeTensorsFile::open(temp.path);
  test_require(!result && result.error().code == ErrorCode::validation,
               "bad file accepted: " + std::string(name));
}

// Neither a directory nor a pipe is opened as a file; opening a pipe must not wait for a writer.
void check_not_regular() {
  std::error_code error;
  std::string directory = (std::filesystem::temp_directory_path(error) / "zero-safetensors-XXXXXX").string();
  test_require(!error && mkdtemp(directory.data()), "temporary directory");
  const std::string pipe = directory + "/pipe";
  test_require(!mkfifo(pipe.c_str(), 0600), "make a pipe");
  alarm(10);
  for (const auto& path : {directory, pipe}) {
    const auto opened = SafeTensorsFile::open(path);
    test_require(!opened && opened.error().message.find("not a regular file") != std::string::npos,
                 "what is not a file is named as such");
  }
  alarm(0);
  unlink(pipe.c_str());
  rmdir(directory.c_str());
}

void check_bad_files() {
  const auto tensor = [](std::string_view dtype, std::string_view shape, std::string_view offsets) {
    return "{\"a\":{\"dtype\":\"" + std::string(dtype) + "\",\"shape\":" + std::string(shape) +
           ",\"data_offsets\":" + std::string(offsets) + "}}";
  };
  check_rejected("short", {1, 2, 3});
  check_rejected("header beyond file", image("{}", 0, 99));
  check_rejected("huge header", image("{}", 0, UINT64_MAX));
  check_rejected("not an object", image("[]", 0));
  check_rejected("broken JSON", image("{\"a\":", 0));
  check_rejected("unknown dtype", image(tensor("Q9", "[1]", "[0,4]"), 4));
  check_rejected("size mismatch", image(tensor("F32", "[2]", "[0,4]"), 4));
  check_rejected("beyond data", image(tensor("F32", "[2]", "[0,8]"), 4));
  check_rejected("reversed", image(tensor("F32", "[1]", "[4,0]"), 4));
  check_rejected("shape overflow",
                 image(tensor("F32", "[4294967296,4294967296]", "[0,4]"), 4));
  check_rejected("negative", image(tensor("F32", "[-1]", "[0,4]"), 4));
  check_rejected("overlap", image(
      "{\"a\":{\"dtype\":\"F32\",\"shape\":[2],\"data_offsets\":[0,8]},"
      "\"b\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[4,8]}}", 8));
  check_rejected("unclaimed hole", image(
      "{\"a\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[0,4]},"
      "\"b\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[8,12]}}",12));
  check_rejected("unclaimed data after the final tensor", image(tensor("F32", "[1]", "[0,4]"), 5));
  check_rejected("nonempty overlap in reverse order", image(
      "{\"b\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[4,8]},"
      "\"a\":{\"dtype\":\"F32\",\"shape\":[2],\"data_offsets\":[0,8]}}",8));
  check_rejected("missing field", image("{\"a\":{\"dtype\":\"F32\",\"shape\":[1]}}", 4));
  check_rejected("trailing bytes", image("{} {}", 0));
  for (const std::string_view metadata : {"123", "[1,2]", "{\"a\":1}", "null"})
    check_rejected("__metadata__ " + std::string(metadata),
                   image("{\"__metadata__\":" + std::string(metadata) + "}", 0));
  check_rejected("empty tensor name", image(
      "{\"\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[0,4]}}", 4));
  check_rejected("three offsets", image(tensor("F32", "[1]", "[0,4,4]"), 4));
  check_rejected("duplicate name", image(
      "{\"a\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[0,4]},"
      "\"a\":{\"dtype\":\"F32\",\"shape\":[1],\"data_offsets\":[4,8]}}", 8));
  const auto missing = SafeTensorsFile::open("/zero-no-such-directory/fixture.safetensors");
  test_require(!missing && missing.error().code == ErrorCode::io, "missing file");
  check_not_regular();
}
}

bool run_safetensors_tests();
bool run_safetensors_tests() {
  check_good_file();
  check_native_fp8();
  check_empty_tensor_order();
  check_shapes();
  check_move_assignment();
  check_bad_files();
  return true;
}
}

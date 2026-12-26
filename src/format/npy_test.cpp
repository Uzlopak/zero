#include "core/test_support.hpp"
#include "format/npy.hpp"
#include <cstring>
#include <filesystem>
#include <fstream>
#include <unistd.h>

using namespace zero;

namespace {
// Version 1.0 gives the header length in two bytes, 2.0 in four.
std::vector<uint8_t> npy(const std::string& header, const void* data, size_t bytes, uint8_t version=1) {
  std::vector<uint8_t> file{0x93,'N','U','M','P','Y',version,0};
  for (size_t i=0;i<(version==1?2u:4u);++i) file.push_back(uint8_t(header.size()>>(8*i)));
  file.insert(file.end(),header.begin(),header.end());
  const auto* from=static_cast<const uint8_t*>(data);
  file.insert(file.end(),from,from+bytes);
  return file;
}
std::string dictionary(const std::string& descr, const std::string& shape) {
  return "{'descr': '"+descr+"', 'fortran_order': False, 'shape': "+shape+", }\n";
}

void types_and_versions() {
  const float floats[6]{1,2,3,4,5,-6};
  const auto header=dictionary("<f4","(2, 3)");
  const auto array=test_value(parse_npy(npy(header,floats,sizeof(floats))));
  test_require(array.shape==std::vector<uint64_t>{2,3} && array.values[5]==-6,"float matrix");
  const int64_t ids[1]{151644};
  const auto one=test_value(parse_npy(npy(dictionary("<i8","(1,)"),ids,8)));
  test_require(one.shape.size()==1 && one.values[0]==151644.0f,"integer vector");
  const int32_t narrow[2]{-7,1<<24};
  const auto words=test_value(parse_npy(npy(dictionary("<i4","(2,)"),narrow,8)));
  test_require(words.values==std::vector<float>{-7,16777216},"32-bit integers");
  const uint8_t bytes[3]{0,200,255};
  const auto octets=test_value(parse_npy(npy(dictionary("|u1","(3,)"),bytes,3)));
  test_require(octets.values==std::vector<float>{0,200,255},"bytes");
  const std::string padded=header.substr(0,header.size()-1)+std::string(300,' ')+"\n";
  for (const int version:{1,2,3}) {
    const auto long_header=test_value(parse_npy(npy(padded,floats,sizeof(floats),uint8_t(version))));
    test_require(long_header.values.size()==6 && long_header.values[5]==-6,"a header past 255 bytes");
  }
}

void rejections() {
  const float floats[6]{1,2,3,4,5,-6};
  const auto header=dictionary("<f4","(2, 3)");
  test_require(!parse_npy(npy(header,floats,8)),"short data is rejected");
  test_require(!parse_npy(npy("{'descr': '<f4', 'fortran_order': True, 'shape': (6,)}\n",floats,24)),"Fortran order");
  test_require(!parse_npy(npy(dictionary("<f8","(3,)"),floats,24)),"dtype");
  test_require(!parse_npy(std::vector<uint8_t>{1,2,3}),"not an array");
  for (const int64_t large:{int64_t(1<<24)+1,-int64_t(1<<24)-1,int64_t(1)<<40})
    test_require(!parse_npy(npy(dictionary("<i8","(1,)"),&large,8)),"an integer a float cannot hold exactly");
  test_require(!parse_npy(npy(dictionary("<f4","(4294967296, 4294967296)"),floats,0)),"a shape past the data");
}

// A zero dimension empties the array, wherever it stands.
void empty_shapes() {
  for (const std::string shape:{"(0, 1000)","(1000, 0)","(4294967296, 4294967296, 0)","(0,)"}) {
    const auto array=test_value(parse_npy(npy(dictionary("<f4",shape),"",0)));
    test_require(array.values.empty() && !array.shape.empty(),"empty array "+shape);
  }
}

void files() {
  std::error_code error;
  std::string directory=(std::filesystem::temp_directory_path(error)/"zero-npy-test-XXXXXX").string();
  test_require(!error && mkdtemp(directory.data()),"temporary directory");
  const std::string path=directory+"/a.npy";
  const float floats[2]{2.5f,-1};
  const auto bytes=npy(dictionary("<f4","(2,)"),floats,8);
  std::ofstream(path,std::ios::binary).write(reinterpret_cast<const char*>(bytes.data()),std::streamsize(bytes.size()));
  test_require(test_value(read_npy(path)).values==std::vector<float>{2.5f,-1},"a file");
  const auto folder=read_npy(directory);
  test_require(!folder && folder.error().code==ErrorCode::io,"a directory is a read error");
  const auto missing=read_npy(directory+"/none.npy");
  test_require(!missing && missing.error().code==ErrorCode::io,"a missing file");
  unlink(path.c_str());
  rmdir(directory.c_str());
}
}

int main() {
  types_and_versions();
  rejections();
  empty_shapes();
  files();
}

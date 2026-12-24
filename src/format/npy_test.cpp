#include "core/test_support.hpp"
#include "format/npy.hpp"
#include <cstring>

using namespace zero;

namespace {
std::vector<uint8_t> npy(const std::string& header, const void* data, size_t bytes) {
  std::vector<uint8_t> file{0x93,'N','U','M','P','Y',1,0,static_cast<uint8_t>(header.size()),0};
  file.insert(file.end(),header.begin(),header.end());
  const auto* from=static_cast<const uint8_t*>(data);
  file.insert(file.end(),from,from+bytes);
  return file;
}
}

int main() {
  const float floats[6]{1,2,3,4,5,-6};
  const std::string header="{'descr': '<f4', 'fortran_order': False, 'shape': (2, 3), }\n";
  const auto array=test_value(parse_npy(npy(header,floats,sizeof(floats))));
  test_require(array.shape==std::vector<uint64_t>{2,3} && array.values[5]==-6,"float matrix");
  const int64_t ids[1]{151644};
  const auto one=test_value(parse_npy(npy("{'descr': '<i8', 'fortran_order': False, 'shape': (1,), }\n",ids,8)));
  test_require(one.shape.size()==1 && one.values[0]==151644.0f,"integer vector");
  test_require(!parse_npy(npy(header,floats,8)),"short data is rejected");
  test_require(!parse_npy(npy("{'descr': '<f4', 'fortran_order': True, 'shape': (6,)}\n",floats,24)),"Fortran order");
  test_require(!parse_npy(npy("{'descr': '<f8', 'fortran_order': False, 'shape': (3,)}\n",floats,24)),"dtype");
  test_require(!parse_npy(std::vector<uint8_t>{1,2,3}),"not an array");
}

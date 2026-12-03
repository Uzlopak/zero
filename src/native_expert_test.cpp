#include "native_expert.hpp"
#include "test_support.hpp"
#include <array>
#include <cstdio>
#include <cstring>
#include <unistd.h>

using namespace zero;
int main() {
  const std::string header=R"({"w":{"dtype":"U8","shape":[1,1,16],"data_offsets":[0,16]},"w_scale":{"dtype":"F8_E4M3","shape":[1,1,2],"data_offsets":[16,18]},"w_amax":{"dtype":"F32","shape":[1],"data_offsets":[18,22]},"w_outer_scale_denominator":{"dtype":"F32","shape":[1],"data_offsets":[22,26]},"mx":{"dtype":"F8_E4M3","shape":[1,1,32],"data_offsets":[26,58]},"mx_scale":{"dtype":"U8","shape":[1,1,1],"data_offsets":[58,59]},"bad":{"dtype":"F8_E4M3","shape":[1,1,32],"data_offsets":[59,91]},"bad_scale":{"dtype":"U8","shape":[1,1],"data_offsets":[91,92]}})";
  std::array<uint8_t,92> data{};
  std::fill_n(data.begin(),16,0x21);data[16]=0x38;data[17]=0x40;
  const float amax=3,denominator=2;
  std::memcpy(data.data()+18,&amax,4);std::memcpy(data.data()+22,&denominator,4);
  std::fill_n(data.begin()+26,32,0x38);data[58]=126;
  std::FILE* tmp=std::tmpfile();test_require(tmp!=nullptr,"native loader tempfile");
  const uint64_t length=header.size();
  test_require(std::fwrite(&length,8,1,tmp)==1 && std::fwrite(header.data(),1,header.size(),tmp)==header.size() &&
               std::fwrite(data.data(),1,data.size(),tmp)==data.size() && std::fflush(tmp)==0,"native fixture write");
  auto file=test_value(SafeTensorsFile::open("/proc/self/fd/"+std::to_string(fileno(tmp))));
  const auto view=test_value(NativeExpertView::create(file,"w"));
  std::array<float,32> output{};
  test_ok(view.decode_row(0,0,output));
  test_require(view.experts()==1 && view.rows()==1 && view.columns()==32,"native inferred shape");
  test_require(output[0]==0.75f && output[1]==1.5f && output[16]==1.5f,"native loader dequantization");
  test_require(!view.decode_row(1,0,output) && !view.decode_row(0,1,output),"native checked indexing");
  test_require(!NativeExpertView::create(file,"missing"),"native missing projection");
  test_require(!NativeExpertView::create(file,"bad"),"native invalid scale rank");
  const auto mx=test_value(NativeExpertView::create(file,"mx"));
  test_ok(mx.decode_row(0,0,output));
  for(float value:output) test_require(value==0.5f,"native MXFP8 view");
  std::fclose(tmp);
  std::cout<<"PASS native expert loader\n";
}

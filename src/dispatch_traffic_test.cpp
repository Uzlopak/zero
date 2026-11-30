#include "dispatch_traffic.hpp"
#include "test_support.hpp"

int main() {
  using namespace zero;
  RecordedDispatch d{"residual","block_ops",0,0,{2,3,1},{{0,0,4096,false},{1,1,4096,false},{2,3,4096,true}}};
  d.workgroup = {128,1,1}; d.specialization = {3,200,1,1,6};
  auto traffic = test_value(modeled_tensor_traffic(d));
  test_require(traffic && traffic->bytes_read == 4800 && traffic->bytes_written == 2400,
               "residual traffic ignored padded columns or repeated rows");
  d.shader = "unknown";
  test_require(!test_value(modeled_tensor_traffic(d)),"unknown shader modeled its bound capacity");
  d.shader = "block_ops"; d.grid = {3,1,1}; d.specialization[4] = 0;
  traffic = test_value(modeled_tensor_traffic(d));
  test_require(traffic && traffic->bytes_read == 7200 && traffic->bytes_written == 2400,
               "RMS model omitted repeated input reads or norm weights");
  d.buffers[0].bytes = 8;
  test_require(!modeled_tensor_traffic(d),"traffic model accepted an undersized tensor");
}

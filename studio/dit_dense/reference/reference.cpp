// What `dit_dense` computes: y[token][row] = sum over columns of W[row][column] * x[token][column], fused in
// column order. W is in tiles of eight rows: element c * 8 + l of a tile is column c of its row l.
#include "studio/image_reference.hpp"
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_dit_dense(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(m,r.u32(3));
  ZERO_ASSIGN(k,r.u32(4));
  ZERO_ASSIGN(n,r.u32(5));
  if (n%8) return failure("studio: dit_dense takes rows in eights");
  ZERO_ASSIGN(x,r.input<float>(0,size_t(m)*k));
  ZERO_ASSIGN(w,r.input<float>(1,size_t(n)*k));
  ZERO_ASSIGN(y,r.output<float>(2,size_t(m)*n));
  for (size_t t=0;t<m;++t)
    for (size_t row=0;row<n;++row) {
      float sum=0;
      for (size_t c=0;c<k;++c) sum=std::fma(w[row/8*8*k+c*8+row%8],x[t*k+c],sum);
      y[t*n+row]=sum;
    }
  return studio_bytes(y);
}
}

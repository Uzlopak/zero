#include "model_moe.hpp"
#include <stdexcept>

namespace zero {
ModelMoeRouting ModelMoeWeights::routing(ModelMoeScratch& scratch, const Buffer* error) const {
  const auto& t=scratch.spec_;
  if (scratch.batch_!=1 || t.hidden!=spec_.hidden || t.intermediate!=spec_.intermediate ||
      t.experts!=spec_.experts || (error && (!error->handle() || error->size()<4)))
    throw std::invalid_argument("invalid fused boundary routing scratch or error word");
  auto spec=spec_;
  spec.top=t.top;
  return {spec,&router_,&bias_,&params_,&scratch.logits_,&scratch.routes_,error};
}
}

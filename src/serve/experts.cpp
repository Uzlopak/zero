#include "serve/api.hpp"
#include "runner/expert_activity.hpp"

namespace zero::serve {
void ServeApi::experts(Responder& out) const {
  if (!engine_.experts) {
    out.send(200,"application/json",R"({"enabled":false})");
    return;
  }
  // Release the collector lock before formatting or waiting on the socket.
  const auto sample=engine_.experts->snapshot();
  std::string body=R"({"enabled":true,"layers":)"+std::to_string(sample.layers)+
      R"(,"experts":)"+std::to_string(sample.experts)+R"(,"used":)"+std::to_string(sample.used);
  body.reserve(256+size_t(sample.layers)*sample.experts*10);
  const auto array=[&](const auto& counts) {
    body+='[';
    for (auto count:counts) {
      if (body.back()!='[') body+=',';
      body+=std::to_string(count);
    }
    body+=']';
  };
  const auto phase=[&](const ExpertActivity::Phase& value) {
    body+=R"({"rows":)"+std::to_string(value.rows)+R"(,"latest_rows":)"+std::to_string(value.latest_rows)+R"(,"counts":)";
    array(value.counts);
    body+=R"(,"latest":)";
    array(value.latest);
    body+='}';
  };
  body+=R"(,"prefill":)";
  phase(sample.prefill);
  body+=R"(,"decode":)";
  phase(sample.decode);
  body+='}';
  out.send(200,"application/json",body);
}
}

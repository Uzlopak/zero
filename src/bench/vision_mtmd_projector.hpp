#pragma once
#include "model/projector.hpp"
namespace zero {
[[nodiscard]] Result<std::shared_ptr<Projector>> open_mtmd_projector(const std::string&,const std::string&,
    const GgufFile&,const Qwen4Config&,const Tokenizer&,uint32_t);
}

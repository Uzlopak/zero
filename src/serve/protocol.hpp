#pragma once
#include "serve/api.hpp"

namespace zero::serve {
bool protocol_path(std::string_view path);
void serve_protocol(const HttpCall&, Responder&, const std::function<void(const HttpCall&, Responder&)>& dispatch);
}

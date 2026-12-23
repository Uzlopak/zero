#pragma once
#include "serve/http.hpp"
#include "serve/stop_signals.hpp"

#include <iostream>

namespace zero::serve {
// The orderly end of `zero serve`: replies in progress end first, then the request threads are joined. `device` is the
// GPU's state. After a reset the sequences' state cannot be trusted, so it is not saved; the error becomes the exit code.
template<class Api>
[[nodiscard]] Status stop_server(Api& api, std::unique_ptr<HttpServer> server, Status device) {
  begin_shutdown();
  std::cerr << (device ? "stopping" : "stopping, the GPU was reset") << "; press Ctrl+C again to force" << std::endl;
  api.cancel();
  if (device)
    if (const Status saved = api.save_cache(); !saved)
      std::cerr << "prompt cache: not saved: " << saved.error().message << std::endl;
  server.reset();
  return device;
}
}

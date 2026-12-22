#pragma once
// What the server can show and remove of its disk caches.
#include "core/status.hpp"

#include <cstdint>
#include <functional>
#include <vector>

namespace zero::serve {
struct CachedConversation {
  bool start = false;  // from --start-cache-dir
  uint64_t identity = 0, bytes = 0;  // bytes: what deleting it frees
  int64_t used = 0;                  // seconds since the epoch
  std::vector<uint32_t> tokens;
  uint64_t key() const;  // names the row while the list is read again
};
struct CacheListing {
  uint64_t used = 0, limit = 0, start_used = 0, start_limit = 0;  // limit 0: that cache is off
  std::vector<CachedConversation> rows;
};
// Set by a backend with a disk cache.
struct CacheBrowser {
  std::function<CacheListing()> list;
  std::function<Status(const CachedConversation&)> remove;
};
}

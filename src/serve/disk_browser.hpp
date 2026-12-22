#pragma once
// The terminal view's way into the two disk caches.
#include "runner/disk_cache.hpp"
#include "serve/cache_browser.hpp"

namespace zero::serve {
// Either may be null.
[[nodiscard]] CacheBrowser disk_browser(std::shared_ptr<DiskCache> conversations, std::shared_ptr<DiskCache> starts);
}

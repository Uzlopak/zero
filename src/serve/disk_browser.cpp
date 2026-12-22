#include "serve/disk_browser.hpp"

namespace zero::serve {
CacheBrowser disk_browser(std::shared_ptr<DiskCache> conversations, std::shared_ptr<DiskCache> starts) {
  CacheBrowser out;
  out.list = [conversations, starts] {
    CacheListing listing;
    const auto add = [&](const std::shared_ptr<DiskCache>& disk, bool start, uint64_t& used, uint64_t& limit) {
      if (!disk) return;
      used = disk->used();
      limit = disk->limit();
      for (auto& row : disk->rows())
        listing.rows.push_back({start, row.identity, row.bytes, row.used, std::move(row.tokens)});
    };
    add(conversations, false, listing.used, listing.limit);
    add(starts, true, listing.start_used, listing.start_limit);
    return listing;
  };
  out.remove = [conversations, starts](const CachedConversation& row) -> Status {
    const auto& disk = row.start ? starts : conversations;
    if (!disk) return failure("that cache is off");
    return disk->remove({row.identity, row.bytes, row.tokens, row.used});
  };
  return out;
}
}

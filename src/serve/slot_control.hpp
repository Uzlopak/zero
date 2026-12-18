#pragma once
#include "core/status.hpp"

#include <memory>
#include <span>
#include <vector>

namespace zero::serve {
class Responder;
class SequenceSlots;
class Session;
struct HttpCall;

// Keep the open inode through deferred restore, even if the filename is replaced in the meantime.
class SlotFile {
 public:
  ~SlotFile();
  SlotFile(const SlotFile&)=delete;
  SlotFile& operator=(const SlotFile&)=delete;
  std::string path() const;
  size_t match(std::span<const uint32_t> prompt) const;
  uint64_t indexed_bytes() const { return indexed_; }
 private:
  friend class SlotDirectory;
  explicit SlotFile(int fd):fd_(fd) {}
  const int fd_;
  uint64_t indexed_=0;
  std::vector<std::vector<uint32_t>> prefixes_;
};

class SlotDirectory {
 public:
  [[nodiscard]] static Result<std::shared_ptr<SlotDirectory>> create(const std::string& path);
  ~SlotDirectory();
  SlotDirectory(const SlotDirectory&)=delete;
  SlotDirectory& operator=(const SlotDirectory&)=delete;
  static bool valid(std::string_view name);
  struct Saved { size_t tokens; uint64_t bytes; };
  [[nodiscard]] Result<Saved> save(const std::string& name,Session&) const;
  [[nodiscard]] Result<std::shared_ptr<const SlotFile>> read(const std::string& name,uint32_t context) const;
 private:
  explicit SlotDirectory(int fd):fd_(fd) {}
  const int fd_;
};

// The caller has already checked the HTTP method, host, JSON content type and API key.
void slot_control(SequenceSlots&,const SlotDirectory&,const HttpCall&,Responder&);
}

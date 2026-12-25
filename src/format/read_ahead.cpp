#include "format/read_ahead.hpp"
#include "core/parallel.hpp"

#include <algorithm>
#include <array>
#include <atomic>
#include <cerrno>
#include <cstdlib>
#include <fcntl.h>
#include <functional>
#include <sys/mman.h>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>

namespace zero {
namespace {
constexpr uint64_t kAlign=4096;              // what O_DIRECT asks of offsets, lengths and addresses
constexpr uint64_t kPiece=uint64_t(4)<<20;   // one read
constexpr uint64_t down(uint64_t value) { return value/kAlign*kAlign; }
constexpr uint64_t up(uint64_t value) { return down(value+kAlign-1); }

// An aligned block that only grows, so its pages are faulted in once.
struct Block {
  uint8_t* data=nullptr;
  size_t size=0;
  ~Block() { std::free(data); }
  [[nodiscard]] Status hold(size_t bytes) {
    if (bytes<=size) return {};
    constexpr size_t huge=size_t(2)<<20;
    const size_t rounded=(bytes+huge-1)/huge*huge;
    std::free(data);
    size=0;
    data=static_cast<uint8_t*>(std::aligned_alloc(huge,rounded));
    if (!data) return failure("cannot allocate a read buffer",ErrorCode::io);
    madvise(data,rounded,MADV_HUGEPAGE);  // only advice
    size=rounded;
    return {};
  }
};

// Reads the aligned span around a range; the file may end inside its last block.
Status read_range(int fd, FileRange range, uint8_t* to) {
  const uint64_t first=down(range.offset), needed=range.offset+range.bytes-first, want=up(needed);
  for (uint64_t done=0;done<needed;) {
    const ssize_t got=pread(fd,to+done,size_t(want-done),off_t(first+done));
    if (got<0 && errno==EINTR) continue;
    if (got<=0) return failure("cannot read the model file",ErrorCode::io);
    done+=uint64_t(got);
  }
  return {};
}

struct Set {
  struct Item {
    FileRange range;
    size_t at=0;     // of the aligned span, in the block
    std::atomic<uint32_t> left{0};
    std::atomic<bool> failed{false};
  };
  Block block;
  std::vector<std::unique_ptr<Item>> items;
  std::jthread reader;  // last: it ends before what it writes to
};
}

struct ReadAhead::State {
  int fd=-1;
  size_t max_workers=0;
  uint64_t length=0;
  std::array<Set,2> sets;
  size_t next=0;
  Block on_demand;
  ~State() {
    for (Set& set:sets)
      if (set.reader.joinable()) set.reader.join();
    if (fd>=0) close(fd);
  }
  bool inside(FileRange range) const { return range.bytes && range.offset<length && range.bytes<=length-range.offset; }
};

Result<int> open_read_only(const std::string& path) {
  const int fd=::open(path.c_str(),O_RDONLY|O_CLOEXEC);
  if (fd<0) return failure("cannot open "+path,ErrorCode::io);
  return fd;
}

ReadAhead::ReadAhead() noexcept = default;
ReadAhead::~ReadAhead() = default;
ReadAhead::ReadAhead(ReadAhead&&) noexcept = default;
ReadAhead& ReadAhead::operator=(ReadAhead&&) noexcept = default;

Result<ReadAhead> ReadAhead::create(int fd, size_t max_workers) {
  struct stat status{};
  if (fstat(fd,&status)!=0 || status.st_size<=0) return failure("cannot stat the model file",ErrorCode::io);
  const std::string self="/proc/self/fd/"+std::to_string(fd);
  ReadAhead reader;
  reader.state_=std::make_unique<State>();
  reader.state_->max_workers=max_workers;
  reader.state_->length=uint64_t(status.st_size);
  reader.state_->fd=::open(self.c_str(),O_RDONLY|O_CLOEXEC|O_DIRECT);
  if (reader.state_->fd<0) reader.state_->fd=::open(self.c_str(),O_RDONLY|O_CLOEXEC);
  if (reader.state_->fd<0) return failure("cannot reopen the model file",ErrorCode::io);
  return reader;
}

Status ReadAhead::ahead(const std::vector<FileRange>& ranges) {
  if (!state_) return failure("reader was moved from");
  for (const FileRange range:ranges)
    if (!state_->inside(range)) return failure("read ahead outside the file");
  Set& set=state_->sets[state_->next];
  if (set.reader.joinable()) set.reader.join();
  set.items.clear();
  size_t bytes=0;
  struct Piece { Set::Item* item; uint64_t offset, bytes; size_t at; };
  std::vector<Piece> pieces;
  for (const FileRange range:ranges) {
    auto item=std::make_unique<Set::Item>();
    item->range=range;
    item->at=bytes;
    const uint64_t first=down(range.offset), end=range.offset+range.bytes;
    for (uint64_t at=first;at<end;at+=kPiece) {
      pieces.push_back({item.get(),at,std::min(kPiece,end-at),size_t(bytes+(at-first))});
      ++item->left;
    }
    bytes+=size_t(up(end)-first);
    set.items.push_back(std::move(item));
  }
  ZERO_CHECK(set.block.hold(bytes));
  state_->next=(state_->next+1)%state_->sets.size();
  set.reader=std::jthread([fd=state_->fd,limit=state_->max_workers,data=set.block.data,pieces=std::move(pieces)] {
    const Status read=parallel_ranges(pieces.size(),1,[&](size_t first,size_t last)->Status {
      for (size_t i=first;i<last;++i) {
        const Piece& piece=pieces[i];
        if (!read_range(fd,{piece.offset,piece.bytes},data+piece.at)) piece.item->failed=true;
        if (piece.item->left.fetch_sub(1)==1) piece.item->left.notify_all();
      }
      return {};
    },limit);
    (void)read;  // the failures are on the items
  });
  return {};
}

Result<std::span<const uint8_t>> ReadAhead::get(FileRange range) {
  if (!state_) return failure("reader was moved from");
  if (!state_->inside(range)) return failure("read outside the file");
  for (const Set& set:state_->sets)
    for (const auto& item:set.items) {
      if (item->range.offset!=range.offset || item->range.bytes!=range.bytes) continue;
      for (uint32_t left=item->left.load();left;left=item->left.load()) item->left.wait(left);
      if (item->failed) return failure("cannot read the model file",ErrorCode::io);
      return std::span<const uint8_t>(set.block.data+item->at+(range.offset-down(range.offset)),range.bytes);
    }
  const uint64_t first=down(range.offset), end=range.offset+range.bytes;
  ZERO_CHECK(state_->on_demand.hold(size_t(up(end)-first)));
  const uint64_t count=(end-first+kPiece-1)/kPiece;
  ZERO_CHECK(parallel_ranges(count,1,[&](size_t from,size_t to)->Status {
    const uint64_t at=first+from*kPiece;
    return read_range(state_->fd,{at,std::min(end,first+to*kPiece)-at},state_->on_demand.data+from*kPiece);
  },state_->max_workers));
  return std::span<const uint8_t>(state_->on_demand.data+(range.offset-first),range.bytes);
}

Result<TensorReader> TensorReader::create(int fd, std::span<const uint8_t> mapping) {
  // Two threads are enough for the drive: an 8.7 GB file took 1.8 s with 2 or 4 of them and 2.7 s with 16.
  ZERO_ASSIGN(reader,ReadAhead::create(fd,2));
  return TensorReader(std::move(reader),mapping);
}

Result<TensorReader> TensorReader::open(const std::string& path, std::span<const uint8_t> mapping) {
  ZERO_ASSIGN(fd,open_read_only(path));
  auto made=create(fd,mapping);
  close(fd);
  return made;
}

Result<FileRange> TensorReader::range(std::span<const uint8_t> tensor) const {
  const std::less<const uint8_t*> before;
  if (before(tensor.data(),mapping_.data()) || before(mapping_.data()+mapping_.size(),tensor.data()+tensor.size()))
    return failure("tensor outside the file's mapping",ErrorCode::validation);
  return FileRange{uint64_t(tensor.data()-mapping_.data()),tensor.size()};
}

Status TensorReader::ahead(std::span<const std::span<const uint8_t>> tensors) {
  std::vector<FileRange> ranges;
  for (const auto tensor:tensors) {
    ZERO_ASSIGN(at,range(tensor));
    if (at.bytes) ranges.push_back(at);
  }
  return reader_.ahead(ranges);
}

Result<std::span<const uint8_t>> TensorReader::get(std::span<const uint8_t> tensor) {
  ZERO_ASSIGN(at,range(tensor));
  if (!at.bytes) return tensor;
  return reader_.get(at);
}

Result<std::span<const uint8_t>> read_tensor(TensorReader* from, std::span<const uint8_t> tensor) {
  if (!from) return tensor;
  return from->get(tensor);
}
}

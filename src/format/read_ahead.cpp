#include "format/read_ahead.hpp"
#include "core/file_read.hpp"
#include "core/parallel.hpp"
#include "core/unique_fd.hpp"

#include <algorithm>
#include <array>
#include <atomic>
#include <cerrno>
#include <cstdlib>
#include <fcntl.h>
#include <functional>
#include <pthread.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <system_error>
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
  Block() = default;
  Block(const Block&) = delete;
  Block& operator=(const Block&) = delete;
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

constexpr int kEndsEarly=-1;

// Reads the aligned span around a range; the file may end inside its last block. 0, the errno of a failed read, or
// kEndsEarly.
int read_range(int fd, FileRange range, uint8_t* to) {
  const uint64_t first=down(range.offset), needed=range.offset+range.bytes-first, want=up(needed);
  for (uint64_t done=0;done<needed;) {
    const ssize_t got=pread(fd,to+done,size_t(want-done),off_t(first+done));
    if (got<0 && errno==EINTR) continue;
    if (got<0) return errno;
    if (!got) return kEndsEarly;
    done+=uint64_t(got);
  }
  return 0;
}

Status read_status(int error) {
  if (!error) return {};
  if (error==kEndsEarly) return failure("cannot read the model file: it ends early",ErrorCode::io);
  return failure("cannot read the model file: "+std::generic_category().message(error),ErrorCode::io,error);
}

struct Item {
  FileRange range;
  size_t at=0;     // of the aligned span, in the block
  std::atomic<uint32_t> left{0};
  std::atomic<int> error{0};  // of the last piece that failed
};
struct Piece {
  Item* item;
  uint64_t offset, bytes;
  size_t at;
};
// One call of ahead(): its buffer, and the thread that fills it.
struct Set {
  Block block;
  std::vector<std::unique_ptr<Item>> items;
  std::vector<Piece> pieces;
  int fd=-1;
  size_t max_workers=0;
  pthread_t reader{};
  bool reading=false;
  ~Set() { wait(); }  // before the block it writes to goes

  void read() {
    static_cast<void>(parallel_ranges(pieces.size(),1,[&](size_t first,size_t last)->Status {
      for (size_t i=first;i<last;++i) {
        const Piece& piece=pieces[i];
        if (const int error=read_range(fd,{piece.offset,piece.bytes},block.data+piece.at)) piece.item->error=error;
        if (piece.item->left.fetch_sub(1)==1) piece.item->left.notify_all();
      }
      return {};  // the failures are on the items
    },max_workers));
  }
  void start() {
    reading=!pthread_create(&reader,nullptr,[](void* set)->void* { static_cast<Set*>(set)->read(); return nullptr; },this);
    if (!reading) read();
  }
  void wait() {
    if (reading) pthread_join(reader,nullptr);
    reading=false;
  }
};
}

struct ReadAhead::State {
  UniqueFd fd;
  size_t max_workers=0;
  uint64_t length=0;
  std::array<Set,2> sets;  // after fd: their readers end before it closes
  size_t next=0;
  Block on_demand;
  bool inside(FileRange range) const { return range.bytes && range.offset<length && range.bytes<=length-range.offset; }
};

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
  reader.state_->fd=UniqueFd(::open(self.c_str(),O_RDONLY|O_CLOEXEC|O_DIRECT));
  // These two say that the file system has no O_DIRECT; any other failure is one.
  if (reader.state_->fd.get()<0 && (errno==EINVAL || errno==EOPNOTSUPP))
    reader.state_->fd=UniqueFd(::open(self.c_str(),O_RDONLY|O_CLOEXEC));
  if (reader.state_->fd.get()<0) {
    const int error=errno;
    return failure("cannot reopen the model file: "+std::generic_category().message(error),ErrorCode::io,error);
  }
  return reader;
}

Status ReadAhead::ahead(const std::vector<FileRange>& ranges) {
  if (!state_) return failure("reader was moved from");
  for (const FileRange range:ranges)
    if (!state_->inside(range)) return failure("read ahead outside the file");
  if (ranges.empty()) return {};
  Set& set=state_->sets[state_->next];
  set.wait();
  set.items.clear();
  size_t bytes=0;
  set.pieces.clear();
  for (const FileRange range:ranges) {
    auto item=std::make_unique<Item>();
    item->range=range;
    item->at=bytes;
    const uint64_t first=down(range.offset), end=range.offset+range.bytes;
    for (uint64_t at=first;at<end;at+=kPiece) {
      set.pieces.push_back({item.get(),at,std::min(kPiece,end-at),size_t(bytes+(at-first))});
      ++item->left;
    }
    bytes+=size_t(up(end)-first);
    set.items.push_back(std::move(item));
  }
  if (Status held=set.block.hold(bytes);!held) {
    set.items.clear();  // no reader will fill them, so no get() may wait for one
    return held;
  }
  state_->next=(state_->next+1)%state_->sets.size();
  set.fd=state_->fd.get();
  set.max_workers=state_->max_workers;
  set.start();
  return {};
}

Result<std::span<const uint8_t>> ReadAhead::get(FileRange range) {
  if (!state_) return failure("reader was moved from");
  if (!state_->inside(range)) return failure("read outside the file");
  for (const Set& set:state_->sets)
    for (const auto& item:set.items) {
      if (item->range.offset!=range.offset || item->range.bytes!=range.bytes) continue;
      for (uint32_t left=item->left.load();left;left=item->left.load()) item->left.wait(left);
      ZERO_CHECK(read_status(item->error));
      return std::span<const uint8_t>(set.block.data+item->at+(range.offset-down(range.offset)),range.bytes);
    }
  const uint64_t first=down(range.offset), end=range.offset+range.bytes;
  ZERO_CHECK(state_->on_demand.hold(size_t(up(end)-first)));
  const uint64_t count=(end-first+kPiece-1)/kPiece;
  ZERO_CHECK(parallel_ranges(count,1,[&](size_t from,size_t to)->Status {
    const uint64_t at=first+from*kPiece;
    return read_status(read_range(state_->fd.get(),{at,std::min(end,first+to*kPiece)-at},state_->on_demand.data+from*kPiece));
  },state_->max_workers));
  return std::span<const uint8_t>(state_->on_demand.data+(range.offset-first),range.bytes);
}

Result<TensorReader> TensorReader::create(int fd, std::span<const uint8_t> mapping) {
  ZERO_ASSIGN(reader,ReadAhead::create(fd,kModelReadWorkers));
  return TensorReader(std::move(reader),mapping);
}

Result<TensorReader> TensorReader::open(const std::string& path, std::span<const uint8_t> mapping) {
  ZERO_ASSIGN(file,open_regular_file(path));
  return create(file.fd.get(),mapping);  // create() keeps a descriptor of its own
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

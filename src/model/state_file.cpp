#include "model/state_file.hpp"

#include <cstring>
#include <filesystem>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
namespace {
constexpr char magic[8]={'Q','Z','S','T','A','T','E','1'};
template <class T> bool put(std::FILE* out, T value) { return std::fwrite(&value,sizeof value,1,out)==1; }
template <class T> bool get(std::ifstream& in, T& value) {
  return bool(in.read(reinterpret_cast<char*>(&value),sizeof value));
}
}

Result<Qwen4StateWriter> Qwen4StateWriter::create(const std::string& path, uint64_t identity,
                                                  std::span<const uint32_t> tokens, uint32_t sections) {
  if (tokens.size()>qwen4_state_max_tokens || sections>qwen4_state_max_sections)
    return failure("too many state tokens or sections");
  Qwen4StateWriter writer;
  writer.path_=path;
  writer.sections_=sections;
  // State includes private prompts. Create an exclusive, owner-only file even under a permissive umask.
  std::string temporary=path+".tmp.XXXXXX";
  const int fd=mkostemp(temporary.data(),O_CLOEXEC);
  if (fd<0) return failure("cannot create temporary file for "+path,ErrorCode::io,errno);
  writer.temporary_=std::move(temporary);
  // Held until the rename: it tells remove_abandoned() that this file is still being written.
  if (flock(fd,LOCK_EX)) {
    close(fd);
    return failure("cannot lock "+writer.temporary_,ErrorCode::io,errno);
  }
  writer.out_.reset(fdopen(fd,"wb"));
  if (!writer.out_) {
    close(fd);
    return failure("cannot open "+writer.temporary_,ErrorCode::io);
  }
  auto* out=writer.out_.get();
  if (std::fwrite(magic,1,sizeof magic,out)!=sizeof magic || !put(out,identity) ||
      !put(out,uint32_t(tokens.size())) || !put(out,sections) ||
      (!tokens.empty() && std::fwrite(tokens.data(),1,tokens.size_bytes(),out)!=tokens.size_bytes()))
    return failure("cannot write "+writer.temporary_,ErrorCode::io);
  return writer;
}

Status Qwen4StateWriter::begin(const std::string& name, uint64_t size) {
  if (broken_) return failure("state file: an earlier write failed",ErrorCode::io);
  if (!out_ || remaining_ || begun_>=sections_ || name.size()>UINT16_MAX) return failure("state file: bad section order");
  if (!put(out_.get(),uint16_t(name.size())) || std::fwrite(name.data(),1,name.size(),out_.get())!=name.size() ||
      !put(out_.get(),size)) {
    broken_=true;
    return failure("cannot write "+temporary_,ErrorCode::io);
  }
  remaining_=size;
  ++begun_;
  return {};
}

Status Qwen4StateWriter::append(std::span<const uint8_t> bytes) {
  if (broken_) return failure("state file: an earlier write failed",ErrorCode::io);
  if (!out_ || bytes.size()>remaining_) return failure("state file: a section is longer than declared");
  if (!bytes.empty() && std::fwrite(bytes.data(),1,bytes.size(),out_.get())!=bytes.size()) {
    broken_=true;
    return failure("cannot write "+temporary_,ErrorCode::io);
  }
  remaining_-=bytes.size();
  return {};
}

Status Qwen4StateWriter::finish() {
  if (broken_) return failure("state file: an earlier write failed",ErrorCode::io);
  if (!out_) return failure("state file: already finished");
  if (remaining_ || begun_!=sections_) return failure("state file: sections are missing or short");
  if (std::fflush(out_.get())) {
    broken_=true;
    return failure("cannot write "+temporary_,ErrorCode::io);
  }
  // Renamed while still open, and so still locked.
  std::error_code error;
  std::filesystem::rename(temporary_,path_,error);
  if (error) return failure("cannot publish "+path_+": "+error.message(),ErrorCode::io);
  finished_=true;
  if (std::fclose(out_.release())) return failure("cannot close "+path_,ErrorCode::io);
  return {};
}

void Qwen4StateWriter::remove_abandoned(const std::string& path) {
  const std::filesystem::path file{path};
  const std::string prefix=file.filename().string()+".tmp.";
  std::error_code error;
  std::filesystem::directory_iterator entry(file.has_parent_path()?file.parent_path():".",error);
  for (;!error && entry!=std::filesystem::directory_iterator();entry.increment(error)) {
    const std::string name=entry->path().filename().string();
    if (name.size()!=prefix.size()+6 || !name.starts_with(prefix)) continue;  // mkostemp's six characters
    const int fd=::open(entry->path().c_str(),O_RDONLY|O_NOFOLLOW|O_NONBLOCK|O_CLOEXEC);
    if (fd<0) continue;
    struct stat st{};
    if (!fstat(fd,&st) && S_ISREG(st.st_mode) && st.st_uid==geteuid() && !flock(fd,LOCK_EX|LOCK_NB))
      unlink(entry->path().c_str());
    close(fd);
  }
}

Qwen4StateWriter::~Qwen4StateWriter() {
  if (finished_ || temporary_.empty()) return;
  out_.reset();
  std::error_code ignored;
  std::filesystem::remove(temporary_,ignored);
}

Result<std::optional<Qwen4StateReader>> Qwen4StateReader::open(const std::string& path, uint64_t identity) {
  std::error_code error;
  if (!std::filesystem::exists(path,error)) {
    if (error) return failure("cannot read "+path+": "+error.message(),ErrorCode::io);
    return std::optional<Qwen4StateReader>{};
  }
  const uint64_t length=std::filesystem::file_size(path,error);
  if (error) return failure("cannot read "+path,ErrorCode::io);
  Qwen4StateReader reader;
  reader.in_.open(path,std::ios::binary);
  if (!reader.in_) return failure("cannot read "+path,ErrorCode::io);
  char head[sizeof magic]{};
  uint64_t found=0;
  uint32_t count=0, sections=0;
  if (!reader.in_.read(head,sizeof head) || std::memcmp(head,magic,sizeof magic)!=0 || !get(reader.in_,found) ||
      found!=identity || !get(reader.in_,count) || !get(reader.in_,sections))
    return std::optional<Qwen4StateReader>{};
  if (count>qwen4_state_max_tokens || sections>qwen4_state_max_sections || uint64_t(count)*4>length)
    return std::optional<Qwen4StateReader>{};
  reader.tokens_.resize(count);
  if (!reader.in_.read(reinterpret_cast<char*>(reader.tokens_.data()),std::streamsize(size_t(count)*4)))
    return std::optional<Qwen4StateReader>{};
  for (uint32_t i=0;i<sections;++i) {
    uint16_t name_size=0;
    Qwen4StateSection section;
    if (!get(reader.in_,name_size)) return std::optional<Qwen4StateReader>{};
    section.name.resize(name_size);
    if (!reader.in_.read(section.name.data(),name_size) || !get(reader.in_,section.size))
      return std::optional<Qwen4StateReader>{};
    section.offset=uint64_t(reader.in_.tellg());
    // tellg's failure value is past the end too; the size is compared without adding, which could wrap.
    if (section.offset>length || section.size>length-section.offset) return std::optional<Qwen4StateReader>{};
    reader.in_.seekg(std::streamoff(section.offset+section.size));
    reader.sections_.push_back(std::move(section));
  }
  // Bytes past the last section mean a different writer.
  if (uint64_t(reader.in_.tellg())!=length) return std::optional<Qwen4StateReader>{};
  return std::optional<Qwen4StateReader>{std::move(reader)};
}

Status Qwen4StateReader::read(const Qwen4StateSection& section, uint64_t offset, std::span<uint8_t> into) {
  if (offset>section.size || into.size()>section.size-offset) return failure("state file: a read past a section");
  in_.clear();
  in_.seekg(std::streamoff(section.offset+offset));
  if (!in_.read(reinterpret_cast<char*>(into.data()),std::streamsize(into.size())))
    return failure("cannot read the state file",ErrorCode::io);
  return {};
}
}

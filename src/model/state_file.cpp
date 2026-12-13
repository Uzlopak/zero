#include "model/state_file.hpp"

#include <cstring>
#include <filesystem>

namespace zero {
namespace {
constexpr char magic[8]={'Q','Z','S','T','A','T','E','1'};
template <class T> void put(std::ofstream& out, T value) { out.write(reinterpret_cast<const char*>(&value),sizeof value); }
template <class T> bool get(std::ifstream& in, T& value) {
  return bool(in.read(reinterpret_cast<char*>(&value),sizeof value));
}
}

Result<Qwen4StateWriter> Qwen4StateWriter::create(const std::string& path, uint64_t identity,
                                                  std::span<const uint32_t> tokens, uint32_t sections) {
  Qwen4StateWriter writer;
  writer.path_=path;
  writer.temporary_=path+".tmp";
  writer.sections_=sections;
  writer.out_.open(writer.temporary_,std::ios::binary|std::ios::trunc);
  if (!writer.out_) return failure("cannot write "+writer.temporary_,ErrorCode::io);
  writer.out_.write(magic,sizeof magic);
  put(writer.out_,identity);
  put(writer.out_,uint32_t(tokens.size()));
  put(writer.out_,sections);
  writer.out_.write(reinterpret_cast<const char*>(tokens.data()),std::streamsize(tokens.size_bytes()));
  if (!writer.out_) return failure("cannot write "+writer.temporary_,ErrorCode::io);
  return writer;
}

Status Qwen4StateWriter::begin(const std::string& name, uint64_t size) {
  if (remaining_ || begun_>=sections_ || name.size()>UINT16_MAX) return failure("state file: bad section order");
  put(out_,uint16_t(name.size()));
  out_.write(name.data(),std::streamsize(name.size()));
  put(out_,size);
  remaining_=size;
  ++begun_;
  return out_?Status{}:failure("cannot write "+temporary_,ErrorCode::io);
}

Status Qwen4StateWriter::append(std::span<const uint8_t> bytes) {
  if (bytes.size()>remaining_) return failure("state file: a section is longer than declared");
  out_.write(reinterpret_cast<const char*>(bytes.data()),std::streamsize(bytes.size()));
  remaining_-=bytes.size();
  return out_?Status{}:failure("cannot write "+temporary_,ErrorCode::io);
}

Status Qwen4StateWriter::finish() {
  if (finished_) return failure("state file: already finished");
  if (remaining_ || begun_!=sections_) return failure("state file: sections are missing or short");
  out_.close();
  if (!out_) return failure("cannot write "+temporary_,ErrorCode::io);
  std::error_code error;
  std::filesystem::rename(temporary_,path_,error);
  if (error) return failure("cannot publish "+path_+": "+error.message(),ErrorCode::io);
  finished_=true;
  return {};
}

Qwen4StateWriter::~Qwen4StateWriter() {
  if (finished_ || temporary_.empty()) return;
  out_.close();
  std::error_code ignored;
  std::filesystem::remove(temporary_,ignored);
}

Result<std::optional<Qwen4StateReader>> Qwen4StateReader::open(const std::string& path, uint64_t identity) {
  std::error_code error;
  if (!std::filesystem::exists(path,error)) return std::optional<Qwen4StateReader>{};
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
  if (uint64_t(count)*4>length) return std::optional<Qwen4StateReader>{};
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

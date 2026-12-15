#include "ze/zebin_section.hpp"
#include <bit>
#include <cstring>
#include <elf.h>

namespace zero {
namespace {
bool contains(std::string_view bytes, uint64_t offset, uint64_t size) {
  return offset<=bytes.size() && size<=bytes.size()-offset;
}
template<class Header, class Section>
Result<std::string_view> section(std::string_view binary) {
  if (binary.size()<sizeof(Header)) return failure("truncated zebin ELF header");
  Header header{};
  std::memcpy(&header,binary.data(),sizeof(header));
  if (header.e_version!=EV_CURRENT || header.e_ehsize!=sizeof(Header) ||
      header.e_shentsize!=sizeof(Section) || header.e_shoff<sizeof(Header) ||
      !contains(binary,header.e_shoff,sizeof(Section)))
    return failure("invalid zebin ELF section table");
  const auto read_section=[&](uint64_t index) {
    Section entry{};
    std::memcpy(&entry,binary.data()+header.e_shoff+index*sizeof(Section),sizeof(entry));
    return entry;
  };
  const auto first=read_section(0);
  const uint64_t count=header.e_shnum ? header.e_shnum : first.sh_size;
  const uint64_t names_index=header.e_shstrndx==SHN_XINDEX ? first.sh_link : header.e_shstrndx;
  // Divide before multiplying so corrupt extended counts cannot wrap the table size.
  if (!count || count>(binary.size()-header.e_shoff)/sizeof(Section) ||
      names_index==SHN_UNDEF || names_index>=count)
    return failure("invalid zebin ELF section indices");
  const auto names_section=read_section(names_index);
  if (names_section.sh_type!=SHT_STRTAB ||
      !contains(binary,names_section.sh_offset,names_section.sh_size))
    return failure("invalid zebin ELF section names");
  const auto names=binary.substr(names_section.sh_offset,names_section.sh_size);
  for (uint64_t index=1; index<count; ++index) {
    const auto entry=read_section(index);
    if (entry.sh_name>=names.size()) return failure("invalid zebin ELF section name offset");
    const auto rest=names.substr(entry.sh_name);
    const auto end=rest.find('\0');
    if (end==std::string_view::npos) return failure("unterminated zebin ELF section name");
    if (rest.substr(0,end)!=".ze_info") continue;
    if (entry.sh_type==SHT_NOBITS || !contains(binary,entry.sh_offset,entry.sh_size))
      return failure("invalid zebin .ze_info section extent");
    return binary.substr(entry.sh_offset,entry.sh_size);
  }
  return failure("zebin has no .ze_info section");
}
}

Result<std::string_view> zebin_ze_info(std::string_view binary) {
  if (binary.size()<EI_NIDENT || binary.substr(0,SELFMAG)!=std::string_view(ELFMAG,SELFMAG))
    return failure("invalid zebin ELF signature");
  if (binary[EI_DATA]!=ELFDATA2LSB || std::endian::native!=std::endian::little)
    return failure("unsupported zebin ELF byte order",ErrorCode::unsupported);
  if (binary[EI_VERSION]!=EV_CURRENT) return failure("invalid zebin ELF version");
  if (binary[EI_CLASS]==ELFCLASS64) return section<Elf64_Ehdr,Elf64_Shdr>(binary);
  if (binary[EI_CLASS]==ELFCLASS32) return section<Elf32_Ehdr,Elf32_Shdr>(binary);
  return failure("unsupported zebin ELF class",ErrorCode::unsupported);
}
}

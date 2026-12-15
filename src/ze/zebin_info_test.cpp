// Section bounds and YAML semantics of register metadata. Needs no GPU.
#include "ze/zebin_info.hpp"
#include "core/test_support.hpp"
#include <cstring>
#include <elf.h>
#include <limits>

namespace {
template<class T> void put(std::string& bytes, size_t offset, const T& value) {
  std::memcpy(bytes.data()+offset,&value,sizeof(value));
}
std::string zebin(std::string_view yaml, std::string_view other={}) {
  constexpr std::string_view names{"\0.shstrtab\0.ze_info\0.debug\0",27};
  Elf64_Ehdr header{};
  std::memcpy(header.e_ident,ELFMAG,SELFMAG);
  header.e_ident[EI_CLASS]=ELFCLASS64;
  header.e_ident[EI_DATA]=ELFDATA2LSB;
  header.e_ident[EI_VERSION]=EV_CURRENT;
  header.e_version=EV_CURRENT;
  header.e_ehsize=sizeof(header);
  header.e_shoff=sizeof(header);
  header.e_shentsize=sizeof(Elf64_Shdr);
  header.e_shnum=4;
  header.e_shstrndx=1;
  std::string bytes(sizeof(header)+4*sizeof(Elf64_Shdr),'\0');
  put(bytes,0,header);
  const auto section=[&](size_t index, uint32_t name, uint32_t type, std::string_view content) {
    Elf64_Shdr entry{};
    entry.sh_name=name;
    entry.sh_type=type;
    entry.sh_offset=bytes.size();
    entry.sh_size=content.size();
    put(bytes,sizeof(header)+index*sizeof(entry),entry);
    bytes.append(content);
  };
  section(1,1,SHT_STRTAB,names);
  section(2,11,0xff000011,yaml);
  section(3,20,SHT_PROGBITS,other);
  return bytes;
}
void expect(std::string_view yaml, uint32_t count, std::string_view message,
            std::string_view kernel="add") {
  zero::test_require(zero::zebin_grf_count(zebin(yaml),kernel)==count,message);
}
}

int main() {
  using namespace zero;
  constexpr std::string_view yaml=
      "---\nversion: '1.73'\nkernels:\n"
      "  - name: add_more\n    execution_env:\n      grf_count: 256\n"
      "  - name: add\n    execution_env:\n      grf_count: 128\n"
      "  - name: bare\n    execution_env:\n      simd_size: 8\n"
      "  - name: broken\n    execution_env:\n      grf_count: many\n...\n";
  const std::string binary=zebin(yaml);
  test_require(zebin_grf_count(binary,"add")==128,"exact kernel name");
  test_require(zebin_grf_count(binary,"add_more")==256,"longer kernel name");
  test_require(zebin_grf_count(binary,"bare")==0,"no count from next kernel");
  test_require(zebin_grf_count(binary,"broken")==0,"unreadable count");
  test_require(zebin_grf_count(binary,"missing")==0,"absent kernel");
  expect("kernels:\n- name: 'add'\n  execution_env: {grf_count: 128}\n",128,"quoted name and unindented sequence");
  expect("kernels:\r\n    - name: \"add\"\r\n      execution_env:\r\n          grf_count: 128 # registers\r\n",128,
         "CRLF, different indentation, quotes and comment");
  expect("kernels: [{execution_env: {grf_count: 128}, name: add}]",128,"flow YAML and reordered keys");
  expect("kernels: [{name: 'a: b', execution_env: {grf_count: 128}}]",128,"quoted special characters","a: b");
  expect("kernels: [{name: 'it''s', execution_env: {grf_count: 128}}]",128,"escaped quote","it's");
  expect("kernels:\n  - name: add\n    execution_env: {simd_size: 8}\n"
         "functions:\n  - name: helper\n    execution_env: {grf_count: 256}\n",0,"no count from trailing functions");
  expect("kernels:\n  - name: add\n    execution_env:\n      max_grf_count: 256\n",0,"exact key name");
  expect("kernels:\n  - name: add\n    payload_arguments:\n      - grf_count: 256\n",0,"only execution_env supplies count");
  expect("kernels: [{name: add, execution_env: {nested: {grf_count: 256}}}]",0,"no nested count");
  expect("kernels: [{name: add}]\n...\n---\nfunctions: [{grf_count: 256}]",0,"no count from another document");
  for (const auto value : {"many","128garbage","128.5","-1","4294967296","null","[]","{}","*absent"})
    expect("kernels: [{name: add, execution_env: {grf_count: "+std::string(value)+"}}]",0,"invalid count");
  expect("kernels: [{name: add, execution_env: {grf_count: 4294967295}}]",UINT32_MAX,"uint32 boundary");
  for (const auto invalid : {"", "[", "kernels: [}", "kernels: scalar", "kernels: {}", "kernels: [7]",
                             "kernels: [{name: [], execution_env: 128}]", "kernels: [{name: add, execution_env: []}]"})
    expect(invalid,0,"malformed YAML or wrong node types");
  test_require(zebin_grf_count(zebin("kernels: []",yaml),"add")==0,"ignore YAML in debug section");
  std::string fake=zebin("kernels: []");
  fake.append(yaml);
  test_require(zebin_grf_count(fake,"add")==0,"ignore YAML after section");
  test_require(zebin_grf_count(yaml,"add")==0,"reject raw YAML without ELF");
  for (size_t size=0; size<binary.size(); ++size)
    test_require(zebin_grf_count(std::string_view(binary).substr(0,size),"add")==0,"reject truncated ELF");
  const auto corrupt=[&](size_t offset, const auto& value) {
    auto bytes=binary;
    put(bytes,offset,value);
    test_require(zebin_grf_count(bytes,"add")==0,"reject corrupt ELF field");
  };
  corrupt(0,uint32_t{0});
  corrupt(EI_CLASS,uint8_t{0});
  corrupt(EI_DATA,uint8_t{ELFDATA2MSB});
  corrupt(EI_VERSION,uint8_t{0});
  corrupt(offsetof(Elf64_Ehdr,e_version),uint32_t{0});
  corrupt(offsetof(Elf64_Ehdr,e_shoff),UINT64_MAX);
  corrupt(offsetof(Elf64_Ehdr,e_shentsize),uint16_t{1});
  corrupt(offsetof(Elf64_Ehdr,e_shnum),uint16_t{65535});
  corrupt(offsetof(Elf64_Ehdr,e_shstrndx),uint16_t{9});
  const size_t names=sizeof(Elf64_Ehdr)+sizeof(Elf64_Shdr);
  const size_t info=names+sizeof(Elf64_Shdr);
  corrupt(names+offsetof(Elf64_Shdr,sh_type),uint32_t{SHT_NOBITS});
  corrupt(names+offsetof(Elf64_Shdr,sh_offset),UINT64_MAX);
  corrupt(info+offsetof(Elf64_Shdr,sh_name),uint32_t{9999});
  corrupt(info+offsetof(Elf64_Shdr,sh_offset),UINT64_MAX);
  corrupt(info+offsetof(Elf64_Shdr,sh_size),UINT64_MAX);
  corrupt(info+offsetof(Elf64_Shdr,sh_type),uint32_t{SHT_NOBITS});

  auto extended=binary;
  put(extended,offsetof(Elf64_Ehdr,e_shnum),uint16_t{0});
  put(extended,sizeof(Elf64_Ehdr)+offsetof(Elf64_Shdr,sh_size),uint64_t{4});
  put(extended,offsetof(Elf64_Ehdr,e_shstrndx),uint16_t{SHN_XINDEX});
  put(extended,sizeof(Elf64_Ehdr)+offsetof(Elf64_Shdr,sh_link),uint32_t{1});
  test_require(zebin_grf_count(extended,"add")==128,"extended ELF section indices");
  put(extended,sizeof(Elf64_Ehdr)+offsetof(Elf64_Shdr,sh_size),UINT64_MAX);
  test_require(zebin_grf_count(extended,"add")==0,"extended section count overflow");
  auto absent=binary;
  put(absent,info+offsetof(Elf64_Shdr,sh_name),uint32_t{20});
  test_require(zebin_grf_count(absent,"add")==0,"missing .ze_info section");
  auto unterminated=binary;
  const size_t names_offset=sizeof(Elf64_Ehdr)+4*sizeof(Elf64_Shdr);
  unterminated.replace(names_offset+19,8,8,'x');
  test_require(zebin_grf_count(unterminated,"add")==0,"unterminated section name");

  Elf32_Ehdr header32{};
  std::memcpy(header32.e_ident,binary.data(),EI_NIDENT);
  header32.e_ident[EI_CLASS]=ELFCLASS32;
  header32.e_version=EV_CURRENT;
  header32.e_ehsize=sizeof(header32);
  header32.e_shoff=sizeof(header32);
  header32.e_shentsize=sizeof(Elf32_Shdr);
  header32.e_shnum=3;
  header32.e_shstrndx=1;
  std::string elf32(sizeof(header32)+3*sizeof(Elf32_Shdr),'\0');
  put(elf32,0,header32);
  Elf32_Shdr names32{};
  names32.sh_name=1;
  names32.sh_type=SHT_STRTAB;
  names32.sh_offset=uint32_t(elf32.size());
  names32.sh_size=20;
  put(elf32,sizeof(header32)+sizeof(Elf32_Shdr),names32);
  elf32.append("\0.shstrtab\0.ze_info\0",20);
  Elf32_Shdr info32{};
  info32.sh_name=11;
  info32.sh_type=0xff000011;
  info32.sh_offset=uint32_t(elf32.size());
  info32.sh_size=uint32_t(yaml.size());
  put(elf32,sizeof(header32)+2*sizeof(Elf32_Shdr),info32);
  elf32.append(yaml);
  test_require(zebin_grf_count(elf32,"add")==128,"32-bit ELF sections");
}

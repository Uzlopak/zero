#include "runner/expert_reader.hpp"
#include "runner/expert_file.hpp"
#include "layers/dense.hpp"
#include "model/config.hpp"
#include "model/test_support.hpp"

#include <algorithm>
#include <array>
#include <cstdlib>
#include <sstream>

using namespace zero;
namespace {
constexpr uint32_t hidden=512, width=256, experts=4;
constexpr size_t gate_bytes=hidden*width/256*136, down_bytes=hidden*width/256*144;
constexpr size_t record=2*gate_bytes+down_bytes;

// Pack the full tensors as the resident path does, then select the expected records.
std::string fixture(std::vector<uint8_t>& expected) {
  std::string header="GGUF", data;
  put(header,uint32_t(3)); put(header,uint64_t(6)); put(header,uint64_t(0));
  for (size_t layer=0;layer<2;++layer) {
    for (size_t p=0;p<3;++p) {
      const auto name=std::array{"gate","up","down"}[p];
      text(header,"blk."+std::to_string(layer)+".ffn_"+name+"_exps.weight");
      put(header,uint32_t(3)); put(header,uint64_t(p==2?width:hidden));
      put(header,uint64_t(p==2?hidden:width)); put(header,uint64_t(experts));
      put(header,uint32_t(p==2?GgufType::Q4_K:GgufType::IQ4_XS)); put(header,uint64_t(data.size()));
      const size_t bytes=p==2?down_bytes:gate_bytes;
      std::vector<uint8_t> raw(experts*bytes), packed(raw.size());
      for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*37+i/251+layer*11+p);
      data.append(reinterpret_cast<const char*>(raw.data()),raw.size());
      test_ok(p==2?qwen4_ze_interleave_q4k(raw,hidden*experts,width,packed)
                  :qwen4_ze_interleave_iq4xs(raw,width*experts,hidden,packed));
      for (size_t e=0;e<experts;++e)
        std::copy_n(packed.data()+bytes*e,bytes,expected.data()+record*(layer*experts+e)+p*gate_bytes);
    }
  }
  header.resize((header.size()+31)/32*32);
  std::string path="/tmp/zero-expert-reader-"+std::to_string(getpid())+".gguf";
  std::ofstream file(path,std::ios::binary);
  file<<header<<data;
  file.close();
  test_require(file.good(),"write expert fixture");
  return path;
}
}

int main() {
  std::vector<uint8_t> expected(2*experts*record), out(experts*record+1,19);
  const auto path=fixture(expected);
  auto file=test_value(GgufFile::open(path));
  Qwen4Config c{};
  c.hidden=hidden; c.expert_width=width; c.layers=3; c.experts=experts;
  test_require(!ExpertReader::create(file,c,3),"missing layer");
  test_require(!ExpertReader::create(file,c,0),"no layers");
  test_require(!ExpertReader::create(file,c,2,0) && !ExpertReader::create(file,c,2,769),"invalid thread count");
  for (const uint32_t threads:{1u,3u}) {
    auto custom=test_value(ExpertReader::create(file,c,2,threads));
    test_ok(custom->read(0,std::array{0u,1u,2u,3u},out));
    test_require(std::equal(out.begin(),out.end()-1,expected.begin()),"reader thread count changed weights");
  }
  auto wrong=c;
  std::swap(wrong.hidden,wrong.expert_width);
  test_require(!ExpertReader::create(file,wrong,1),"transposed shape");
  c.layers=2;
  c.experts_used=2;
  const auto packed=expert_file_path(path);
  const auto default_dir=path.substr(0,path.size()-5)+".experts";
  test_require(packed==default_dir+"/experts.bin","wrong default directory");
  std::ostringstream notice;
  test_require(!discover_experts(file,c,path,0,notice) && notice.str().empty(),"resident discovery");
  test_require(!discover_experts(file,c,path,2,notice) && notice.str().contains("zero split-experts -m '"+path+"'")
               && notice.str().contains("contiguous record") && notice.str().contains("GiB")
               && notice.str().contains("--expert-cache-unpacked-path") && access(default_dir.c_str(),F_OK)!=0,"missing suggestion");
  notice.str("");
  test_require(!discover_experts(file,c,"it’s a 'model'.gguf",2,notice) &&
               notice.str().contains("'\\''model'\\''"),"unsafe command quoting");
  test_require(!ExpertFile::open(file,c,packed),"missing packed file accepted");
  test_require(test_value(open_expert_directory(file,c,path,default_dir,2,notice))->path()==packed,"default split");
  test_require(!split_experts(file,c,packed,2) && !split_experts(file,c,path,2),"overwrote a model");
  test_ok(verify_experts(file,c,packed,2));
  {
    auto old=test_value(ExpertHeader::create(file,c));
    old.version=1;
    std::fstream stream(packed,std::ios::in|std::ios::out|std::ios::binary);
    stream.write(reinterpret_cast<const char*>(&old),sizeof(old)).flush();
    test_require(stream.good() && !ExpertFile::open(file,c,packed),"accepted legacy IQ4_XS weights");
    const auto current=test_value(ExpertHeader::create(file,c));
    stream.seekp(0).write(reinterpret_cast<const char*>(&current),sizeof(current));
  }
  test_require(!ExpertFile::open(file,c,path),"accepted GGUF as packed file");
  auto different=c;
  different.layers=1;
  test_require(!ExpertFile::open(file,different,packed),"packed geometry mismatch");
  notice.str("");
  auto selected=discover_experts(file,c,path,2,notice);
  test_require(selected && !notice.str().contains("split-experts"),"packed file discovery");
  const auto copy=path+".copy";
  { std::ifstream src(path,std::ios::binary);
    std::ofstream dst(copy,std::ios::binary);
    dst<<src.rdbuf(); }
  auto other=test_value(GgufFile::open(copy));
  test_require(!ExpertFile::open(other,c,packed) && !ExpertReader::create(other,c,2,2,selected),
               "packed file from a different GGUF accepted");
  std::remove(copy.c_str());
  const auto dir=path+" cache";
  auto use_dir=[&] { return open_expert_directory(file,c,path,dir,2,notice); };
  auto first=test_value(use_dir());
  const auto target=first->path();
  test_require(target==dir+packed.substr(packed.rfind('/')),"wrong unpacked destination");
  test_ok(verify_experts(file,c,target,2));
  test_require(test_value(use_dir())->path()==target,"failed to reuse unpacked file");
  test_require(!open_expert_directory(other,c,path,dir,2,notice),"accepted stale explicit file");
  test_require(::truncate(target.c_str(),4096)==0 && !use_dir(),"overwrote incomplete packed file");
  test_require(::unlink(target.c_str())==0,"remove test file");
  { std::ofstream keep(dir+"/keep"); keep<<"unrelated"; }
  test_require(!use_dir() && access(target.c_str(),F_OK)!=0,"wrote into nonempty directory");
  test_require(::unlink((dir+"/keep").c_str())==0,"unrelated file lost");
  test_require(test_value(use_dir())->path()==target,"failed to unpack in empty directory");
  test_require(::unlink(target.c_str())==0 && ::rmdir(dir.c_str())==0,"clean expert directory");
  test_require(!open_expert_directory(file,c,path,path,2,notice),"accepted file as a directory");
  auto cached=test_value(ExpertReader::create(file,c,2,2,selected));
  const std::array<uint32_t,4> arbitrary={3,0,2,1};
  for (size_t count:{1u,2u,4u}) {
    auto unaligned=std::span(out).subspan(1);
    test_ok(cached->read(1,std::span(arbitrary).first(count),unaligned));
    for (size_t j=0;j<count;++j)
      test_require(std::equal(unaligned.data()+j*record,unaligned.data()+(j+1)*record,
                   expected.data()+(experts+arbitrary[j])*record),"wrong packed record");
  }
  std::array<ExpertTarget,4> targets;
  for (size_t i=0;i<targets.size();++i) {
    auto* dest=out.data()+i*record;
    targets[i]={{dest,gate_bytes},{dest+gate_bytes,23},{dest+gate_bytes+23,gate_bytes-23},
                {dest+2*gate_bytes,down_bytes}};
  }
  std::ranges::fill(out,0);
  test_ok(cached->place(0,arbitrary,targets));
  for (size_t i=0;i<targets.size();++i)
    test_require(std::equal(out.data()+i*record,out.data()+(i+1)*record,expected.data()+arbitrary[i]*record),
                 "wrong scattered expert");
  // Page-aligned pieces can end inside any projection or physical mapping.
  for (size_t parts:{1u,2u,3u,4u,8u}) {
    std::ranges::fill(out,0);
    for (size_t j=parts;j>0;--j) test_ok(selected->scatter(1,2,targets[0],j-1,parts));
    test_require(std::equal(out.begin(),out.begin()+record,expected.begin()+record*(experts+2)),
                 "split read lost bytes at a page boundary");
  }
  test_require(!selected->scatter(1,2,targets[0],0,0) && !selected->scatter(1,2,targets[0],4,4),
               "invalid expert piece");
  // 52 pages divide unevenly into eight jobs. Reuse the same aligned
  // storage across slices and check the scatter across unaligned segments.
  constexpr size_t slice_bytes=7*4096;
  std::unique_ptr<uint8_t,decltype(&std::free)> storage(
      static_cast<uint8_t*>(std::aligned_alloc(4096,slice_bytes)),std::free);
  test_require(bool(storage),"aligned scratch");
  std::span<uint8_t> scratch(storage.get(),slice_bytes);
  test_require(selected->scratch_bytes()==(selected->direct_io()?record:0),"wrong direct I/O memory budget");
  std::ranges::fill(out,0);
  for (size_t j=0;j<8;++j) {
    const size_t start=(record/4096*j/8)*4096;
    const size_t end=(record/4096*(j+1)/8)*4096;
    test_ok(selected->scatter(1,2,targets[0],j,8,scratch));
    if (selected->direct_io())
      test_require(std::equal(scratch.data(),scratch.data()+(end-start),
                   expected.data()+record*(experts+2)+start),"direct read missed scratch");
  }
  test_require(std::equal(out.begin(),out.begin()+record,expected.begin()+record*(experts+2)),
               "aligned scatter changed bytes");
  test_require(!selected->scatter(1,2,targets[0],1,8,scratch.first(4096)),"undersized scratch");
  std::ranges::fill(out,0);
  test_ok(selected->scatter(1,2,targets[0],0,8,scratch.subspan(1)));
  test_require(std::equal(out.data(),out.data()+6*4096,expected.data()+record*(experts+2)),
               "unaligned scratch fallback");
  for (uint32_t threads:{1u,3u,5u,8u,16u}) {
    auto split=test_value(ExpertReader::create(file,c,2,threads,selected));
    for (size_t count:{1u,2u,4u}) {
      std::ranges::fill(out,0);
      test_ok(split->place(0,std::span(arbitrary).first(count),std::span(targets).first(count)));
      for (size_t i=0;i<count;++i)
        test_require(std::equal(out.data()+i*record,out.data()+(i+1)*record,expected.data()+arbitrary[i]*record),
                     "parallel direct read changed expert bytes");
    }
  }
  targets[0].pop_back();
  test_require(!cached->place(0,arbitrary,targets),"short scattered record");
  test_require(!cached->read(0,std::array{experts},out),"invalid packed id");
  auto partial=test_value(ExpertReader::create(file,c,1,1,selected));
  test_ok(partial->read(0,arbitrary,out));
  test_require(!partial->read(1,arbitrary,out),"invalid packed layer");
  { std::fstream corrupt(packed,std::ios::in|std::ios::out|std::ios::binary);
    corrupt.seekp(4096);
    corrupt.put(char(expected[0]^0xff));
    test_require(corrupt.good(),"corrupt fixture"); }
  test_require(!verify_experts(file,c,packed,2),"corrupt packed payload verified");
  test_require(::truncate(packed.c_str(),4096+record+record/2)==0,"partial packed fixture");
  ExpertTarget interrupted{{out.data(),gate_bytes},{out.data()+gate_bytes,record-gate_bytes}};
  auto workers=test_value(ExpertReader::create(file,c,2,8,selected));
  for (auto* reader:{cached.get(),workers.get()}) {
    test_require(!reader->place(0,std::array{1u},std::span(&interrupted,1)),"accepted partial expert");
    test_ok(reader->place(0,std::array{0u},std::span(&interrupted,1)));
    test_require(out[0]==uint8_t(expected[0]^0xff) && std::equal(out.begin()+1,out.begin()+record,expected.begin()+1),
                 "bad data after a short read");
  }
  test_require(::truncate(packed.c_str(),4096)==0,"truncate packed fixture");
  test_require(!ExpertFile::open(file,c,packed) && !cached->read(0,arbitrary,out),"short packed file");
  notice.str("");
  test_require(!discover_experts(file,c,path,2,notice) && notice.str().contains("GGUF"),"invalid file fallback");
  std::remove(packed.c_str());
  test_require(::rmdir(default_dir.c_str())==0,"default directory cleanup");
  auto reader=test_value(ExpertReader::create(file,c,2));
  out.back()=19;
  file=GgufFile{};
  const std::array<uint32_t,4> order={3,0,2,1};
  const auto one=std::span(order).first(1);
  test_ok(reader->read(0,{},{}));
  test_require(!reader->read(2,one,out),"invalid layer");
  test_require(!reader->read(0,std::array{1u,experts},out),"invalid id");
  test_require(!reader->read(0,one,std::span(out).first(record-1)),"short destination");
  std::vector<uint32_t> alias(record/sizeof(uint32_t),0);
  auto overlapping=reader->read(0,std::span(alias).first(1),{reinterpret_cast<uint8_t*>(alias.data()),record});
  test_require(!overlapping && overlapping.error().code==ErrorCode::invalid_argument,"overlapping ids and records");
  for (uint32_t layer:{1u,0u}) {
    test_ok(reader->read(layer,order,out));
    for (size_t i=0;i<order.size();++i)
      test_require(std::equal(out.data()+record*i,out.data()+record*(i+1),
                              expected.data()+record*(layer*experts+order[i])),"resident bytes differ");
    test_require(out.back()==19,"wrote past last record");
  }
  test_require(::truncate(path.c_str(),off_t(expected.size()))==0,"truncate expert fixture");
  std::remove(path.c_str());
  auto failed=reader->read(1,one,out);
  test_require(!failed && failed.error().code==ErrorCode::io,"short read");
  test_ok(reader->read(0,one,out));
  test_require(std::equal(out.data(),out.data()+record,expected.data()+record*3),"reuse after error");
}

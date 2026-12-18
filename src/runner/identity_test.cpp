#include "runner/identity.hpp"
#include "model/state_file.hpp"
#include "core/test_support.hpp"
#include <filesystem>
#include <fcntl.h>
#include <fstream>
#include <sys/stat.h>
#include <unistd.h>

using namespace zero;
namespace {
void write_file(const std::string& path,std::string_view text) {
  std::ofstream out(path,std::ios::binary);
  out<<text;
  out.close();
  test_require(bool(out),"write source fixture");
}
struct File {
  explicit File(const std::string& path):fd(open(path.c_str(),O_RDONLY|O_CLOEXEC)) {
    test_require(fd>=0,"open source fixture");
  }
  ~File() { close(fd); }
  int fd;
};
}

int main() {
  char pattern[]="/tmp/zero-identity-XXXXXX";
  test_require(mkdtemp(pattern)!=nullptr,"create directory");
  const std::string dir=pattern,model=dir+"/model",engram=dir+"/engram",cache=dir+"/cache";
  write_file(model,"AAAA");
  write_file(engram,"BBBB");
  File target(model),table(engram);
  const auto id=[&]{return test_value(checkpoint_source_identity(target.fd,table.fd,{}));};
  const auto first=id();
  test_require(first==id(),"stable open source identity");
  File reopened(model);
  test_require(test_value(checkpoint_source_identity(reopened.fd,table.fd,{}))==first,"identity survives reopening");
  test_require(!checkpoint_source_identity(-1,table.fd,{}),"unreadable target descriptor");
  test_require(!checkpoint_source_identity(target.fd,-1,{}),"unreadable table descriptor");
  test_require(test_value(checkpoint_source_identity(table.fd,target.fd,{}))!=first,"source ordering");
  auto writer=test_value(Qwen4StateWriter::create(cache,first,{},0));
  test_ok(writer.finish());
  test_require(test_value(Qwen4StateReader::open(cache,id())).has_value(),"same model accepts cache");
  for (const auto& path:{model,engram}) {
    write_file(dir+"/replacement","CCCC");
    test_require(rename((dir+"/replacement").c_str(),path.c_str())==0,"replace path");
    File updated(path);
    const auto fresh=test_value(checkpoint_source_identity(path==model?updated.fd:target.fd,
                                                          path==engram?updated.fd:table.fd,{}));
    test_require(fresh!=id(),"source follows the mapped file descriptor, not the current path");
    test_require(!test_value(Qwen4StateReader::open(cache,fresh)),"same-size replacement restored a stale cache");
  }
  const auto before=id();
  const timespec times[]{{0,UTIME_OMIT},{1729345500,9}};
  test_require(futimens(target.fd,times)==0,"alter timestamp");
  test_require(id()!=before,"updated target timestamp did not change identity");
  const auto seconds=id();
  const timespec changed[]{{0,UTIME_OMIT},{1729345500,10}};
  test_require(futimens(target.fd,changed)==0 && id()!=seconds,"nanosecond timestamp change");
  const auto draft=[&]{return checkpoint_source_identity(target.fd,table.fd,dir);};
  test_require(!draft(),"missing draft model");
  write_file(dir+"/model.safetensors","0123");
  const auto no_config=test_value(draft());
  test_require(no_config!=id(),"draft model ignored");
  write_file(dir+"/config.json","{}");
  const auto configured=test_value(draft());
  test_require(configured!=no_config,"new draft config ignored");
  write_file(dir+"/replacement","4567");
  test_require(rename((dir+"/replacement").c_str(),(dir+"/model.safetensors").c_str())==0,"replace draft");
  test_require(test_value(draft())!=configured,"draft model replacement ignored");
  std::error_code ec;
  std::filesystem::remove_all(dir,ec);
  test_require(!ec,"remove fixtures");
}

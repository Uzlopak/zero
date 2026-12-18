#include "cli/download.hpp"

#include <algorithm>
#include <cerrno>
#include <filesystem>
#include <fcntl.h>
#include <iostream>
#include <spawn.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include <vector>

namespace zero {
namespace {
constexpr std::string_view usage="zero download --repo OWNER/REPO --file PATH --output FILE [--revision REF]";

bool safe_path(std::string_view path) {
  if (path.find('\\')!=path.npos || std::ranges::any_of(path,[](char c) { return uint8_t(c)<32 || c==127; }))
    return false;
  for (;;) {
    const auto slash=path.find('/');
    const auto part=path.substr(0,slash);
    if (part.empty() || part=="." || part=="..") return false;
    if (slash==path.npos) return true;
    path.remove_prefix(slash+1);
  }
}

bool plain(char c) {
  return (c>='a' && c<='z') || (c>='A' && c<='Z') || (c>='0' && c<='9') || c=='-' || c=='.' || c=='_';
}

std::string encode(std::string_view text, bool nested) {
  std::string result;
  constexpr char hex[]="0123456789ABCDEF";
  for (const char c:text) {
    if (plain(c) || c=='~' || (nested && c=='/')) result+=c;
    else {
      result+='%';
      result+=hex[uint8_t(c)>>4];
      result+=hex[uint8_t(c)&15];
    }
  }
  return result;
}

struct File {
  int fd;
  ~File() { if (fd>=0) close(fd); }
};
struct Actions {
  posix_spawn_file_actions_t actions{};
  int error=posix_spawn_file_actions_init(&actions);
  ~Actions() { if (!error) posix_spawn_file_actions_destroy(&actions); }
};

[[nodiscard]] Status transfer(const std::string& url,int fd) {
  // curl writes bytes to the private descriptor. Only the final HTTP status comes through stdout.
  int pipe_fds[2]{};
  if (pipe2(pipe_fds,O_CLOEXEC)) return failure("cannot create curl status pipe",ErrorCode::io,errno);
  const File input{pipe_fds[0]};
  pid_t pid=0;
  {
    const File output{pipe_fds[1]};
    const int child_fd=output.fd==3?4:3;
    Actions spawn;
    if (spawn.error || posix_spawn_file_actions_adddup2(&spawn.actions,fd,child_fd) ||
        posix_spawn_file_actions_adddup2(&spawn.actions,output.fd,STDOUT_FILENO))
      return failure("cannot prepare curl",ErrorCode::io);
    std::vector<std::string> flags{"curl","--disable","--fail","--globoff","--disallow-username-in-url",
        "--proto","=https","--proto-redir","=https","--location","--max-redirs","5","--connect-timeout","30",
        "--speed-limit","1","--speed-time","120","--progress-bar","--output","/proc/self/fd/"+std::to_string(child_fd),
        "--write-out","%{http_code}","--url",url};
    std::vector<char*> argv;
    for (auto& arg:flags) argv.push_back(arg.data());
    argv.push_back(nullptr);
    // Resolve curl on the caller's PATH. No inherited proxy, certificate overrides, HF tokens or curl configuration.
    char* env[]{nullptr};
    const int error=posix_spawnp(&pid,"curl",&spawn.actions,nullptr,argv.data(),env);
    if (error) return failure("cannot launch curl (install curl and check PATH)",ErrorCode::io,error);
  }
  std::string status;
  for (;;) {
    char chunk[32];
    const auto n=read(input.fd,chunk,sizeof chunk);
    if (n<0 && errno==EINTR) continue;
    if (n<=0) break;
    if (status.size()<=3) status.append(chunk,size_t(n));
  }
  int result=0;
  while (waitpid(pid,&result,0)<0)
    if (errno!=EINTR) return failure("cannot wait for curl",ErrorCode::io,errno);
  if (!WIFEXITED(result)) return failure("curl interrupted",ErrorCode::io);
  if (WEXITSTATUS(result)) return failure("curl failed with exit code "+std::to_string(WEXITSTATUS(result)),ErrorCode::io);
  if (status!="200") return failure("download requires a complete HTTP 200 response",ErrorCode::io);
  return {};
}

[[nodiscard]] Status download(const std::string& url,const std::filesystem::path& output) {
  const auto parent=output.has_parent_path()?output.parent_path():std::filesystem::path(".");
  const auto name=output.filename();
  if (name.empty() || name=="." || name==".." || output=="-") return failure("--output needs a file name");
  const File directory{open(parent.c_str(),O_RDONLY|O_DIRECTORY|O_CLOEXEC)};
  if (directory.fd<0) return failure("cannot open download directory "+parent.string(),ErrorCode::io,errno);
  struct stat st{};
  if (!fstatat(directory.fd,name.c_str(),&st,AT_SYMLINK_NOFOLLOW)) return failure("output already exists: "+output.string());
  if (errno!=ENOENT) return failure("cannot inspect download destination",ErrorCode::io,errno);

  // Unnamed staging also self-cleans on interruption. A sibling temporary file covers filesystems without O_TMPFILE.
  struct Temporary {
    std::string path;
    ~Temporary() { if (!path.empty()) unlink(path.c_str()); }
  } temporary;
  File file{openat(directory.fd,".",O_TMPFILE|O_RDWR|O_CLOEXEC,0600)};
  if (file.fd<0) {
    std::string path="/proc/self/fd/"+std::to_string(directory.fd)+"/.zero-download-XXXXXX";
    file.fd=mkostemp(path.data(),O_CLOEXEC);
    if (file.fd<0) return failure("cannot create download file",ErrorCode::io,errno);
    temporary.path=std::move(path);
  }
  ZERO_CHECK(transfer(url,file.fd));
  if (fstat(file.fd,&st) || st.st_size<=0) return failure("download produced no data",ErrorCode::io);
  if (fsync(file.fd)) return failure("cannot persist downloaded bytes",ErrorCode::io,errno);
  // A concurrent creator or a dangling symlink must win. Linking the open inode never truncates an existing path.
  const auto source="/proc/self/fd/"+std::to_string(file.fd);
  if (linkat(AT_FDCWD,source.c_str(),directory.fd,name.c_str(),AT_SYMLINK_FOLLOW))
    return failure("cannot publish download without overwriting "+output.string(),ErrorCode::io,errno);
  return {};
}
}

Result<int> run_download(std::span<const std::string_view> args) {
  if (args.size()==1 && (args.front()=="--help" || args.front()=="-h")) {
    std::cout<<usage<<"\nDownload one public Hugging Face model file. The default revision is main.\n";
    return 0;
  }
  std::string_view repo,file,output,revision;
  for (size_t i=0;i<args.size();i+=2) {
    const auto flag=args[i];
    auto* value=flag=="--repo"?&repo:flag=="--file"?&file:flag=="--revision"?&revision:flag=="--output"?&output:nullptr;
    if (!value || !value->empty() || i+1>=args.size() || args[i+1].empty() || args[i+1].find('\0')!=flag.npos)
      return failure(std::string(usage));
    *value=args[i+1];
  }
  if (repo.empty() || file.empty() || output.empty()) return failure(std::string(usage));
  if (revision.empty()) revision="main";
  if (!safe_path(repo) || std::ranges::count(repo,'/')!=1 ||
      !std::ranges::all_of(repo,[](char c) { return c=='/' || plain(c); }))
    return failure("--repo requires OWNER/REPO");
  if (!safe_path(file) || !safe_path(revision)) return failure("invalid repository file or revision");
  const auto url="https://huggingface.co/"+std::string(repo)+"/resolve/"+encode(revision,false)+"/"+encode(file,true);
  ZERO_CHECK(download(url,output));
  return 0;
}
}

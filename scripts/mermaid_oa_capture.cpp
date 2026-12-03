// Optional stand-alone Level Zero OA collector. The child remains an ANV/Vulkan
// process; OA observes the entire device, including unrelated GPU clients.
#include <level_zero/ze_api.h>
#include <level_zero/zet_api.h>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <cerrno>
#include <vector>
#include <poll.h>
#include <sys/socket.h>
#include <signal.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/wait.h>

namespace {
[[nodiscard]] bool check(ze_result_t result, const char* operation) {
  if (result == ZE_RESULT_SUCCESS) return true;
  std::fprintf(stderr, "%s status=%x (capture rejected)\n", operation, result);
  return false;
}
struct Session {
  ze_context_handle_t context{};
  ze_device_handle_t device{};
  zet_metric_streamer_handle_t stream{};
  ~Session() {
    if (stream) (void)zetMetricStreamerClose(stream);
    if (context) {
      (void)zetContextActivateMetricGroups(context, device, 0, nullptr);
      (void)zeContextDestroy(context);
    }
  }
};
double number(const zet_typed_value_t& value) {
  switch(value.type) {
    case ZET_VALUE_TYPE_UINT64: return double(value.value.ui64);
    case ZET_VALUE_TYPE_UINT32: return value.value.ui32;
    case ZET_VALUE_TYPE_FLOAT32: return value.value.fp32;
    case ZET_VALUE_TYPE_FLOAT64: return value.value.fp64;
    case ZET_VALUE_TYPE_BOOL8: return value.value.b8;
    default: return 0;
  }
}
bool receive(int fd,char expected,int timeout) {
  pollfd ready{fd,POLLIN,0};
  int result;
  do { result=poll(&ready,1,timeout); } while(result<0 && errno==EINTR);
  char message=0;
  return result>0 && recv(fd,&message,1,0)==1 && message==expected;
}
struct Child {
  pid_t pid=-1;
  int socket=-1;
  ~Child() {
    if(socket>=0) close(socket);
    if(pid>0) { kill(pid,SIGKILL); (void)waitpid(pid,nullptr,0); }
  }
};
}
int main(int argc, char** argv) {
  if (argc < 3) return 1;
  if (!check(zeInit(0), "init")) return 2;
  uint32_t count=0;
  if (!check(zeDriverGet(&count, nullptr), "drivers") || count != 1) return 3;
  ze_driver_handle_t driver{};
  if (!check(zeDriverGet(&count, &driver), "driver")) return 3;
  Session session;
  count=0;
  if (!check(zeDeviceGet(driver, &count, nullptr), "devices") || count != 1) return 4;
  if (!check(zeDeviceGet(driver, &count, &session.device), "device")) return 4;
  ze_device_properties_t device{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES};
  if (!check(zeDeviceGetProperties(session.device, &device), "device properties")) return 4;
  std::printf("device=%s deviceId=%x\n", device.name, device.deviceId);
  std::printf("vendorID=%u deviceID=%u\n",device.vendorId,device.deviceId);
  ze_context_desc_t descriptor{ZE_STRUCTURE_TYPE_CONTEXT_DESC};
  if (!check(zeContextCreate(driver, &descriptor, &session.context), "context")) return 5;
  count=0;
  if (!check(zetMetricGroupGet(session.device, &count, nullptr), "groups")) return 6;
  std::vector<zet_metric_group_handle_t> groups(count);
  if (!check(zetMetricGroupGet(session.device, &count, groups.data()), "groups")) return 6;
  zet_metric_group_handle_t selected{};
  for(auto group: groups) {
    zet_metric_group_properties_t p{ZET_STRUCTURE_TYPE_METRIC_GROUP_PROPERTIES};
    if (!check(zetMetricGroupGetProperties(group, &p), "group properties")) return 7;
    if (!std::strcmp(p.name, argv[1]) &&
        (p.samplingType & ZET_METRIC_GROUP_SAMPLING_TYPE_FLAG_TIME_BASED)) {
      selected=group;
      std::printf("candidate=%s sampling=%x domain=%u metrics=%u\n",
                  p.name, p.samplingType, p.domain, p.metricCount);
      break;
    }
  }
  if (!selected) return 8;
  int sockets[2];
  if(socketpair(AF_UNIX,SOCK_STREAM,0,sockets)) return 9;
  char descriptor_text[32]; std::snprintf(descriptor_text,sizeof(descriptor_text),"%d",sockets[1]);
  if(setenv("ZERO_MERMAID_OA_FD",descriptor_text,1)) { close(sockets[0]); close(sockets[1]); return 9; }
  Child child;
  child.pid=fork();
  if(child.pid<0) { unsetenv("ZERO_MERMAID_OA_FD"); close(sockets[0]); close(sockets[1]); return 9; }
  if(child.pid==0) {
    close(sockets[0]);
    int sink=open("/dev/null",O_WRONLY);
    if(sink<0 || dup2(sink,STDOUT_FILENO)<0) _exit(126);
    close(sink);
    execvp(argv[2],argv+2); _exit(127);
  }
  unsetenv("ZERO_MERMAID_OA_FD");
  close(sockets[1]); child.socket=sockets[0];
  if(!receive(child.socket,'S',120000)) return 9;
  if (!check(zetContextActivateMetricGroups(session.context, session.device, 1, &selected), "activate")) return 9;
  zet_metric_streamer_desc_t stream{ZET_STRUCTURE_TYPE_METRIC_STREAMER_DESC};
  stream.notifyEveryNReports=100;
  stream.samplingPeriod=1000000;
  if (!check(zetMetricStreamerOpen(session.context, session.device, selected, &stream, nullptr, &session.stream), "open")) return 10;
  std::printf("samplingPeriod=%u\n", stream.samplingPeriod);
  std::fflush(stdout);
  auto begin=std::chrono::steady_clock::now();
  if(send(child.socket,"A",1,MSG_NOSIGNAL)!=1) return 11;
  std::vector<uint8_t> raw;
  bool valid=true;
  int status=0;
  unsigned chunks=0;
  // Drain regularly: an overflow or any API warning invalidates the capture.
  for (;;) {
    size_t available=0;
    if (!check(zetMetricStreamerReadData(session.stream, UINT32_MAX, &available, nullptr), "read size")) valid=false;
    if (available) {
      std::vector<uint8_t> chunk(available);
      if (!check(zetMetricStreamerReadData(session.stream, UINT32_MAX, &available, chunk.data()), "read")) valid=false;
      else raw.insert(raw.end(), chunk.begin(), chunk.begin()+available);
      ++chunks;
    }
    pollfd ready{child.socket,POLLIN,0};
    int result=poll(&ready,1,5);
    if(result>0) {
      if(!receive(child.socket,'E',0)) valid=false;
      break;
    }
    if(result<0 && errno!=EINTR) { valid=false; break; }
    if(std::chrono::steady_clock::now()-begin>std::chrono::seconds(120)) { valid=false; break; }
  }
  // Read once more after END: the previous poll may have preceded the final OA report.
  size_t available=0;
  if(!check(zetMetricStreamerReadData(session.stream,UINT32_MAX,&available,nullptr),"final read size")) valid=false;
  if(available) {
    std::vector<uint8_t> chunk(available);
    if(!check(zetMetricStreamerReadData(session.stream,UINT32_MAX,&available,chunk.data()),"final read")) valid=false;
    else { raw.insert(raw.end(),chunk.begin(),chunk.begin()+available); ++chunks; }
  }
  auto wall=std::chrono::duration<double>(std::chrono::steady_clock::now()-begin).count();
  if(!valid) return 12;
  if(!check(zetMetricStreamerClose(session.stream),"close")) return 12;
  session.stream=nullptr;
  if(!check(zetContextActivateMetricGroups(session.context,session.device,0,nullptr),"deactivate")) return 12;
  if(send(child.socket,"A",1,MSG_NOSIGNAL)!=1) return 12;
  // Child still writes the replay graph. Bound that finalization independently.
  auto deadline=std::chrono::steady_clock::now()+std::chrono::seconds(120);
  for(;;) {
    auto done=waitpid(child.pid,&status,WNOHANG);
    if(done==child.pid) { child.pid=-1; break; }
    if(done<0 || std::chrono::steady_clock::now()>deadline) return 12;
    usleep(5000);
  }
  std::printf("child=%d chunks=%u dropped=%u wall_seconds=%.9g\n",status,chunks,unsigned(!valid),wall);
  if (!valid || !WIFEXITED(status) || WEXITSTATUS(status)) return 12;
  count=0;
  if (!check(zetMetricGroupCalculateMetricValues(selected, ZET_METRIC_GROUP_CALCULATION_TYPE_METRIC_VALUES,
      raw.size(), raw.data(), &count, nullptr), "calculate size")) return 13;
  std::vector<zet_typed_value_t> values(count);
  if (!check(zetMetricGroupCalculateMetricValues(selected, ZET_METRIC_GROUP_CALCULATION_TYPE_METRIC_VALUES,
      raw.size(), raw.data(), &count, values.data()), "calculate")) return 14;
  uint32_t metrics=0;
  if (!check(zetMetricGet(selected, &metrics, nullptr), "metrics") || !metrics || !count || count%metrics) return 15;
  std::vector<zet_metric_handle_t> handles(metrics);
  if (!check(zetMetricGet(selected, &metrics, handles.data()), "metrics")) return 15;
  for(uint32_t i=0; i<metrics; ++i) {
    zet_metric_properties_t p{ZET_STRUCTURE_TYPE_METRIC_PROPERTIES};
    if (!check(zetMetricGetProperties(handles[i], &p), "metric properties")) return 16;
    if (i==0 && (std::strcmp(p.name,"GpuTime") || std::strcmp(p.resultUnits,"ns"))) return 17;
    double sum=0, weighted=0, duration=0;
    for(uint32_t j=i; j<count; j+=metrics) {
      if(values[j-i].type!=ZET_VALUE_TYPE_UINT64 || !std::isfinite(number(values[j]))) return 17;
      double dt=number(values[j-i]);
      sum+=number(values[j]);
      weighted+=number(values[j])*dt;
      duration+=dt;
    }
    if (!std::strcmp(p.resultUnits,"percent") && duration>0)
      std::printf("weighted_metric=%s mean_percent=%.12g duration_ns=%.0f\n",p.name,weighted/duration,duration);
    std::printf("metric=%s unit=%s count=%u sum=%.17g description=%s\n",p.name,p.resultUnits,count/metrics,sum,p.description);
  }
  if(!check(zeContextDestroy(session.context),"destroy")) return 19;
  session.context=nullptr;
  return std::fflush(stdout) || std::ferror(stdout) ? 20 : 0;
}

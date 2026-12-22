#include "studio/report.hpp"
#include "studio/stats.hpp"
#include <cstdio>
#include <ctime>
#include <filesystem>
#include <fstream>

namespace zero {
namespace {
double median(const std::vector<DispatchCounters>& all, double DispatchCounters::*field) {
  std::vector<double> values;
  for (const auto& c:all) values.push_back(c.*field);
  return studio_quantile(std::move(values),0.5);
}
// The shipped result of the same kernel.
const StudioResult& base_of(const std::vector<StudioResult>& all, const StudioResult& r) {
  for (const auto& b:all) if (b.kernel==r.kernel && b.variant=="shipped") return b;
  return r;
}
}

void print_studio_results(const std::vector<StudioResult>& results) {
  bool timed=false, counted=false;
  for (const auto& r:results) { timed|=!r.ms.empty(); counted|=!r.counters.empty(); }
  const auto name=[](const StudioResult& r) { std::printf("%-8s %-18s",r.kernel.c_str(),r.variant.c_str()); };
  std::printf("%s\n%-8s %-18s %-6s %8s %-7s",timed?"times":"outputs","kernel","variant","output","error","shipped");
  if (timed) std::printf(" %8s %8s %8s %6s  %s","ms","p10","p90","GB/s","x shipped (p10-p90)");
  std::printf("\n");
  for (const auto& r:results) {
    name(r);
    std::printf(" %-6s %8.1e %-7s",!r.passed?"WRONG":r.exact?"exact":"loose",r.error,r.same_as_shipped?"same":"differs");
    if (!r.ms.empty()) {
      const double ms=studio_quantile(r.ms,0.5);
      const auto up=studio_speedups(base_of(results,r).ms,r.ms);
      std::printf(" %8.3f %8.3f %8.3f %6.1f  %.3f (%.3f-%.3f)",ms,studio_quantile(r.ms,0.1),studio_quantile(r.ms,0.9),
                  double(r.bytes)/ms/1e6,studio_quantile(up,0.5),studio_quantile(up,0.1),studio_quantile(up,0.9));
    }
    std::printf("\n");
  }
  std::printf("\ncode (per thread, counted in the .asm)\n%-8s %-18s %4s %4s %5s %6s %5s %6s %6s %5s %8s %5s %5s\n","kernel","variant",
              "simd","grf","spill","instr","loads","stores","sends+","sync","barriers","mov","dpas");
  for (const auto& r:results) {
    name(r);
    std::printf(" %4u %4u %5u",r.subgroup,r.registers,r.spill_bytes);
    if (const auto& c=r.code) std::printf(" %6u %5u %6u %6u %5u %8u %5u %5u",c->instructions,c->loads,c->stores,c->other_sends,c->syncs,c->barriers,c->moves,c->dpas);
    std::printf("\n");
  }
  bool measured=false;
  for (const auto& r:results) measured|=r.accuracy.has_value();
  if (measured) {
    std::printf("\naccuracy against the reference in double (ulp = float steps; closer/farther than the CPU float reference)\n");
    std::printf("%-8s %-18s %10s %12s %12s %12s\n","kernel","variant","max ulp","values off","closer","farther");
    const auto row=[](const char* kernel, const char* variant, const StudioAccuracy& a) {
      std::printf("%-8s %-18s %10llu %12llu %12llu %12llu\n",kernel,variant,(unsigned long long)a.max_ulp,
                  (unsigned long long)a.off,(unsigned long long)a.closer,(unsigned long long)a.farther);
    };
    for (const auto& r:results) {
      if (r.cpu_accuracy) row(r.kernel.c_str(),"(cpu float)",*r.cpu_accuracy);
      if (r.accuracy) row(r.kernel.c_str(),r.variant.c_str(),*r.accuracy);
    }
  }
  if (!counted) return;
  std::printf("\ncounters (hardware, per dispatch)\n%-8s %-18s %5s %8s %8s %6s %6s %6s %7s %5s %5s %5s\n","kernel","variant","MHz",
              "read MB","write MB","act%","stall%","send%","occup%","ipc","xmx%","fpu%");
  for (const auto& r:results) {
    if (r.counters.empty()) continue;
    const auto m=[&](double DispatchCounters::*field) { return median(r.counters,field); };
    name(r);
    std::printf(" %5.0f %8.1f %8.1f %6.1f %6.1f %6.1f %7.1f %5.2f %5.1f %5.1f\n",m(&DispatchCounters::mhz),
                m(&DispatchCounters::read_bytes)/1e6,m(&DispatchCounters::write_bytes)/1e6,m(&DispatchCounters::active),
                m(&DispatchCounters::stall),m(&DispatchCounters::send),m(&DispatchCounters::occupancy),m(&DispatchCounters::ipc),
                m(&DispatchCounters::xmx),m(&DispatchCounters::fpu));
  }
}

Status append_studio_results(const std::string& path, const std::string& case_name, const std::string& label,
                             const std::vector<StudioResult>& results) {
  std::error_code error;
  if (const auto folder=std::filesystem::path(path).parent_path();!folder.empty())
    std::filesystem::create_directories(folder,error);
  if (error) return failure("cannot create the folder of "+path,ErrorCode::io);
  std::ofstream out(path,std::ios::app);
  const auto time=std::time(nullptr);
  for (const auto& r:results) {
    out<<"{\"time\":"<<time<<",\"case\":\""<<case_name<<"\",\"label\":\""<<label<<"\",\"kernel\":\""<<r.kernel
       <<"\",\"variant\":\""<<r.variant<<"\",\"correct\":"<<(r.passed?"true":"false")<<",\"exact\":"<<(r.exact?"true":"false")<<",\"error\":"<<r.error
       <<",\"same_as_shipped\":"<<(r.same_as_shipped?"true":"false")<<",\"grf\":"<<r.registers
       <<",\"spill_bytes\":"<<r.spill_bytes<<",\"rounds\":"<<r.ms.size()<<",\"median_ms\":"<<studio_quantile(r.ms,0.5)
       <<",\"p10_ms\":"<<studio_quantile(r.ms,0.1)<<",\"p90_ms\":"<<studio_quantile(r.ms,0.9)
       <<",\"speedup\":"<<studio_quantile(studio_speedups(base_of(results,r).ms,r.ms),0.5)
       <<",\"speedup_p10\":"<<studio_quantile(studio_speedups(base_of(results,r).ms,r.ms),0.1)
       <<",\"speedup_p90\":"<<studio_quantile(studio_speedups(base_of(results,r).ms,r.ms),0.9);
    if (const auto& c=r.code)
      out<<",\"instructions\":"<<c->instructions<<",\"loads\":"<<c->loads<<",\"stores\":"<<c->stores<<",\"syncs\":"<<c->syncs<<",\"barriers\":"<<c->barriers<<",\"movs\":"<<c->moves<<",\"dpas\":"<<c->dpas;
    if (!r.counters.empty())
      out<<",\"mhz\":"<<median(r.counters,&DispatchCounters::mhz)<<",\"read_bytes\":"<<median(r.counters,&DispatchCounters::read_bytes)
         <<",\"write_bytes\":"<<median(r.counters,&DispatchCounters::write_bytes)
         <<",\"active\":"<<median(r.counters,&DispatchCounters::active)<<",\"stall\":"<<median(r.counters,&DispatchCounters::stall)
         <<",\"send\":"<<median(r.counters,&DispatchCounters::send)<<",\"occupancy\":"<<median(r.counters,&DispatchCounters::occupancy)
         <<",\"ipc\":"<<median(r.counters,&DispatchCounters::ipc)<<",\"xmx\":"<<median(r.counters,&DispatchCounters::xmx)
         <<",\"fpu\":"<<median(r.counters,&DispatchCounters::fpu);
    out<<"}\n";
  }
  if (!out.flush()) return failure("cannot write "+path,ErrorCode::io);
  return {};
}
}

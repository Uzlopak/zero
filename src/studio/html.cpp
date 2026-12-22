#include "studio/results.hpp"
#include <algorithm>
#include <cstdio>

namespace zero {
namespace {
std::string escaped(std::string_view text) {
  std::string out;
  for (const char c:text)
    if (c=='&') out+="&amp;"; else if (c=='<') out+="&lt;"; else if (c=='>') out+="&gt;"; else if (c=='"') out+="&quot;"; else out+=c;
  return out;
}
std::string fixed(double value, int digits=2) {
  char text[48];
  std::snprintf(text,sizeof(text),"%.*f",digits,value);
  return text;
}
std::string cell(const StudioRecord& r, const char* key, double scale=1, int digits=0) {
  return r.has(key) ? "<td>"+fixed(r.value(key)*scale,digits)+"</td>" : "<td class=none>-</td>";
}
const char* status(const StudioRecord& r) {
  if (!r.value("correct")) return r.value("same_as_shipped")?"WRONG (as shipped)":"WRONG";
  if (!r.has("exact")) return "ok";
  return r.value("exact")?"exact":"loose";
}
// A speedup as a bar from zero, the p10-p90 range as a line over it, and a mark at 1.0 (the shipped kernel).
std::string bar(const StudioRecord& r, double scale) {
  const double speed=r.value("speedup"), low=r.value("speedup_p10",speed), high=r.value("speedup_p90",speed);
  const auto at=[&](double v) { return fixed(100*std::clamp(v/scale,0.0,1.0),1); };
  const char* tone=low>1.02?"up":high<0.98?"down":"even";
  return std::string("<div class=track><i class=")+tone+" style=\"width:"+at(speed)+"%\"></i><s style=\"left:"+at(low)+
         "%;width:"+fixed(100*std::clamp((high-low)/scale,0.0,1.0),1)+"%\"></s><b style=\"left:"+at(1)+"%\"></b></div>";
}

std::string overview(const std::vector<StudioEntry>& entries, double scale) {
  std::map<std::pair<std::string,std::string>,const StudioEntry*> best;
  for (const auto& e:entries) {
    if (e.timed.variant=="shipped" || !e.usable()) continue;
    const StudioEntry*& kept=best[{e.timed.kernel,e.timed.case_name}];
    if (!kept || e.timed.value("speedup")>kept->timed.value("speedup")) kept=&e;
  }
  std::vector<const StudioEntry*> order;
  for (const auto& [key,e]:best) order.push_back(e);
  std::ranges::sort(order,[](const auto* a, const auto* b) { return a->timed.value("speedup")>b->timed.value("speedup"); });
  std::string out="<h2>Best variant of each kernel</h2><table><tr><th>kernel<th>variant<th>output<th>&times; shipped<th class=wide></tr>";
  for (const auto* e:order) {
    const auto& r=e->timed;
    out+="<tr><td><a href=\"#"+escaped(r.case_name)+"\">"+escaped(r.kernel)+"</a></td><td>"+escaped(r.variant)+"</td><td>"+
         status(r)+"</td><td>"+fixed(r.value("speedup"))+"</td><td>"+bar(r,scale)+"</td></tr>";
  }
  return out+"</table>";
}

std::string row(const StudioEntry& e, double scale) {
  const auto& r=e.timed;
  const auto& c=e.counters;
  const std::string mark=status(r);
  std::string out="<tr><td>"+escaped(r.variant)+"</td><td class="+mark.substr(0,mark.find(' '))+">"+mark+"</td>";
  out+="<td>"+fixed(r.value("median_ms"),3)+"</td><td>"+fixed(r.value("p10_ms"),3)+"&ndash;"+fixed(r.value("p90_ms"),3)+"</td>";
  out+="<td>"+fixed(r.value("speedup"))+"</td><td>"+bar(r,scale)+"</td>";
  out+=cell(c,"read_bytes",1e-6)+cell(c,"write_bytes",1e-6)+cell(c,"stall",1,1)+cell(c,"active",1,1);
  out+=cell(r,"instructions")+cell(r,"loads")+cell(r,"stores")+cell(r,"movs")+cell(r,"syncs")+cell(r,"grf")+cell(r,"spill_bytes");
  out+="<td class=history>";
  for (const auto& [label,speed]:e.history) out+=escaped(label)+" "+fixed(speed)+"<br>";
  return out+"</td></tr>";
}
}

std::string studio_html(const std::vector<StudioEntry>& entries) {
  double scale=1.2;
  for (const auto& e:entries) if (e.usable()) scale=std::max(scale,e.timed.value("speedup_p90",e.timed.value("speedup")));
  std::string out=
    "<!DOCTYPE html>\n<html lang=en><meta charset=utf-8><title>Kernel studio report</title>\n<style>"
    ":root{--bg:#fff;--fg:#1a1a1a;--dim:#777;--line:#ddd;--up:#2e8b57;--down:#c0504d;--even:#9aa0a6}"
    "@media(prefers-color-scheme:dark){:root{--bg:#161616;--fg:#e6e6e6;--dim:#999;--line:#333}}"
    "body{background:var(--bg);color:var(--fg);font:13px system-ui,sans-serif;margin:24px}"
    "table{border-collapse:collapse;margin-bottom:24px}td,th{border-bottom:1px solid var(--line);padding:3px 8px;text-align:right;white-space:nowrap}"
    "td:first-child,th:first-child{text-align:left}th{color:var(--dim);font-weight:600}a{color:inherit}"
    ".track{position:relative;width:240px;height:12px}.track i{position:absolute;left:0;top:1px;height:10px;background:var(--even)}"
    ".track i.up{background:var(--up)}.track i.down{background:var(--down)}.track s{position:absolute;top:5px;height:2px;background:var(--fg)}"
    ".track b{position:absolute;top:-2px;height:16px;width:1px;background:var(--fg)}"
    ".WRONG{color:var(--down);font-weight:700}.loose{color:#b8860b}.none,.history{color:var(--dim)}.scroll{overflow-x:auto}"
    "</style>\n<h1>Kernel studio report</h1><p>Speed is the shipped kernel's time over the variant's, paired round by round; "
    "the line on a bar is p10&ndash;p90 and the upright mark is 1.0. A variant that neither matches its reference nor the "
    "shipped bits is left out of the overview. These are microbenchmarks: a gain counts only once zero bench shows it.</p>\n";
  out+=overview(entries,scale);
  std::string open;
  for (const auto& e:entries) {
    const auto& r=e.timed;
    if (r.case_name!=open) {
      if (!open.empty()) out+="</table></div>";
      open=r.case_name;
      out+="<h2 id=\""+escaped(open)+"\">"+escaped(r.kernel)+" <small>"+escaped(open)+", run "+escaped(r.label)+
           "</small></h2><div class=scroll><table><tr><th>variant<th>output<th>ms<th>p10&ndash;p90<th>&times;<th>"
           "<th>read MB<th>write MB<th>stall %<th>active %<th>instr<th>loads<th>stores<th>mov<th>sync<th>GRF<th>spill<th>earlier</tr>";
    }
    out+=row(e,scale);
  }
  if (!open.empty()) out+="</table></div>";
  return out+"\n</html>\n";
}
}

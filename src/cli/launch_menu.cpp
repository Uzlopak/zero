#include "cli/launch_menu.hpp"

#include <format>

namespace zero {
namespace {
constexpr std::array<std::string_view,launch_keys> labels{
    "Model","Image input (mmproj)","Thinking","Drafting","Drafted tokens, at most","Engram table","Context size","Parallel slots","KV cache type",
    "Experts in RAM per layer","Prompt cache","  size in RAM (MiB)","  size on disk (MiB)","Port"};

std::string_view hint(std::string_view cache) {
  if (cache=="none") return "Every prompt is read in full.";
  if (cache=="ram") return "Reuses prompts already read, until the server stops.";
  return "Also saves conversations and the system prompt, so they survive a restart. Unused for 30 days: deleted.";
}
double gib(uint64_t bytes) { return double(bytes)/double(1ull<<30); }
}

std::vector<LaunchInput> launch_inputs(std::string_view bytes) {
  using enum LaunchInput;
  std::vector<LaunchInput> inputs;
  for (size_t i=0;i<bytes.size();++i) {
    const char c=bytes[i];
    if (c=='\x1b' && i+1<bytes.size() && (bytes[i+1]=='[' || bytes[i+1]=='O')) {
      // Parameters, then one final byte from '@' to '~'.
      size_t end=i+2;
      while (end<bytes.size() && (bytes[end]<'@' || bytes[end]>'~')) ++end;
      if (end==i+2 && end<bytes.size()) {
        if (bytes[end]=='A') inputs.push_back(up);
        if (bytes[end]=='B') inputs.push_back(down);
        if (bytes[end]=='C') inputs.push_back(next);
        if (bytes[end]=='D') inputs.push_back(previous);
      }
      i=end;
      continue;
    }
    if (c=='k') inputs.push_back(up);
    if (c=='j') inputs.push_back(down);
    if (c=='l' || c==' ') inputs.push_back(next);
    if (c=='h') inputs.push_back(previous);
    if (c=='\n' || c=='\r') inputs.push_back(enter);
    if (c=='q') inputs.push_back(quit);
  }
  return inputs;
}

LaunchAction LaunchMenu::press(LaunchInput input) {
  using enum LaunchInput;
  if (input==enter) return LaunchAction::start;
  if (input==quit) return LaunchAction::leave;
  if (input==next || input==previous) {
    settings.step(selected(),input==next?1:-1);
    return LaunchAction::stay;
  }
  const auto keys=settings.shown();
  do row=(row+(input==down?1:keys.size()-1))%keys.size();
  while (settings.disabled(keys[row]));
  return LaunchAction::stay;
}

LaunchMemory launch_memory(const FitSizes& s,const FitPlan& p,uint64_t available,uint64_t reserve) {
  LaunchMemory m;
  m.streamed=p.slots>0;
  m.weights=s.weights;
  m.experts=m.streamed?p.expert_bytes+s.stream_fixed:s.experts;
  m.state=s.state_full;
  m.work=s.prefill+s.workspace+s.draft+s.joint+(m.streamed?s.stream_reserve:0);
  m.cache=s.checkpoints;
  m.staging=p.disk_staging;  // copies of a conversation on its way to disk
  m.reserve=reserve;
  m.fits=p.required<=available;
  // Short of memory, the startup and growth guards count too: they are what refuses the start.
  m.total=m.fits?p.peak:p.required-reserve;
  m.margin=m.fits?available-p.peak:p.required-available;
  return m;
}

LaunchMemory launch_split(const LaunchMemory& chosen,const LaunchMemory& image_only,const LaunchMemory& base) {
  auto split=base;
  split.drafting=int64_t(chosen.total)-int64_t(image_only.total);
  split.image=int64_t(image_only.total)-int64_t(base.total);
  split.total=chosen.total;
  split.margin=chosen.margin;
  split.fits=chosen.fits;
  split.streamed=chosen.streamed;
  return split;
}

std::string launch_frame(const LaunchMenu& menu,const LaunchMemory& memory,std::string_view error,uint64_t available) {
  const auto& s=menu.settings;
  std::string out=std::format("\n  zero serve    {:.1f} GiB of memory available\n\n",gib(available));
  const auto keys=s.shown();
  for (size_t i=0;i<keys.size();++i) {
    const auto key=keys[i];
    if (s.disabled(key)) {
      const bool size=key==LaunchKey::ramsize;
      out+=std::format("\x1b[2m    {:<28} {}\x1b[22m\n",size?"  size (MiB)":labels[size_t(key)],
                       !size && s.value(LaunchKey::draft)=="ngram"?"7, fixed":"-");
      continue;
    }
    const auto value=s.value(key);
    const auto shown=value=="on"?std::string("[x]"):value=="off" && key!=LaunchKey::draft?std::string("[ ]")
                                                              :std::format("< {} >",value);
    out+=std::format("  {} {:<28} {}\n",i==menu.row?'>':' ',labels[size_t(key)],shown);
  }
  const auto selected=menu.selected();
  if (selected==LaunchKey::cache || selected==LaunchKey::ramsize || selected==LaunchKey::disksize)
    out+=std::format("\n  {}\n",hint(s.value(LaunchKey::cache)));
  else if (selected==LaunchKey::drafts) out+="\n  More drafts help only while they are accepted, and take more memory.\n";
  else if (s.both() && selected==LaunchKey::model)
    out+="\n  Chat, and pictures at /image. Without room for both they take turns; a disk cache keeps the chat's prompts.\n";
  else out+="\n\n";
  out+='\n';
  if (s.image()) {
    out+="  Qwen-Image 2.1: a page at http://127.0.0.1:PORT that makes pictures. No chat.\n"
         "  Each picture loads the model stage by stage: about 8 GiB free is enough for 1024x1024.\n"
         "\n  up/down: move   space, left/right: change   enter: start   q: quit\n";
    return out;
  }
  const auto row=[&](std::string_view name,uint64_t bytes){out+=std::format("    {:<28} {:6.1f} GiB\n",name,gib(bytes));};
  if (!error.empty()) out+=std::format("  no estimate: {}\n",error);
  else {
    out+="  RAM-Usage with every slot at full context\n";
    row("weights without experts",memory.weights);
    row(memory.streamed?"expert weights, part in RAM":"expert weights",memory.experts);
    row("KV cache and slot state",memory.state);
    row("work buffers",memory.work);
    row("prompt cache in RAM",memory.cache);
    if (memory.staging) row("disk cache staging",memory.staging);
    const auto added=[&](std::string_view name,int64_t bytes){
      out+=std::format("    {:<28} {:6.1f} GiB\n",name,double(bytes)/double(1ull<<30));
    };
    added("drafting",memory.drafting);
    added("image input",memory.image);
    row("total needed",memory.total);
    if (memory.fits) out+=std::format("\n  fits: {:.1f} GiB left over\n",gib(memory.margin));
    else out+=std::format("\n  DOES NOT FIT: short by {:.1f} GiB (keeping {:.1f} GiB free)\n",gib(memory.margin),gib(memory.reserve));
  }
  if (s.value(LaunchKey::mmproj)=="on") out+="  image input counts its weights and largest tower buffers, not the image cache\n";
  out+="\n  up/down: move   space, left/right: change   enter: start   q: quit\n";
  return out;
}
}

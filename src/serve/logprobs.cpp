#include "serve/logprobs.hpp"
#include "serve/api.hpp"
#include "serve/json.hpp"

#include <cmath>
#include <format>
#include <set>

namespace zero::serve {
namespace {
void append(std::string& field,std::string value) {
  if (!field.empty()) field+=',';
  field+=value;
}
std::string token_fields(std::string_view text,float score) {
  std::string bytes;
  for (const char c:text) append(bytes,std::to_string(static_cast<unsigned char>(c)));
  return "\"token\":"+json_quote(text)+",\"logprob\":"+std::format("{}",score)+",\"bytes\":["+bytes+"]";
}

// Return the original byte positions for visible output. The parser can trim a
// prefix or suppress entire tagged tool blocks between two stretches of prose.
std::vector<size_t> positions(std::string_view raw,std::string_view visible,bool chat) {
  std::vector<size_t> result;
  result.reserve(visible.size());
  if (raw.starts_with(visible)) {
    for (size_t i=0;i<visible.size();++i) result.push_back(i);
    return result;
  }
  if (!chat) return {};
  std::string clean;
  for (size_t i=0;i<raw.size();) {
    const auto rest=raw.substr(i);
    if (rest.starts_with("<tool_call>")) {
      constexpr std::string_view close="</tool_call>";
      const auto end=rest.find(close);
      if (end==rest.npos) break;
      i+=end+close.size();
    } else if (rest.starts_with("<think>")) i+=7;
    else if (rest.starts_with("</think>")) i+=8;
    else {
      clean+=raw[i];
      result.push_back(i++);
    }
  }
  const auto start=clean.find(visible);
  if (start==clean.npos) return {};
  return {result.begin()+std::ptrdiff_t(start),result.begin()+std::ptrdiff_t(start+visible.size())};
}
}

Status Logprobs::push(int32_t token,std::string_view piece,std::span<const TokenProbability> report) {
  if (token<0 || report.empty() || report.size()>21 || report.front().id!=uint32_t(token))
    return failure("missing or mismatched token probability report",ErrorCode::validation);
  for (const auto& entry:report)
    if (!std::isfinite(entry.logprob) || entry.id>INT32_MAX || (engine_.vocabulary && entry.id>=engine_.vocabulary))
      return failure("invalid token probability report",ErrorCode::validation);
  if (piece.empty()) return {};
  Record record{base_+pending_.size()+piece.size(),report.front().logprob,{}};
  for (const auto& entry:report.subspan(1)) {
    const bool selected=entry.id==uint32_t(token);
    ZERO_ASSIGN(text,selected?Result<std::string>{""}:engine_.piece(int32_t(entry.id)));
    record.alternatives.push_back({std::move(text),entry.logprob,selected});
  }
  records_.push_back(std::move(record));
  pending_+=piece;
  return {};
}

std::string Logprobs::take(std::string_view visible) {
  if (visible.empty() || records_.empty()) return {};
  const auto data=positions(pending_,visible,chat_);
  if (data.empty()) return {};
  std::string content,probabilities,offsets,top;
  for (size_t i=0;i<data.size();) {
    const auto begin=i;
    while (!records_.empty() && records_.front().end<=base_+data[i]) records_.pop_front();
    if (records_.empty()) return {};
    const auto& record=records_.front();
    while (i<data.size() && base_+data[i]<record.end) ++i;
    const auto piece=visible.substr(begin,i-begin);
    std::string alternatives;
    std::set<std::string> seen;
    for (const auto& entry:record.alternatives) {
      const auto text=entry.selected?piece:std::string_view(entry.piece);
      if (chat_) append(alternatives,"{"+token_fields(text,entry.score)+"}");
      else if (auto key=json_quote(text);seen.insert(key).second)
        append(alternatives,key+":"+std::format("{}",entry.score));
    }
    if (chat_) {
      append(content,"{"+token_fields(piece,record.score)+",\"top_logprobs\":["+alternatives+"]}");
    } else {
      append(content,json_quote(piece));
      append(probabilities,std::format("{}",record.score));
      append(offsets,std::to_string(offset_));
      append(top,"{"+alternatives+"}");
      for (const char byte:piece) if ((static_cast<unsigned char>(byte)&0xc0)!=0x80) ++offset_;
    }
  }
  const auto count=data.back()+1;
  pending_.erase(0,count);
  base_+=count;
  while (!records_.empty() && records_.front().end<=base_) records_.pop_front();
  if (chat_) return ",\"logprobs\":{\"content\":["+content+"],\"refusal\":null}";
  return ",\"logprobs\":{\"tokens\":["+content+"],\"token_logprobs\":["+probabilities+
       "],\"text_offset\":["+offsets+"],\"top_logprobs\":["+top+"]}";
}
}

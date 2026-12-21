#include "serve/protocol_input.hpp"
#include "serve/protocol_output.hpp"

namespace zero::serve::protocol {
namespace {
std::string part(Kind kind,std::string_view text,std::string_view scores={}) {
  if (kind==Kind::reasoning) return "{\"type\":\"reasoning_text\",\"text\":"+json_quote(text)+"}";
  return "{\"type\":\"output_text\",\"text\":"+json_quote(text)+",\"annotations\":[],\"logprobs\":["+std::string(scores)+"]}";
}
std::string identifier(const Block& block,const std::string& id,size_t index) {
  const auto prefix=block.kind==Kind::call?"fc_":block.kind==Kind::reasoning?"rs_":"msg_";
  return json_quote(prefix+id+"_"+std::to_string(index));
}
std::string item(const Block& block,const std::string& id,bool start,bool incomplete) {
  const std::string status=start?"in_progress":incomplete && block.kind!=Kind::call?"incomplete":"completed";
  std::string result="{\"id\":"+id+",\"status\":"+json_quote(status);
  if (block.kind==Kind::call)
    return result+",\"type\":\"function_call\",\"call_id\":"+json_quote(block.call_id)+",\"name\":"+json_quote(block.name)+
      ",\"arguments\":"+(start?"\"\"":json_quote(block.body))+"}";
  result+=block.kind==Kind::reasoning?",\"type\":\"reasoning\",\"summary\":[]":",\"type\":\"message\",\"role\":\"assistant\"";
  return result+",\"content\":["+(start?"":part(block.kind,block.body,block.scores))+"]}";
}
}

std::string Adapter::response(bool starting) const {
  const bool incomplete=finish_=="length";
  const auto status=starting?"in_progress":incomplete?"incomplete":"completed";
  std::string output;
  for (size_t i=0;i<blocks_.size();++i) {
    if (i) output+=',';
    output+=item(blocks_[i],identifier(blocks_[i],id_,i),false,incomplete && i+1==blocks_.size());
  }
  std::string usage="null";
  if (!starting) usage="{\"input_tokens\":"+std::to_string(input_)+",\"input_tokens_details\":{\"cached_tokens\":"+
      std::to_string(cached_)+"},\"output_tokens\":"+std::to_string(output_)+
      ",\"output_tokens_details\":{\"reasoning_tokens\":"+std::to_string(reasoning_)+"},\"total_tokens\":"+std::to_string(input_+output_)+"}";
  return "{\"object\":\"response\",\"id\":"+json_quote(id_)+",\"created_at\":"+std::to_string(created_)+
      ",\"model\":"+json_quote(model_)+",\"store\":false,\"error\":null,\"status\":"+json_quote(status)+
      ",\"incomplete_details\":"+(incomplete?"{\"reason\":\"max_output_tokens\"}":"null")+
      ",\"output\":["+output+"],\"usage\":"+usage+"}";
}

void Adapter::response_block(const Block& block,std::string_view delta,bool start,bool done,std::string_view scores) {
  const auto index=blocks_.size()-1;
  const auto id=identifier(block,id_,index);
  const auto position=",\"output_index\":"+std::to_string(index);
  const auto item_position=position+",\"item_id\":"+id;
  if (start) emit("response.output_item.added",position+",\"item\":"+item(block,id,true,false));
  if (block.kind==Kind::call) {
    if (done) emit("response.function_call_arguments.done",item_position+",\"name\":"+json_quote(block.name)+
        ",\"arguments\":"+json_quote(block.body));
    else emit("response.function_call_arguments.delta",item_position+",\"delta\":"+json_quote(delta));
  } else {
    const auto location=item_position+",\"content_index\":0";
    const std::string name=block.kind==Kind::reasoning?"response.reasoning_text":"response.output_text";
    const std::string details=block.kind==Kind::text?",\"logprobs\":["+(done?block.scores:std::string(scores))+"]":"";
    if (start) emit("response.content_part.added",location+",\"part\":"+part(block.kind,{}));
    if (done) {
      emit(name+".done",location+",\"text\":"+json_quote(block.body)+details);
      emit("response.content_part.done",location+",\"part\":"+part(block.kind,block.body,block.scores));
    } else emit(name+".delta",location+",\"delta\":"+json_quote(delta)+details);
  }
  if (done) emit("response.output_item.done",position+",\"item\":"+item(block,id,false,finish_=="length"));
}
}

namespace zero::serve::protocol {
bool CompactionReply::fail(int code,std::string_view reason) {
  Adapter errors(target_,false,false);
  return errors.error(code,reason);
}

bool CompactionReply::send(int code,std::string_view type,std::string_view data) {
  if (code!=200) return target_.send(code,type,data);
  simdjson::dom::parser parser;
  Element root,choice;
  uint64_t created=0,input=0,output=0;
  if (parser.parse(data.data(),data.size()).get(root) || root["choices"].at(0).get(choice) ||
      root["created"].get(created) || root["usage"]["prompt_tokens"].get(input) ||
      root["usage"]["completion_tokens"].get(output))
    return fail(500,"invalid chat reply");
  // Tool calls are not summaries: only the text counts, so a call-only reply fails.
  Element message;
  if (choice["message"].get(message)) return fail(500,"invalid chat reply");
  const auto summary=text(message,"content");
  if (summary.empty()) return fail(500,"the model produced no summary text");
  uint64_t cached=0,reasoning=0;
  if (root["usage"]["prompt_tokens_details"]["cached_tokens"].get(cached)) cached=0;
  if (root["usage"]["completion_tokens_details"]["reasoning_tokens"].get(reasoning)) reasoning=0;
  const auto id=std::string(text(root,"id"));
  const auto item="{\"type\":\"compaction\",\"id\":"+json_quote("cmp_"+id)+",\"encrypted_content\":"+json_quote(summary)+"}";
  const auto usage="{\"input_tokens\":"+std::to_string(input)+",\"input_tokens_details\":{\"cached_tokens\":"+
      std::to_string(cached)+"},\"output_tokens\":"+std::to_string(output)+",\"output_tokens_details\":{\"reasoning_tokens\":"+
      std::to_string(reasoning)+"},\"total_tokens\":"+std::to_string(input+output)+"}";
  const auto reply=[&](std::string_view object,std::string_view status,const std::string& items,const std::string& used) {
    return "{\"id\":"+json_quote("resp_"+id)+",\"object\":"+json_quote(object)+",\"created_at\":"+std::to_string(created)+
        (status.empty()?std::string():",\"status\":"+json_quote(status))+",\"output\":["+items+"],\"usage\":"+used+"}";
  };
  if (!triggered_) return target_.send(200,"application/json",reply("response.compaction",{},item,usage));
  if (!*triggered_) return target_.send(200,"application/json",reply("response","completed",item,usage));
  if (!target_.begin_stream()) return false;
  uint64_t sequence=0;
  const auto emit=[&](std::string_view name,const std::string& fields) {
    return target_.named_event(name,"{\"type\":"+json_quote(name)+fields+",\"sequence_number\":"+std::to_string(sequence++)+"}");
  };
  const bool delivered=emit("response.created",",\"response\":"+reply("response","in_progress",{},"null")) &&
      emit("response.output_item.added",",\"output_index\":0,\"item\":"+item) &&
      emit("response.output_item.done",",\"output_index\":0,\"item\":"+item) &&
      emit("response.completed",",\"response\":"+reply("response","completed",item,usage));
  target_.end_stream();
  return delivered;
}
}

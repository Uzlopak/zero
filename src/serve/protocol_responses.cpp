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

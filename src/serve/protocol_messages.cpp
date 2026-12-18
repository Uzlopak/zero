#include "serve/protocol_output.hpp"

namespace zero::serve::protocol {
namespace {
std::string part(const Block& block,bool start) {
  if (block.kind==Kind::call)
    return "{\"type\":\"tool_use\",\"id\":"+json_quote(block.call_id)+",\"name\":"+json_quote(block.name)+
        ",\"input\":"+(start?"{}":block.body)+"}";
  const auto value=start?"\"\"":json_quote(block.body);
  if (block.kind==Kind::reasoning)
    return "{\"type\":\"thinking\",\"thinking\":"+value+",\"signature\":\"\"}";
  return "{\"type\":\"text\",\"text\":"+value+"}";
}
std::string stop_fields(const std::string& finish,const std::string& stop) {
  const auto reason=finish=="length"?"max_tokens":finish=="tool_calls"?"tool_use":!stop.empty()?"stop_sequence":"end_turn";
  return "\"stop_reason\":"+json_quote(reason)+",\"stop_sequence\":"+(stop.empty()?"null":json_quote(stop));
}
}

std::string Adapter::message(bool starting) const {
  std::string content;
  for (const auto& block:blocks_) {
    if (!content.empty()) content+=',';
    content+=part(block,false);
  }
  return "{\"id\":"+json_quote(id_)+",\"type\":\"message\",\"role\":\"assistant\",\"model\":"+json_quote(model_)+
      ",\"content\":["+content+"],"+(starting?"\"stop_reason\":null,\"stop_sequence\":null":stop_fields(finish_,stop_))+
      ",\"usage\":{\"input_tokens\":"+std::to_string(input_)+",\"output_tokens\":"+std::to_string(output_)+"}}";
}

void Adapter::message_block(const Block& block,std::string_view delta,bool start,bool done) {
  const auto index=",\"index\":"+std::to_string(blocks_.size()-1);
  if (done) {
    emit("content_block_stop",index);
    return;
  }
  if (start) emit("content_block_start",index+",\"content_block\":"+part(block,true));
  const auto field=block.kind==Kind::call?"\"type\":\"input_json_delta\",\"partial_json\":":
      block.kind==Kind::reasoning?"\"type\":\"thinking_delta\",\"thinking\":":"\"type\":\"text_delta\",\"text\":";
  emit("content_block_delta",index+",\"delta\":{"+field+json_quote(delta)+"}");
}

void Adapter::message_finish() {
  emit("message_delta",",\"delta\":{"+stop_fields(finish_,stop_)+"},\"usage\":{\"output_tokens\":"+std::to_string(output_)+"}");
  emit("message_stop",{});
}
}

#pragma once
#include "serve/protocol.hpp"
#include "serve/json.hpp"

namespace zero::serve::protocol {
enum class Kind { text, reasoning, call };
struct Block {
  Kind kind;
  std::string body,name,call_id,scores;
};

class Adapter final : public Responder {
 public:
  Adapter(Responder& target, bool messages, bool counting)
      : target_(target),messages_(messages),counting_(counting) {}
  bool send(int,std::string_view,std::string_view) override;
  bool begin_stream() override { streaming_=true; return target_.begin_stream(); }
  bool event(std::string_view data) override;
  void end_stream() override { target_.end_stream(); }
  bool alive() override { return connected_ && target_.alive(); }
  void prompt_tokens(uint32_t count) override { input_=count; }
  void stop_sequence(std::string_view stop) override { stop_=stop; }
  bool error(int code,std::string_view reason,std::string_view detail={});
 private:
  bool consume(std::string_view);
  void emit(std::string_view type,std::string fields);
  void add(Kind kind,std::string_view body,std::string_view name={},std::string_view call_id={},std::string_view scores={});
  void close_block();
  [[nodiscard]] std::string response(bool starting) const;
  void response_block(const Block&,std::string_view delta, bool start,bool done,std::string_view scores={});
  [[nodiscard]] std::string message(bool starting) const;
  void message_block(const Block&,std::string_view delta,bool start,bool done);
  void message_finish();

  Responder& target_;
  const bool messages_,counting_;
  bool connected_=true,streaming_=false,started_=false,open_=false,failed_=false;
  uint64_t input_=0,cached_=0,reasoning_=0,output_=0,created_=0,sequence_=0;
  std::string id_,model_,finish_,stop_;
  std::vector<Block> blocks_;
};
}

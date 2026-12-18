#include "serve/slot_control.hpp"
#include "serve/api.hpp"
#include "serve/json.hpp"

#include <cerrno>
#include <chrono>
#include <format>
#include <simdjson.h>

namespace zero::serve {
namespace {
struct Response { int status; std::string body; };

Response reject(int code,std::string_view message) {
  return {code,std::format(R"({{"error":{{"message":{},"type":"{}"}}}})",json_quote(message),
                           code<500?"invalid_request_error":"server_error")};
}

Response failed(const Error& error) {
  if (error.code==ErrorCode::unsupported) return reject(501,"model does not support slot files");
  if (error.code==ErrorCode::validation) return reject(409,"slot has no usable sequence");
  if (error.code==ErrorCode::invalid_argument) return reject(400,"invalid slot file");
  if (error.native_code==ENOENT) return reject(404,"slot file does not exist");
  if (error.native_code==EEXIST) return reject(409,"slot file already exists");
  if (error.native_code==ELOOP) return reject(400,"slot file must not be a symbolic link");
  return reject(500,"slot operation failed");
}

Response apply(SequenceSlots& slots,const SlotDirectory& directory,const HttpCall& call) {
  constexpr std::string_view prefix="/slots/",query="?action=";
  const std::string_view path=call.path;
  const size_t split=path.find(query);
  if (!path.starts_with(prefix) || split==path.npos) return reject(400,"expected /slots/ID?action=save|restore|erase");
  const auto parsed=parse_number<size_t>(path.substr(prefix.size(),split-prefix.size()),"slot ID");
  if (!parsed) return reject(400,"invalid slot ID");
  const size_t id=*parsed;
  if (id>=slots.size()) return reject(404,"unknown slot");
  const auto action=path.substr(split+query.size());
  const bool erase=action=="erase";
  if (!erase && action!="save" && action!="restore") return reject(400,"invalid slot action");
  std::string filename;
  if (!erase || !call.body.empty()) {
    simdjson::dom::parser parser;
    simdjson::dom::object body;
    if (parser.parse(call.body).get(body) || body.size()!=size_t(!erase))
      return reject(400,erase?"erase takes an empty object":"expected only filename");
    if (!erase) {
      std::string_view name;
      if (body["filename"].get(name) || !SlotDirectory::valid(name)) return reject(400,"invalid slot filename");
      filename=name;
    }
  }

  auto lease=slots.control(id);
  if (!lease) return reject(409,"slot is busy");
  auto& session=lease->session();
  if (erase) {
    const auto erased=session.erase_slot();
    if (!erased) return failed(erased.error());
    lease->clear_progress();
    return {200,std::format(R"({{"id_slot":{},"n_erased":{}}})",id,*erased)};
  }

  using Clock=std::chrono::steady_clock;
  const auto start=Clock::now();
  const auto elapsed=[&] { return std::chrono::duration<double,std::milli>(Clock::now()-start).count(); };
  if (action=="save") {
    const auto saved=directory.save(filename,session);
    if (!saved) return failed(saved.error());
    return {200,std::format(R"({{"id_slot":{},"filename":{},"n_saved":{},"n_written":{},"timings":{{"save_ms":{:.3f}}}}})",
                            id,json_quote(filename),saved->tokens,saved->bytes,elapsed())};
  }
  auto file=directory.read(filename,session.context());
  if (!file) return failed(file.error());
  const uint64_t indexed=(*file)->indexed_bytes();
  session.restore_slot(std::move(*file));
  return {200,std::format(R"({{"id_slot":{},"filename":{},"pending":true,"n_restored":0,"n_read":{},)"
                          R"("timings":{{"restore_ms":{:.3f}}}}})",id,json_quote(filename),indexed,elapsed())};
}
}

void slot_control(SequenceSlots& slots,const SlotDirectory& directory,const HttpCall& call,Responder& out) {
  // Release the sequence before a potentially blocking network write.
  const auto response=apply(slots,directory,call);
  out.send(response.status,"application/json",response.body);
}
}

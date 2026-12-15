#include "text/jinja.hpp"
#include "text/jinja_arguments.hpp"
#include "text/jinja_input.hpp"

#include <bit>
#include <map>
#include <simdjson.h>

namespace zero {
namespace {
using Element = simdjson::dom::element;
using Type = simdjson::dom::element_type;
[[nodiscard]] Status flatten(Element value, std::vector<JinjaNode>& nodes, unsigned depth, bool text = true,
                             bool json_tools = false) {
  if (depth > 128) return failure("chat request exceeds 128 nesting levels");
  const auto type = value.type();
  JinjaNode node{static_cast<uint8_t>(type)};
  switch (type) {
    case Type::ARRAY: {
      const auto items = value.get_array().value_unsafe();
      node.number = items.size();
      nodes.push_back(node);
      for (auto item : items) ZERO_CHECK(flatten(item, nodes, depth + 1, true, json_tools));
      return {};
    }
    case Type::OBJECT: {
      const auto fields = value.get_object().value_unsafe();
      node.number = fields.size();
      const auto root_index = nodes.size();
      nodes.push_back(node);
      std::string_view role;
      const bool hide_calls=json_tools&&depth==2&&!value["role"].get(role)&&role=="assistant";
      std::set<std::string_view> keys;
      for (auto [key, item] : fields) {
        if (!keys.emplace(key).second) return failure("duplicate JSON field in chat request");
        // Call/result IDs are validated before flattening. Only the rendered
        // assistant metadata is hidden; its JSON envelope lives in content.
        if ((depth == 0 && (key == "return_assistant_tokens_mask" || key == "__zero_constrained_tools")) ||
            (hide_calls && key == "tool_calls")) {
          --nodes[root_index].number;
          continue;
        }
        nodes.push_back({'"', 0, key.data(), key.size()});
        ZERO_CHECK(flatten(item, nodes, depth + 1, key != "role", json_tools));
      }
      return {};
    }
    case Type::STRING: {
      const auto s = value.get_string().value_unsafe();
      node.number = text;
      node.text = s.data();
      node.size = s.size();
      break;
    }
    case Type::INT64: node.number = static_cast<uint64_t>(value.get_int64().value_unsafe()); break;
    case Type::UINT64: node.number = value.get_uint64().value_unsafe(); break;
    case Type::DOUBLE: node.number = std::bit_cast<uint64_t>(value.get_double().value_unsafe()); break;
    case Type::BOOL: node.number = value.get_bool().value_unsafe(); break;
    case Type::NULL_VALUE: break;
    default: return failure("unsupported JSON value in chat request");
  }
  nodes.push_back(node);
  return {};
}

[[nodiscard]] Status validate(Element root, ChatRequest& request) {
  simdjson::dom::array messages, tools;
  if (root["messages"].get(messages) || !messages.size())
    return failure("chat request needs a nonempty messages array");
  Element defs;
  if (!root["tools"].get(defs) && !defs.is_null()) {
    if (defs.get(tools)) return failure("tools must be an array");
    for (auto tool : tools) {
      Element fn;
      if (const auto err = tool["function"].get(fn)) {
        if (err != simdjson::NO_SUCH_FIELD) return failure("invalid tool declaration");
        fn = tool;
      }
      std::string_view name;
      if (fn["name"].get(name) || name.empty() || !request.tool_names.emplace(name).second)
        return failure("tool declarations require unique nonempty function names");
      std::string_view type;
      if (const auto err = tool["type"].get(type); err != simdjson::NO_SUCH_FIELD &&
          (err || type != "function")) return failure("only function tools are supported");
      Element schema;
      if (!fn["parameters"].get(schema) && !schema.is_object())
        return failure("function parameters must be a schema object");
    }
  }
  std::map<std::string_view, std::string_view> prior;
  for (auto msg : messages) {
    std::string_view role;
    if (msg["role"].get(role)) return failure("each chat message needs a role");
    Element content;
    if (msg["content"].get(content) || content.is_null()) {
      if (role != "assistant") return failure("message content is missing");
    } else if (content.is_array()) {
      for (auto part : content.get_array().value_unsafe()) {
        if (part.is_string()) continue;
        std::string_view type, text;
        const auto err = part["type"].get(type);
        if ((err != simdjson::NO_SUCH_FIELD && (err || (type != "text" && type != "input_text"))) ||
            part["text"].get(text)) return failure("chat requests support text content parts");
      }
    } else if (!content.is_string()) return failure("message content must be text or text parts");
    Element calls;
    if (role == "assistant" && !msg["tool_calls"].get(calls) && !calls.is_null()) {
      simdjson::dom::array list;
      if (calls.get(list)) return failure("tool_calls must be an array");
      for (auto call : list) {
        std::string_view name, id;
        if (call["function"]["name"].get(name) || name.empty()) return failure("missing tool-call name");
        Element args;
        if (!call["function"]["arguments"].get(args) && !args.is_object())
          return failure("tool-call arguments must be a JSON object");
        if (auto err = call["id"].get(id); err != simdjson::NO_SUCH_FIELD) {
          if (err || id.empty() || !prior.emplace(id, name).second)
            return failure("tool-call IDs must be unique nonempty strings");
          request.call_ids.emplace(id);
        }
      }
    }
    if (role == "tool") {
      std::string_view id, name;
      const auto id_err = msg["tool_call_id"].get(id);
      const auto name_err = msg["name"].get(name);
      if (id_err == simdjson::NO_SUCH_FIELD && !name_err && !name.empty()) continue;
      const auto found = prior.find(id);
      if (id_err || found == prior.end() || (name_err != simdjson::NO_SUCH_FIELD &&
          (name_err || name != found->second))) return failure("unmatched tool result");
    }
  }
  return {};
}
}

Status validate_jinja_arguments(simdjson::dom::element arguments) {
  // request -> messages -> message -> tool_calls -> call -> function -> arguments
  std::vector<JinjaNode> nodes;
  return flatten(arguments, nodes, 6);
}

Result<ChatRequest> JinjaTemplate::encode_request(const Tokenizer& tokenizer, std::string_view json,
    Result<const JinjaTemplate*> selected, const Result<JinjaTemplate>* tool_template) {
  simdjson::dom::parser parser;
  Element root;
  if (const auto err = parser.parse(json.data(), json.size()).get(root))
    return failure(std::string("invalid chat request JSON: ") + simdjson::error_message(err));
  ChatRequest request;
  ZERO_CHECK(validate(root, request));
  bool json_tools=false;
  Element hint;
  if(!root["__zero_constrained_tools"].get(hint) && hint.get(json_tools))
    return failure("constrained tool rendering marker must be a boolean");
  std::vector<JinjaNode> nodes;
  ZERO_CHECK(flatten(root, nodes, 0, true, json_tools));
  for (auto key : {"add_generation_prompt", "return_assistant_tokens_mask"}) {
    bool enabled{};
    const auto err = root[key].get(enabled);
    if (err == simdjson::NO_SUCH_FIELD) continue;
    if (err) return failure(std::string(key) + " must be a boolean");
    if (std::string_view(key) == "return_assistant_tokens_mask" && enabled) request.assistant_masks.emplace();
  }
  Element reserved;
  if (!root["__zero_generation"].get(reserved)) return failure("reserved Jinja helper name");
  Element list;
  if (tool_template && !root["tools"].get(list) && !list.is_null()) {
    if (!*tool_template) return std::unexpected(tool_template->error());
    selected = &**tool_template;
  }
  if (!selected) return std::unexpected(selected.error());
  ZERO_CHECK(render_jinja_input((*selected)->env_.get(), tokenizer, nodes, request));
  return request;
}
}

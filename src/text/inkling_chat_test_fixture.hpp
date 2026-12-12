#pragma once
#include "format/gguf.hpp"

#include <initializer_list>

namespace zero::inkling_chat_test {
enum Id : int32_t { user = 256, model, system, text, thinking, end, stop, alternate_eot, tool_role, invoke };
inline constexpr std::string_view inkling_template = R"jinja(
{%- set role_token = {"user": "<|message_user|>", "assistant": "<|message_model|>", "system": "<|message_system|>", "tool": "<|message_tool|>"} -%}
{%- macro emit_thinking_effort() -%}
  {%- set num = reasoning_effort | float -%}
  {{- "<|message_system|><|content_text|>Thinking effort level: " -}}
  {%- if num == 0.0 -%}0{%- else -%}{{ num }}{%- endif -%}
  {{- "<|end_message|>" -}}
{%- endmacro -%}
{%- set state = namespace(emitted=false) -%}
{%- for message in messages -%}
  {%- if not state.emitted and message.role != "system" -%}
    {{- emit_thinking_effort() -}}
    {%- set state.emitted = true -%}
  {%- endif -%}
  {%- set rtok = role_token[message.role] -%}
  {{- rtok ~ "<|content_text|>" ~ message.content ~ "<|end_message|>" -}}
  {%- if message.role == "assistant" -%}{{- "<|content_model_end_sampling|>" -}}{%- endif -%}
{%- endfor -%}
)jinja";

GgufFile fixture(bool named = false, std::string_view source = inkling_template,
                 std::string_view architecture = "inkling2_loop",
                 std::initializer_list<std::string_view> other_sources = {}, std::string_view tool_template = {});
void test_jinja_regressions();
}

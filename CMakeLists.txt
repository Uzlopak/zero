cmake_minimum_required(VERSION 3.20)
project(zero LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>
                    $<$<COMPILE_LANGUAGE:CXX>:-Werror=unused-result>)
include(cmake/Sanitizers.cmake)
include(cmake/NativeCpu.cmake)
add_custom_target(no_exceptions_policy ALL
  COMMAND ${CMAKE_COMMAND} -DSOURCE_ROOT=${CMAKE_CURRENT_SOURCE_DIR}
    -P ${CMAKE_CURRENT_SOURCE_DIR}/cmake/NoExceptions.cmake
  COMMENT "Checking engine no-exceptions policy")
find_package(Threads REQUIRED)
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/src)
# simdjson's single-header release, pinned by hash. Set ZERO_SIMDJSON_DIR to a
# directory holding both files to configure without network access.
set(ZERO_SIMDJSON_VERSION 5.3.0)
set(ZERO_SIMDJSON_DIR ${CMAKE_BINARY_DIR}/third_party/simdjson-${ZERO_SIMDJSON_VERSION}
    CACHE PATH "Directory with simdjson.h and simdjson.cpp")
set(simdjson_simdjson.h_sha256 d2a524c7614cb841b7d4d64576990c7adebc7075fa2ca46b7da2e3390e32f48d)
set(simdjson_simdjson.cpp_sha256 dc1fbb68da44d1886e2c44451650f2082e7afca2f504f1bdffbef3d0634c71bf)
foreach(file IN ITEMS simdjson.h simdjson.cpp)
  if(NOT EXISTS ${ZERO_SIMDJSON_DIR}/${file})
    file(DOWNLOAD
      https://github.com/simdjson/simdjson/releases/download/v${ZERO_SIMDJSON_VERSION}/${file}
      ${ZERO_SIMDJSON_DIR}/${file}.part STATUS status TLS_VERIFY ON)
    list(GET status 0 code)
    if(NOT code EQUAL 0)
      message(FATAL_ERROR "Downloading ${file} failed: ${status}. Set ZERO_SIMDJSON_DIR.")
    endif()
    file(RENAME ${ZERO_SIMDJSON_DIR}/${file}.part ${ZERO_SIMDJSON_DIR}/${file})
  endif()
  file(SHA256 ${ZERO_SIMDJSON_DIR}/${file} actual)
  if(NOT actual STREQUAL simdjson_${file}_sha256)
    message(FATAL_ERROR "${ZERO_SIMDJSON_DIR}/${file} does not match the pinned simdjson hash")
  endif()
endforeach()
add_library(simdjson STATIC ${ZERO_SIMDJSON_DIR}/simdjson.cpp)
target_include_directories(simdjson SYSTEM PUBLIC ${ZERO_SIMDJSON_DIR})
include(cmake/JinjaTemplate.cmake)
# Project compiler options start after the vendored simdjson target.
# GCC emits per-function .su reports and warns above 32 KiB of stack.
set(zero_duplicated_branches -Wduplicated-branches)
if(ZERO_ENABLE_SANITIZERS)
  # GCC PR82952: comparing UBSan expression trees can stall this warning.
  # Regular builds retain it for every project source.
  set(zero_duplicated_branches -Wno-duplicated-branches)
endif()
add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-Wall>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wextra>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wundef>
                    $<$<COMPILE_LANGUAGE:CXX>:-fno-common>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wshadow>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wconversion>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wsign-conversion>
                    $<$<COMPILE_LANGUAGE:CXX>:-Wnull-dereference>
                    $<$<COMPILE_LANG_AND_ID:CXX,GNU>:-Wduplicated-cond>
                    $<$<COMPILE_LANG_AND_ID:CXX,GNU>:${zero_duplicated_branches}>
                    $<$<COMPILE_LANG_AND_ID:CXX,GNU>:-fstack-usage>
                    $<$<COMPILE_LANG_AND_ID:CXX,GNU>:-Wstack-usage=32768>)
add_library(zero_core src/format/q4k_codec.cpp src/format/nvfp4_codec.cpp src/format/gguf.cpp)
add_dependencies(zero_core no_exceptions_policy)
add_custom_target(source_identity
  COMMAND ${CMAKE_COMMAND} -DSOURCE_ROOT=${CMAKE_SOURCE_DIR}
    -DDESTINATION=${CMAKE_BINARY_DIR}/source_identity.hpp -P ${CMAKE_SOURCE_DIR}/cmake/SourceIdentity.cmake
  BYPRODUCTS ${CMAKE_BINARY_DIR}/source_identity.hpp)
add_dependencies(zero_core source_identity)
target_include_directories(zero_core PRIVATE ${CMAKE_BINARY_DIR})
target_sources(zero_core PRIVATE
  src/format/gguf_pages.cpp src/core/loading_progress.cpp src/core/terminal.cpp src/core/file_read.cpp src/format/gguf_read.cpp
  src/core/startup_trace.cpp src/text/tokenizer.cpp src/text/tokenizer_pretokenize.cpp src/text/jinja_template.cpp src/text/jinja_template_time.cpp
  src/text/jinja_template_request.cpp src/text/jinja_template_tokens.cpp src/text/jinja_template_input.cpp
  src/format/safetensors.cpp src/format/q8_codec.cpp src/core/kv_cache_type.cpp src/cli/cli.cpp src/cli/chat_options.cpp src/cli/model_sampler.cpp
  src/bench/inference_bench.cpp src/bench/inference_bench_options.cpp src/bench/inference_bench_report.cpp src/bench/inference_bench_model_info.cpp src/bench/inference_bench_tokens.cpp src/cli/model_chat_loop.cpp
  src/qwen4/model/qwen4_config.cpp src/qwen4/model/qwen4_tensors.cpp src/qwen4/model/qwen4_engram.cpp src/qwen4/model/qwen4_ple_hash.cpp)
target_link_libraries(zero_core PRIVATE simdjson Threads::Threads zero_jinja ${CMAKE_DL_LIBS})
target_compile_definitions(zero_core PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
enable_testing()

# Qwen3.5 CPU reference: independent of zero_core.
add_library(qwen35_reference STATIC src/reference/qwen35_ops.cpp src/reference/qwen35_config.cpp src/reference/qwen35_reference.cpp src/reference/qwen35_screen.cpp src/format/q8_codec.cpp src/format/gguf.cpp src/format/gguf_read.cpp src/format/gguf_pages.cpp src/core/startup_trace.cpp)
target_include_directories(qwen35_reference PUBLIC src)
target_link_libraries(qwen35_reference PUBLIC Threads::Threads)
add_dependencies(qwen35_reference no_exceptions_policy)
add_executable(qwen35_reference_test src/reference/qwen35_reference_test.cpp)
target_link_libraries(qwen35_reference_test PRIVATE qwen35_reference)
add_test(NAME qwen35_reference COMMAND qwen35_reference_test)
add_executable(qwen35_screen_test src/reference/qwen35_screen_test.cpp)
target_link_libraries(qwen35_screen_test PRIVATE qwen35_reference)
add_test(NAME qwen35_screen COMMAND qwen35_screen_test)
add_executable(zero src/main.cpp)
add_executable(qwen35_tokenizer_test src/text/qwen35_tokenizer_test.cpp)
target_link_libraries(qwen35_tokenizer_test PRIVATE zero_core)
add_test(NAME qwen35_tokenizer COMMAND qwen35_tokenizer_test)
add_executable(qwen35_config_test src/reference/qwen35_config_test.cpp)
target_link_libraries(qwen35_config_test PRIVATE qwen35_reference)
add_test(NAME qwen35_config COMMAND qwen35_config_test)

# OpenAI-compatible server. The core and HTTP layer are testable without a device.
include(cmake/Civetweb.cmake)
add_library(zero_serve STATIC src/serve/serve_json.cpp src/serve/serve_request.cpp src/serve/serve_reply.cpp
  src/serve/serve_reply_channels.cpp src/serve/serve_generate.cpp src/serve/serve_metrics.cpp src/serve/serve_device.cpp src/serve/serve_api.cpp src/serve/serve_fake.cpp src/serve/serve_http.cpp)
target_link_libraries(zero_serve PUBLIC zero_core civetweb PRIVATE simdjson)
add_executable(serve_test src/serve/serve_test.cpp src/text/inkling_chat_test_fixture.cpp)
target_link_libraries(serve_test PRIVATE zero_serve simdjson)
add_test(NAME serve COMMAND serve_test)
add_executable(serve_http_test src/serve/serve_http_test.cpp)
target_link_libraries(serve_http_test PRIVATE zero_serve)
add_test(NAME serve_http COMMAND serve_http_test)
add_executable(serve_runner_model_test src/serve/serve_runner_model_test.cpp)
target_link_libraries(serve_runner_model_test PRIVATE zero_serve)
add_test(NAME serve_runner_model COMMAND serve_runner_model_test)

# GCC reports a false null dereference inside simdjson's inlined array access.
set_source_files_properties(src/serve/serve_test.cpp
  PROPERTIES COMPILE_OPTIONS -Wno-null-dereference)

# Level Zero backend. Kernels are Xe assembly kept in shaders/<group>/<name>/ (an `ocloc disasm`
# dump whose .text.<name>.asm is hand-commented) and assembled to build/ze/<name>.bin;
# no SPIR-V and no GPU compiler are involved at run time.
find_library(ZERO_ZE_LOADER ze_loader REQUIRED)
find_program(ZERO_OCLOC ocloc REQUIRED)
set(ZERO_ZE_DEVICE arl-h CACHE STRING "ocloc device name of the Level Zero target (Arc 140T)")
# Level Zero descriptors are initialised by sType.
set_property(SOURCE src/ze/ze_context.cpp src/ze/ze_buffer.cpp src/ze/ze_module.cpp src/ze/ze_batch.cpp
  APPEND PROPERTY COMPILE_OPTIONS -Wno-missing-field-initializers)
add_library(zero_ze src/ze/ze_kernels.cpp src/ze/ze_context.cpp src/ze/ze_buffer.cpp src/ze/ze_arena.cpp src/ze/ze_module.cpp src/ze/ze_batch.cpp)
target_link_libraries(zero_ze PUBLIC ${ZERO_ZE_LOADER})
add_dependencies(zero_ze no_exceptions_policy)
function(zero_ze_kernel name)
  # The kernel's directory is shaders/<group>/<name> or shaders/qwen4/<family>/<name>; names are unique.
  file(GLOB source LIST_DIRECTORIES true ${CMAKE_CURRENT_SOURCE_DIR}/shaders/*/${name} ${CMAKE_CURRENT_SOURCE_DIR}/shaders/*/*/${name})
  list(LENGTH source matches)
  if(NOT matches EQUAL 1)
    message(FATAL_ERROR "kernel ${name}: expected one kernel directory named ${name} under shaders/, found ${matches}")
  endif()
  set(work ${CMAKE_CURRENT_BINARY_DIR}/ze/${name})
  set(binary ${CMAKE_CURRENT_BINARY_DIR}/ze/${name}.bin)
  file(GLOB parts CONFIGURE_DEPENDS LIST_DIRECTORIES false ${source}/* ${source}/.*)
  add_custom_command(OUTPUT ${binary}
    COMMAND ${CMAKE_COMMAND} -E remove_directory ${work}
    COMMAND ${CMAKE_COMMAND} -E copy_directory ${source} ${work}
    COMMAND ${ZERO_OCLOC} asm -file ${name}.bin -dump ${work} -device ${ZERO_ZE_DEVICE}
    COMMAND ${CMAKE_COMMAND} -E copy ${work}/${name}.bin ${binary}
    DEPENDS ${parts} VERBATIM)
  add_custom_target(ze_kernel_${name} ALL DEPENDS ${binary})
  add_test(NAME ze_asm_${name} COMMAND ${CMAKE_SOURCE_DIR}/scripts/check_ze_asm.sh
    ${source} ${ZERO_OCLOC} ${ZERO_ZE_DEVICE} ${CMAKE_BINARY_DIR}/ze_check)
endfunction()
zero_ze_kernel(add)
add_executable(ze_context_test src/ze/ze_context_test.cpp)
target_link_libraries(ze_context_test PRIVATE zero_ze)
add_test(NAME ze_context COMMAND ze_context_test)
add_executable(ze_arena_test src/ze/ze_arena_test.cpp)
target_link_libraries(ze_arena_test PRIVATE zero_ze)
add_test(NAME ze_arena COMMAND ze_arena_test)
add_executable(ze_batch_test src/ze/ze_batch_test.cpp)
target_link_libraries(ze_batch_test PRIVATE zero_ze)
add_dependencies(ze_batch_test ze_kernel_add)
add_test(NAME ze_batch COMMAND ze_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_context ze_arena ze_batch PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(swiglu)
zero_ze_kernel(q8_pack)
zero_ze_kernel(conv)
zero_ze_kernel(conv_commit)
zero_ze_kernel(gdn_out)
zero_ze_kernel(attn_merge)
zero_ze_kernel(attn_prep)
zero_ze_kernel(gdn)
zero_ze_kernel(q8_xmx)
zero_ze_kernel(dense_proj_q8)
zero_ze_kernel(embedding)
zero_ze_kernel(greedy)
add_executable(ze_qwen4_fit src/ze/ze_qwen4_fit.cpp)
target_link_libraries(ze_qwen4_fit PRIVATE zero_core zero_ze)
zero_ze_kernel(read_bw)
add_executable(ze_bandwidth src/ze/ze_bandwidth.cpp)
target_link_libraries(ze_bandwidth PRIVATE zero_core zero_ze)
add_dependencies(ze_bandwidth ze_kernel_read_bw)
add_executable(ze_proj_bench src/ze/ze_proj_bench.cpp)
target_link_libraries(ze_proj_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_proj_bench ze_kernel_dense_proj_q8)
add_executable(ze_screen_bench src/ze/ze_screen_bench.cpp)
target_link_libraries(ze_screen_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_screen_bench ze_kernel_screen)
zero_ze_kernel(sample)
zero_ze_kernel(screen)
# The zero CLI runs Qwen3.5 on Level Zero by default; the kernels are assembled next to it in build/ze.
target_link_libraries(zero PRIVATE zero_ze)
add_dependencies(zero ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_conv ze_kernel_gdn ze_kernel_gdn_out ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_q8_xmx ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_conv_commit ze_kernel_screen)
add_dependencies(zero ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_conv ze_kernel_gdn ze_kernel_gdn_out ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_q8_xmx ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_conv_commit ze_kernel_screen)

# Qwen4: configuration, tensor check and the on-disk engram table.

target_sources(zero PRIVATE src/qwen4/cli/qwen4_cli.cpp src/qwen4/cli/qwen4_cli_options.cpp src/cli/chat_session.cpp)
add_executable(qwen4_config_test src/qwen4/model/qwen4_config_test.cpp)
target_link_libraries(qwen4_config_test PRIVATE zero_core)
add_test(NAME qwen4_config COMMAND qwen4_config_test)
add_executable(qwen4_draft_rule_test src/qwen4/speculation/qwen4_draft_rule_test.cpp src/qwen4/speculation/qwen4_draft_rule.cpp)
add_test(NAME qwen4_draft_rule COMMAND qwen4_draft_rule_test)
# DFlash 2 drafter (Qwen4): CPU reference, independent of the GPU path.
add_library(zero_dflash2 STATIC src/dflash2/dflash2_conv.cpp src/dflash2/dflash2_selector.cpp src/dflash2/dflash2_model.cpp src/dflash2/dflash2_config.cpp
  src/dflash2/dflash2_reference.cpp src/dflash2/dflash2_reference_forward.cpp src/dflash2/dflash2_width.cpp)
target_link_libraries(zero_dflash2 PUBLIC zero_core PRIVATE simdjson)
foreach(name dflash2_conv dflash2_selector dflash2_model dflash2_reference dflash2_width)
  add_executable(${name}_test src/dflash2/${name}_test.cpp)
  target_link_libraries(${name}_test PRIVATE zero_dflash2)
  add_test(NAME ${name} COMMAND ${name}_test)
endforeach()
add_executable(qwen4_engram_test src/qwen4/model/qwen4_engram_test.cpp)
target_link_libraries(qwen4_engram_test PRIVATE zero_core)
add_test(NAME qwen4_engram COMMAND qwen4_engram_test)

# llama.cpp option names for `zero` and `zero serve`.

add_executable(cli_test src/cli/cli_test.cpp)
target_link_libraries(cli_test PRIVATE zero_core)
add_test(NAME cli COMMAND cli_test)
add_executable(kv_cache_type_test src/core/kv_cache_type_test.cpp)
target_link_libraries(kv_cache_type_test PRIVATE zero_core)
add_test(NAME kv_cache_type COMMAND kv_cache_type_test)

# `zero serve` and `zero bench`.
target_sources(zero PRIVATE src/serve/serve_cli.cpp src/serve/serve_backend.cpp src/serve/serve_backend_chatml.cpp src/serve/serve_backend_qwen4.cpp src/bench/inference_bench_cli.cpp
  src/bench/inference_bench_qwen4.cpp)
target_link_libraries(zero PRIVATE zero_serve zero_ze)
target_include_directories(zero PRIVATE ${CMAKE_BINARY_DIR})
target_compile_definitions(zero PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
add_dependencies(zero source_identity)

# Qwen4 CPU reference.
add_library(qwen4_reference STATIC src/qwen4/reference/qwen4_decode.cpp src/qwen4/reference/qwen4_ops.cpp src/qwen4/reference/qwen4_reference.cpp
  src/qwen4/reference/qwen4_reference_layers.cpp src/qwen4/reference/qwen4_reference_draft.cpp src/qwen4/reference/qwen4_reference_qsa.cpp src/qwen4/reference/qwen4_qsa.cpp
  src/qwen4/reference/qwen4_kv_nvfp4.cpp)
target_include_directories(qwen4_reference PUBLIC src)
target_link_libraries(qwen4_reference PUBLIC qwen35_reference zero_core)
add_dependencies(qwen4_reference no_exceptions_policy)
add_executable(qwen4_decode_test src/qwen4/reference/qwen4_decode_test.cpp)
target_link_libraries(qwen4_decode_test PRIVATE qwen4_reference)
add_test(NAME qwen4_decode COMMAND qwen4_decode_test)
add_executable(qwen4_ops_test src/qwen4/reference/qwen4_ops_test.cpp)
target_link_libraries(qwen4_ops_test PRIVATE qwen4_reference)
add_test(NAME qwen4_ops COMMAND qwen4_ops_test)
add_executable(qwen4_qsa_test src/qwen4/reference/qwen4_qsa_test.cpp)
target_link_libraries(qwen4_qsa_test PRIVATE qwen4_reference)
add_test(NAME qwen4_qsa COMMAND qwen4_qsa_test)
add_executable(qwen4_state_file_test src/qwen4/model/qwen4_state_file_test.cpp src/qwen4/model/qwen4_state_file.cpp)
target_include_directories(qwen4_state_file_test PRIVATE src)
add_dependencies(qwen4_state_file_test no_exceptions_policy)
add_test(NAME qwen4_state_file COMMAND qwen4_state_file_test)
add_executable(qwen4_kv_nvfp4_test src/qwen4/reference/qwen4_kv_nvfp4_test.cpp)
target_link_libraries(qwen4_kv_nvfp4_test PRIVATE qwen4_reference)
add_test(NAME qwen4_kv_nvfp4 COMMAND qwen4_kv_nvfp4_test)
add_executable(qwen4_check src/qwen4/reference/qwen4_check.cpp)
target_link_libraries(qwen4_check PRIVATE qwen4_reference)
add_executable(dflash2_check src/dflash2/dflash2_check.cpp)
target_link_libraries(dflash2_check PRIVATE zero_dflash2 qwen4_reference)
# DFlash 2 drafter kernels on Level Zero, each against the CPU reference.
zero_ze_kernel(dflash2_conv_ze)
add_executable(dflash2_ze_conv_test src/dflash2/dflash2_ze_conv_test.cpp)
target_link_libraries(dflash2_ze_conv_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_conv_test ze_kernel_dflash2_conv_ze)
add_test(NAME dflash2_ze_conv COMMAND dflash2_ze_conv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_conv PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_heads_ze)
add_executable(dflash2_ze_heads_test src/dflash2/dflash2_ze_heads_test.cpp)
target_link_libraries(dflash2_ze_heads_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_heads_test ze_kernel_dflash2_heads_ze)
add_test(NAME dflash2_ze_heads COMMAND dflash2_ze_heads_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_heads PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_attn_ze)
add_executable(dflash2_ze_attn_test src/dflash2/dflash2_ze_attn_test.cpp)
target_link_libraries(dflash2_ze_attn_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_attn_test ze_kernel_dflash2_attn_ze)
add_test(NAME dflash2_ze_attn COMMAND dflash2_ze_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_attn PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_select_ze)
add_executable(dflash2_ze_select_test src/dflash2/dflash2_ze_select_test.cpp)
target_link_libraries(dflash2_ze_select_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_select_test ze_kernel_dflash2_select_ze)
add_test(NAME dflash2_ze_select COMMAND dflash2_ze_select_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_select PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(ngram_draft)
zero_ze_kernel(dflash2_topk_ze)
zero_ze_kernel(dflash2_topk_merge_ze)
add_executable(dflash2_ze_topk_test src/dflash2/dflash2_ze_topk_test.cpp)
target_link_libraries(dflash2_ze_topk_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_topk_test ze_kernel_dflash2_topk_ze ze_kernel_dflash2_topk_merge_ze)
add_test(NAME dflash2_ze_topk COMMAND dflash2_ze_topk_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_topk PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dense_q6k_m8)
zero_ze_kernel(route_log)
zero_ze_kernel(ple_bf16_m)
zero_ze_kernel(moe_q4k_m8)
zero_ze_kernel(hc_up_q6k_m8)
zero_ze_kernel(moe_router_m8)
zero_ze_kernel(dense_proj_q8_m8)
zero_ze_kernel(hc_down_q8_m8)
zero_ze_kernel(moe_iq4xs_m8)
zero_ze_kernel(dense_q5k_m8)
add_executable(dflash2_ze_head_test src/dflash2/dflash2_ze_head_test.cpp)
target_link_libraries(dflash2_ze_head_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_head_test ze_kernel_dense_q6k_m8 ze_kernel_dense_q6k_m)
add_test(NAME dflash2_ze_head COMMAND dflash2_ze_head_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_head PROPERTIES RUN_SERIAL TRUE)
add_library(dflash2_ze STATIC src/dflash2/dflash2_ze.cpp src/dflash2/dflash2_ze_pass.cpp)
target_link_libraries(dflash2_ze PUBLIC zero_dflash2 zero_ze)
add_executable(dflash2_ze_test src/dflash2/dflash2_ze_test.cpp)
target_link_libraries(dflash2_ze_test PRIVATE dflash2_ze)
add_dependencies(dflash2_ze_test ze_kernel_ple_bf16_batch ze_kernel_hc_norm ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze
  ze_kernel_dflash2_attn_ze ze_kernel_add ze_kernel_swiglu ze_kernel_tap_copy)
add_test(NAME dflash2_ze COMMAND dflash2_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_kv_kl src/qwen4/reference/qwen4_kv_kl.cpp)
target_link_libraries(qwen4_kv_kl PRIVATE qwen4_reference)
# `zero` on Qwen4: its options, and the chat session it shares with Qwen3.5.
add_executable(qwen4_cli_test src/qwen4/cli/qwen4_cli_test.cpp src/qwen4/cli/qwen4_cli_options.cpp)
target_link_libraries(qwen4_cli_test PRIVATE zero_core)
add_test(NAME qwen4_cli COMMAND qwen4_cli_test)
add_executable(chat_options_test src/cli/chat_options_test.cpp)
target_link_libraries(chat_options_test PRIVATE zero_core)
add_test(NAME chat_options COMMAND chat_options_test)
add_executable(chat_session_test src/cli/chat_session_test.cpp src/cli/chat_session.cpp)
target_link_libraries(chat_session_test PRIVATE zero_core)
add_test(NAME chat_session COMMAND chat_session_test)

# Qwen4 K-quant projections on Level Zero.
foreach(format iq4xs q4k q5k q6k)
  zero_ze_kernel(dense_${format})
endforeach()
# The verify trunk's m-token kernels, bit-identical per token to the decode ones.
foreach(name dense_q5k_m dense_q6k_m hc_down_q8_m hc_up_q6k_m dense_proj_q8_m gdn_accept ple_conv_m ple_accept
    moe_router_m moe_iq4xs_m moe_q4k_m)
  zero_ze_kernel(${name})
endforeach()
# The draft head's exact rescore of the rows its 2-bit screen keeps.
zero_ze_kernel(dense_q6k_screened)
add_executable(qwen4_ze_tokens_test src/qwen4/ze/qwen4_ze_tokens_test.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_tokens_test PRIVATE qwen4_reference zero_ze)
add_test(NAME qwen4_ze_tokens8 COMMAND qwen4_ze_tokens_test ${CMAKE_CURRENT_BINARY_DIR}/ze 8)
set_tests_properties(qwen4_ze_tokens8 PROPERTIES RUN_SERIAL TRUE)
add_dependencies(qwen4_ze_tokens_test ze_kernel_ple_bf16 ze_kernel_ple_bf16_m ze_kernel_dense_q5k ze_kernel_dense_q6k ze_kernel_moe_iq4xs ze_kernel_moe_q4k ze_kernel_moe_iq4xs_m ze_kernel_dense_q5k_m ze_kernel_dense_q6k_m
  ze_kernel_hc_down_q8 ze_kernel_hc_up_q6k ze_kernel_hc_down_q8_m ze_kernel_hc_up_q6k_m ze_kernel_dense_proj_q8
  ze_kernel_dense_proj_q8_m ze_kernel_moe_router_block ze_kernel_moe_router_batch ze_kernel_conv ze_kernel_gdn
  ze_kernel_conv_commit ze_kernel_gdn_accept ze_kernel_ple_conv ze_kernel_ple_conv_m ze_kernel_ple_accept
  ze_kernel_moe_router_m ze_kernel_moe_q4k_m)
add_test(NAME qwen4_ze_tokens COMMAND qwen4_ze_tokens_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_tokens PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_dense_test src/qwen4/layers/qwen4_ze_dense_test.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_dense_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_dense_test ze_kernel_dense_iq4xs ze_kernel_dense_q4k ze_kernel_dense_q5k ze_kernel_dense_q6k)
add_test(NAME qwen4_ze_dense COMMAND qwen4_ze_dense_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_dense PROPERTIES RUN_SERIAL TRUE)

# Qwen4 hyper-connections on Level Zero.
foreach(name hc_norm hc_down_q8 hc_mix hc_combine hc_low)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_hc_test src/qwen4/layers/qwen4_ze_hc_test.cpp src/qwen4/layers/qwen4_ze_hc.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_hc_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_test ze_kernel_hc_norm ze_kernel_hc_down_q8 ze_kernel_hc_mix ze_kernel_hc_combine
  ze_kernel_dense_proj_q8 ze_kernel_dense_q6k ze_kernel_hc_up_q6k ze_kernel_dense_q5k ze_kernel_hc_low)
add_test(NAME qwen4_ze_hc COMMAND qwen4_ze_hc_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc PROPERTIES RUN_SERIAL TRUE)
# The batched hyper-connection passes fused for prefill: the norm against hc_norm + f16_pack, the
# up projection and mix against the CPU reference.
foreach(name hc_norm_f16 hc_up_mix_batch hc_combine_norm)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_hc_batch_test src/qwen4/layers/qwen4_ze_hc_batch_test.cpp)
target_link_libraries(qwen4_ze_hc_batch_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_batch_test ze_kernel_hc_norm ze_kernel_f16_pack ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch
  ze_kernel_hc_combine ze_kernel_hc_combine_norm)
add_test(NAME qwen4_ze_hc_batch COMMAND qwen4_ze_hc_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc_batch PROPERTIES RUN_SERIAL TRUE)

# DFlash 2 taps: a window's mixed rows into the drafter's per-position ring.
zero_ze_kernel(tap_copy)
add_executable(qwen4_ze_tap_test src/qwen4/speculation/qwen4_ze_tap_test.cpp)
target_link_libraries(qwen4_ze_tap_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_tap_test ze_kernel_tap_copy)
add_test(NAME qwen4_ze_tap COMMAND qwen4_ze_tap_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_tap PROPERTIES RUN_SERIAL TRUE)
# Qwen4 gated delta-net layer on Level Zero.
zero_ze_kernel(gdn_out_sigmoid)
add_executable(qwen4_ze_gdn_test src/qwen4/layers/qwen4_ze_gdn_test.cpp src/qwen4/layers/qwen4_ze_gdn.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_gdn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_gdn_test ze_kernel_gdn_out_sigmoid ze_kernel_dense_q5k ze_kernel_dense_proj_q8
  ze_kernel_conv ze_kernel_gdn)
add_test(NAME qwen4_ze_gdn COMMAND qwen4_ze_gdn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_gdn PROPERTIES RUN_SERIAL TRUE)

# Qwen4 attention layer on Level Zero.
zero_ze_kernel(attn_g8)
# Qwen4 sparse attention (QSA).
foreach(name qsa_keys qsa_score qsa_select attn_qsa attn_prep_nvfp4 attn_g8_nvfp4 attn_qsa_nvfp4 qsa_keys_nvfp4
    qsa_score_nvfp4)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_qsa_test src/qwen4/layers/qwen4_ze_qsa_test.cpp)
target_link_libraries(qwen4_ze_qsa_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_test ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_attn_g8)
add_test(NAME qwen4_ze_qsa COMMAND qwen4_ze_qsa_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_qsa_fp8_test src/qwen4/layers/qwen4_ze_qsa_fp8_test.cpp)
target_link_libraries(qwen4_ze_qsa_fp8_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_fp8_test ze_kernel_qsa_keys_nvfp4 ze_kernel_qsa_score_nvfp4)
add_test(NAME qwen4_ze_qsa_fp8 COMMAND qwen4_ze_qsa_fp8_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa_fp8 PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_test src/qwen4/layers/qwen4_ze_kv_test.cpp)
target_link_libraries(qwen4_ze_kv_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_test ze_kernel_attn_prep ze_kernel_attn_prep_nvfp4)
add_test(NAME qwen4_ze_kv COMMAND qwen4_ze_kv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_attn_test src/qwen4/layers/qwen4_ze_kv_attn_test.cpp)
target_link_libraries(qwen4_ze_kv_attn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_attn_test ze_kernel_attn_g8_nvfp4 ze_kernel_attn_qsa_nvfp4)
add_test(NAME qwen4_ze_kv_attn COMMAND qwen4_ze_kv_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv_attn PROPERTIES RUN_SERIAL TRUE)
# attn_g8_nvfp4.cl and attn_qsa_nvfp4.cl must be what the generator makes of their shared body.
add_test(NAME attn_nvfp4_generated COMMAND sh ${CMAKE_SOURCE_DIR}/scripts/gen_attn_nvfp4.sh --check)
add_executable(qwen4_ze_attn_test src/qwen4/layers/qwen4_ze_attn_test.cpp src/qwen4/layers/qwen4_ze_attn.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_attn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_attn_test ze_kernel_attn_g8 ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_ple_bf16
  ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_dense_proj_q8 ze_kernel_dense_q5k)
add_test(NAME qwen4_ze_attn COMMAND qwen4_ze_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_attn PROPERTIES RUN_SERIAL TRUE)

# Qwen4 mixture of experts on Level Zero.
foreach(name moe_iq4xs moe_q4k moe_router_block moe_top moe_sum hc_up_q6k moe_q5k mtp_join mtp_gate moe_group moe_tile_f16 moe_iq4xs_f16 moe_q4k_f16 f16_pack dense_q5k_f16 dense_q8_f16 moe_router_batch ple_bf16_batch)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_moe_test src/qwen4/layers/qwen4_ze_moe_test.cpp src/qwen4/layers/qwen4_ze_moe.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_moe_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_moe_test ze_kernel_moe_iq4xs ze_kernel_moe_q4k ze_kernel_moe_router_block ze_kernel_moe_top
  ze_kernel_moe_sum ze_kernel_dense_proj_q8 ze_kernel_swiglu ze_kernel_dense_q5k ze_kernel_moe_q5k)
add_test(NAME qwen4_ze_moe COMMAND qwen4_ze_moe_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_moe PROPERTIES RUN_SERIAL TRUE)
# The MTP block on Level Zero.
add_executable(qwen4_ze_draft_test src/qwen4/speculation/qwen4_ze_draft_test.cpp)
target_link_libraries(qwen4_ze_draft_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_draft_test ze_kernel_mtp_join)
add_test(NAME qwen4_ze_draft COMMAND qwen4_ze_draft_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_draft_gate_test src/qwen4/speculation/qwen4_ze_draft_gate_test.cpp src/qwen4/speculation/qwen4_ze_draft_gate.cpp src/qwen4/speculation/qwen4_draft_rule.cpp)
target_link_libraries(qwen4_ze_draft_gate_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_draft_gate_test ze_kernel_mtp_gate ze_kernel_add)
add_test(NAME qwen4_ze_draft_gate COMMAND qwen4_ze_draft_gate_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft_gate PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_test src/qwen4/layers/qwen4_ze_group_test.cpp)
target_link_libraries(qwen4_ze_group_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_test ze_kernel_moe_group)
add_test(NAME qwen4_ze_group COMMAND qwen4_ze_group_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_experts_test src/qwen4/layers/qwen4_ze_group_experts_test.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_group_experts_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_experts_test ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16
  ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch)
add_test(NAME qwen4_ze_group_experts COMMAND qwen4_ze_group_experts_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group_experts PROPERTIES RUN_SERIAL TRUE)

# Qwen4 engram input, token embedding and output head on Level Zero.
foreach(name embed_q5k ple_decode ple_bf16 ple_gate ple_conv)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_ple_test src/qwen4/layers/qwen4_ze_ple_test.cpp src/qwen4/layers/qwen4_ze_ple.cpp)
target_link_libraries(qwen4_ze_ple_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_ple_test ze_kernel_ple_decode ze_kernel_ple_bf16 ze_kernel_ple_gate ze_kernel_ple_conv
  ze_kernel_hc_norm)
add_executable(qwen4_ze_head_test src/qwen4/layers/qwen4_ze_head_test.cpp src/qwen4/layers/qwen4_ze_head.cpp src/qwen4/layers/qwen4_ze_hc.cpp
  src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_head_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_head_test ze_kernel_embed_q5k ze_kernel_dense_q6k ze_kernel_greedy ze_kernel_hc_norm
  ze_kernel_dense_proj_q8 ze_kernel_hc_down_q8 ze_kernel_hc_mix ze_kernel_hc_combine ze_kernel_hc_up_q6k)
add_executable(qwen4_ze_screen_test src/qwen4/layers/qwen4_ze_screen_test.cpp src/qwen4/layers/qwen4_ze_screen.cpp src/qwen4/layers/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_screen_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_screen_test ze_kernel_q8_pack ze_kernel_screen ze_kernel_greedy ze_kernel_dense_q6k
  ze_kernel_dense_q6k_screened)
foreach(name ple head screen)
  add_test(NAME qwen4_ze_${name} COMMAND qwen4_ze_${name}_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
  set_tests_properties(qwen4_ze_${name} PROPERTIES RUN_SERIAL TRUE)
endforeach()

# The whole Qwen4 trunk on Level Zero.
add_library(qwen4_ze STATIC src/qwen4/ze/qwen4_ze.cpp src/qwen4/ze/qwen4_ze_state.cpp src/qwen4/model/qwen4_state_file.cpp src/qwen4/ze/qwen4_ze_record.cpp src/qwen4/ze/qwen4_ze_weights.cpp src/qwen4/layers/qwen4_ze_dense.cpp
  src/qwen4/layers/qwen4_ze_hc.cpp src/qwen4/layers/qwen4_ze_gdn.cpp src/qwen4/layers/qwen4_ze_attn.cpp src/qwen4/layers/qwen4_ze_moe.cpp src/qwen4/layers/qwen4_ze_ple.cpp
  src/qwen4/layers/qwen4_ze_head.cpp src/qwen4/ze/qwen4_ze_prefill.cpp src/qwen4/ze/qwen4_ze_prefill_record.cpp src/qwen4/speculation/qwen4_ze_draft.cpp
  src/qwen4/speculation/qwen4_ze_taps.cpp src/qwen4/speculation/qwen4_ze_verify.cpp src/qwen4/speculation/qwen4_ze_verify_record.cpp src/qwen4/speculation/qwen4_ze_speculate.cpp src/qwen4/layers/qwen4_ze_screen.cpp
  src/qwen4/speculation/qwen4_draft_rule.cpp src/qwen4/speculation/qwen4_ze_draft_gate.cpp src/dflash2/dflash2_ze_draft.cpp src/qwen4/speculation/qwen4_ze_dflash.cpp src/qwen4/speculation/qwen4_ze_ngram.cpp)
target_link_libraries(qwen4_ze PUBLIC qwen4_reference zero_ze dflash2_ze)
add_dependencies(qwen4_ze ze_kernel_dense_q6k_m8 ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze ze_kernel_dflash2_attn_ze ze_kernel_dflash2_select_ze
  ze_kernel_dflash2_topk_ze ze_kernel_dflash2_topk_merge_ze ze_kernel_sample ze_kernel_greedy ze_kernel_swiglu ze_kernel_conv ze_kernel_gdn
  ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_dense_proj_q8 ze_kernel_q8_pack ze_kernel_q8_xmx
  ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16 ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch
  ze_kernel_dense_q5k ze_kernel_moe_q5k ze_kernel_hc_low ze_kernel_mtp_join ze_kernel_dense_q5k_m ze_kernel_dense_q6k_m
  ze_kernel_hc_down_q8_m ze_kernel_hc_up_q6k_m ze_kernel_dense_proj_q8_m ze_kernel_gdn_accept ze_kernel_ple_conv_m
  ze_kernel_ple_accept ze_kernel_conv_commit ze_kernel_moe_router_m ze_kernel_screen ze_kernel_dense_q6k_screened
  ze_kernel_moe_iq4xs_m ze_kernel_moe_q4k_m ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch ze_kernel_hc_combine_norm
  ze_kernel_tap_copy ze_kernel_mtp_gate ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa ze_kernel_route_log ze_kernel_ple_bf16_m ze_kernel_ngram_draft)
add_executable(qwen4_ze_check src/qwen4/ze/qwen4_ze_check.cpp)
target_link_libraries(qwen4_ze_check PRIVATE qwen4_ze)
add_executable(qwen4_ze_taps_check src/qwen4/speculation/qwen4_ze_taps_check.cpp)
target_link_libraries(qwen4_ze_taps_check PRIVATE qwen4_ze)
add_executable(qwen4_ze_dflash_check src/qwen4/speculation/qwen4_ze_dflash_check.cpp)
target_link_libraries(qwen4_ze_dflash_check PRIVATE qwen4_ze zero_dflash2 qwen4_reference)
add_executable(qwen4_ze_dflash_accept src/qwen4/speculation/qwen4_ze_dflash_accept.cpp)
target_link_libraries(qwen4_ze_dflash_accept PRIVATE qwen4_ze)
target_link_libraries(zero PRIVATE qwen4_ze)

add_executable(ngram_ze_test src/qwen4/speculation/ngram_ze_test.cpp)
target_link_libraries(ngram_ze_test PRIVATE zero_ze)
add_dependencies(ngram_ze_test ze_kernel_ngram_draft)
add_test(NAME ngram_ze COMMAND ngram_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ngram_ze PROPERTIES RUN_SERIAL TRUE)

# `zero bench` option parsing, report formatting and model metadata.
add_executable(inference_bench_test src/bench/inference_bench_test.cpp)
target_link_libraries(inference_bench_test PRIVATE zero_core)
add_test(NAME inference_bench COMMAND inference_bench_test)
add_executable(inference_bench_metadata_test src/bench/inference_bench_metadata_test.cpp)
target_link_libraries(inference_bench_metadata_test PRIVATE zero_core simdjson)
add_test(NAME inference_bench_metadata COMMAND inference_bench_metadata_test)
add_test(NAME inference_bench_help COMMAND zero bench --help)
add_test(NAME inference_bench_invalid_options COMMAND zero bench --model missing.gguf -ub 65)
set_tests_properties(inference_bench_invalid_options PROPERTIES WILL_FAIL TRUE)

# Device-free unit gates, one process per gate.
add_executable(engine_tests src/core/engine_tests_main.cpp src/core/status_test.cpp src/format/gguf_test.cpp src/text/tokenizer_test.cpp
  src/format/q8_codec_test.cpp src/cli/model_chat_test.cpp src/format/safetensors_test.cpp)
target_link_libraries(engine_tests PRIVATE zero_core)
add_test(NAME engine_tests COMMAND engine_tests)
foreach(gate IN ITEMS gguf tokenizer q8_codec model_chat safetensors)
  add_test(NAME ${gate} COMMAND engine_tests ${gate})
endforeach()
set_tests_properties(gguf tokenizer PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR})
foreach(unit IN ITEMS loading_progress)
  add_executable(${unit}_test src/core/${unit}_test.cpp)
  target_link_libraries(${unit}_test PRIVATE zero_core)
  add_test(NAME ${unit} COMMAND ${unit}_test)
endforeach()

include(cmake/TestRuntime.cmake)

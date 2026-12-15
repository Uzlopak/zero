cmake_minimum_required(VERSION 3.20)
project(zero LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>
                    $<$<COMPILE_LANGUAGE:CXX>:-Werror=unused-result>)
include(cmake/Sanitizers.cmake)
include(cmake/NativeCpu.cmake)
# Without a build type CMake passes no optimization level.
if(NOT CMAKE_BUILD_TYPE AND NOT ZERO_ENABLE_SANITIZERS)
  add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-O2>)
endif()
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
include(cmake/JsonSchema.cmake)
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
add_library(zero_core src/format/gguf.cpp
  src/format/qwen4_decode.cpp src/format/screen_codec.cpp)
add_dependencies(zero_core no_exceptions_policy)
add_custom_target(source_identity
  COMMAND ${CMAKE_COMMAND} -DSOURCE_ROOT=${CMAKE_SOURCE_DIR}
    -DDESTINATION=${CMAKE_BINARY_DIR}/source_identity.hpp -P ${CMAKE_SOURCE_DIR}/cmake/SourceIdentity.cmake
  BYPRODUCTS ${CMAKE_BINARY_DIR}/source_identity.hpp)
add_dependencies(zero_core source_identity)
target_include_directories(zero_core PRIVATE ${CMAKE_BINARY_DIR})
target_sources(zero_core PRIVATE
  src/core/loading_progress.cpp src/core/terminal.cpp src/core/file_read.cpp src/format/gguf_read.cpp
  src/core/startup_trace.cpp src/core/dispatch_trace.cpp src/core/dispatch_label.cpp src/text/tokenizer.cpp src/text/tokenizer_pretokenize.cpp src/text/jinja.cpp src/text/jinja_time.cpp
  src/text/jinja_request.cpp src/text/jinja_tokens.cpp src/text/jinja_input.cpp
  src/format/safetensors.cpp src/core/parallel.cpp src/format/read_ahead.cpp src/format/q8_codec.cpp src/core/kv_cache_type.cpp src/cli/cli.cpp src/cli/options.cpp src/cli/model_sampler.cpp
  src/bench/bench.cpp src/bench/options.cpp src/bench/report.cpp src/bench/model_info.cpp src/bench/tokens.cpp src/cli/model_chat_loop.cpp
  src/model/config.cpp src/model/tensors.cpp src/model/engram.cpp src/model/engram_reader.cpp src/model/ple_hash.cpp)
target_link_libraries(zero_core PRIVATE simdjson Threads::Threads zero_jinja ${CMAKE_DL_LIBS})
target_compile_definitions(zero_core PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
enable_testing()

# CPU ops shared by the reference and the kernel tests.
add_library(reference_ops STATIC src/reference/base/ops.cpp src/reference/base/grammar.cpp)
target_link_libraries(reference_ops PUBLIC zero_core Threads::Threads)
add_dependencies(reference_ops no_exceptions_policy)
add_executable(reference_ops_test src/reference/base/ops_test.cpp)
target_link_libraries(reference_ops_test PRIVATE reference_ops)
add_test(NAME reference_ops COMMAND reference_ops_test)
add_executable(screen_codec_test src/format/screen_codec_test.cpp)
target_link_libraries(screen_codec_test PRIVATE zero_core)
add_test(NAME screen_codec COMMAND screen_codec_test)
add_executable(zero src/main.cpp)
add_executable(tokenizer_pretokenize_test src/text/tokenizer_pretokenize_test.cpp)
target_link_libraries(tokenizer_pretokenize_test PRIVATE zero_core)
add_test(NAME tokenizer_pretokenize COMMAND tokenizer_pretokenize_test)

# OpenAI-compatible server. The core and HTTP layer are testable without a device.
include(cmake/Civetweb.cmake)
add_library(zero_serve STATIC src/serve/json.cpp src/serve/json_schema.cpp src/serve/json_document.cpp src/serve/grammar.cpp src/serve/constraints.cpp
  src/serve/tool_schema.cpp src/serve/request.cpp src/serve/constrained_history.cpp src/serve/reply.cpp src/serve/reply_call.cpp
  src/serve/reply_channels.cpp src/serve/constrained_reply.cpp src/serve/generate.cpp src/serve/metrics.cpp src/serve/device.cpp src/serve/api.cpp src/serve/fake.cpp src/serve/http.cpp)
target_link_libraries(zero_serve PUBLIC zero_core civetweb PRIVATE simdjson zero_schema)
add_executable(serve_test src/serve/serve_test.cpp src/text/inkling_chat_test_fixture.cpp)
target_link_libraries(serve_test PRIVATE zero_serve simdjson)
add_test(NAME serve COMMAND serve_test)
add_executable(serve_json_schema_test src/serve/json_schema_test.cpp)
target_link_libraries(serve_json_schema_test PRIVATE zero_serve)
add_test(NAME serve_json_schema COMMAND serve_json_schema_test)
add_executable(serve_grammar_test src/serve/grammar_test.cpp)
target_link_libraries(serve_grammar_test PRIVATE zero_serve reference_ops)
add_test(NAME serve_grammar COMMAND serve_grammar_test)
add_library(structured_test_fixtures STATIC src/serve/schema_test_fixture.cpp src/serve/response_test_fixture.cpp)
target_link_libraries(structured_test_fixtures PUBLIC zero_serve PRIVATE simdjson)
add_executable(serve_schema_corpus_test src/serve/schema_corpus_test.cpp)
target_link_libraries(serve_schema_corpus_test PRIVATE structured_test_fixtures reference_ops)
add_test(NAME serve_schema_corpus COMMAND serve_schema_corpus_test ${CMAKE_SOURCE_DIR}/tests/structured/schema-cases.json)
add_executable(serve_structured_api_test src/serve/structured_api_test.cpp)
target_link_libraries(serve_structured_api_test PRIVATE structured_test_fixtures)
add_test(NAME serve_structured_api COMMAND serve_structured_api_test)
add_executable(serve_completion_contract_test src/serve/completion_contract_test.cpp)
target_link_libraries(serve_completion_contract_test PRIVATE structured_test_fixtures simdjson)
add_test(NAME serve_completion_contract COMMAND serve_completion_contract_test)
add_executable(serve_request_contract_test src/serve/request_contract_test.cpp)
target_link_libraries(serve_request_contract_test PRIVATE zero_serve)
add_test(NAME serve_request_contract COMMAND serve_request_contract_test)
add_executable(serve_metadata_contract_test src/serve/metadata_contract_test.cpp)
target_link_libraries(serve_metadata_contract_test PRIVATE structured_test_fixtures simdjson)
add_test(NAME serve_metadata_contract COMMAND serve_metadata_contract_test)
add_executable(serve_concurrency_contract_test src/serve/concurrency_contract_test.cpp)
target_link_libraries(serve_concurrency_contract_test PRIVATE structured_test_fixtures simdjson)
add_test(NAME serve_concurrency_contract COMMAND serve_concurrency_contract_test)
add_executable(serve_session_contract_test src/serve/session_contract_test.cpp)
target_link_libraries(serve_session_contract_test PRIVATE zero_serve)
add_test(NAME serve_session_contract COMMAND serve_session_contract_test)
add_executable(structured_check src/serve/structured_check.cpp)
target_link_libraries(structured_check PRIVATE structured_test_fixtures simdjson)
add_test(NAME structured_check_fixture COMMAND bash ${CMAKE_SOURCE_DIR}/tests/structured/check_fixture.sh
  $<TARGET_FILE:structured_check> ${CMAKE_SOURCE_DIR}/tests/structured/scenarios.json)
add_test(NAME structured_recheck_fixture COMMAND bash ${CMAKE_SOURCE_DIR}/tests/structured/recheck_fixture.sh
  $<TARGET_FILE:structured_check> ${CMAKE_SOURCE_DIR}/scripts/recheck_structured.sh)
add_executable(serve_constraints_test src/serve/constraints_test.cpp)
target_link_libraries(serve_constraints_test PRIVATE zero_serve reference_ops)
add_test(NAME serve_constraints COMMAND serve_constraints_test)
add_executable(serve_constrained_reply_test src/serve/constrained_reply_test.cpp)
target_link_libraries(serve_constrained_reply_test PRIVATE zero_serve)
add_test(NAME serve_constrained_reply COMMAND serve_constrained_reply_test)
add_executable(serve_constrained_history_test src/serve/constrained_history_test.cpp src/text/inkling_chat_test_fixture.cpp)
target_link_libraries(serve_constrained_history_test PRIVATE zero_serve)
add_test(NAME serve_constrained_history COMMAND serve_constrained_history_test)
add_executable(serve_tool_validation_test src/serve/tool_validation_test.cpp)
target_link_libraries(serve_tool_validation_test PRIVATE zero_serve)
add_test(NAME serve_tool_validation COMMAND serve_tool_validation_test)
add_executable(serve_http_test src/serve/http_test.cpp)
target_link_libraries(serve_http_test PRIVATE zero_serve)
add_test(NAME serve_http COMMAND serve_http_test)
add_executable(serve_runner_model_test src/serve/runner_model_test.cpp)
target_link_libraries(serve_runner_model_test PRIVATE zero_serve)
add_test(NAME serve_runner_model COMMAND serve_runner_model_test)
add_test(NAME agentic_fixture COMMAND bash ${CMAKE_SOURCE_DIR}/scripts/check_agentic_fixture.sh)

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
set_property(SOURCE src/ze/context.cpp src/ze/buffer.cpp src/ze/module.cpp src/ze/batch.cpp src/ze/batch_record.cpp src/ze/copier.cpp src/ze/metric_stream.cpp
  APPEND PROPERTY COMPILE_OPTIONS -Wno-missing-field-initializers)
set(zero_ze_batch_sources src/ze/batch.cpp src/ze/batch_record.cpp src/ze/batch_run.cpp src/ze/batch_times.cpp src/ze/gate.cpp)
add_library(zero_ze src/ze/kernels.cpp src/ze/context.cpp src/ze/buffer.cpp src/ze/arena.cpp src/ze/copier.cpp src/ze/module.cpp src/ze/zebin_info.cpp src/ze/metrics.cpp ${zero_ze_batch_sources} src/ze/metric_stream.cpp src/ze/metric_stream_read.cpp src/ze/metric_window.cpp)
target_link_libraries(zero_ze PUBLIC ${ZERO_ZE_LOADER} zero_core)  # zero_core: the startup trace
add_dependencies(zero_ze no_exceptions_policy)
add_executable(qwen4_grammar_test src/runner/grammar_test.cpp src/runner/grammar.cpp)
target_link_libraries(qwen4_grammar_test PRIVATE zero_ze zero_serve)
add_test(NAME qwen4_grammar COMMAND qwen4_grammar_test ${CMAKE_BINARY_DIR}/ze)
add_executable(qwen4_grammar_corpus_test src/runner/grammar_corpus_test.cpp src/runner/grammar.cpp)
target_link_libraries(qwen4_grammar_corpus_test PRIVATE zero_ze structured_test_fixtures)
add_test(NAME qwen4_grammar_corpus COMMAND qwen4_grammar_corpus_test ${CMAKE_BINARY_DIR}/ze ${CMAKE_SOURCE_DIR}/tests/structured/schema-cases.json)
set_tests_properties(qwen4_grammar_corpus PROPERTIES RUN_SERIAL TRUE)
add_executable(ze_grammar_bench src/bench/grammar.cpp src/runner/grammar.cpp)
target_link_libraries(ze_grammar_bench PRIVATE zero_ze zero_serve)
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
  set_property(GLOBAL APPEND PROPERTY zero_ze_kernels ze_kernel_${name})
  add_test(NAME ze_asm_${name} COMMAND ${CMAKE_SOURCE_DIR}/scripts/check_ze_asm.sh
    ${source} ${ZERO_OCLOC} ${ZERO_ZE_DEVICE} ${CMAKE_BINARY_DIR}/ze_check)
endfunction()
zero_ze_kernel(add)
zero_ze_kernel(grammar_prefix)
zero_ze_kernel(grammar_mask)
zero_ze_kernel(grammar_commit)
add_dependencies(qwen4_grammar_test ze_kernel_grammar_prefix ze_kernel_grammar_mask ze_kernel_grammar_commit
  ze_kernel_greedy ze_kernel_sample)
add_dependencies(qwen4_grammar_corpus_test ze_kernel_grammar_prefix ze_kernel_grammar_mask ze_kernel_grammar_commit
  ze_kernel_greedy ze_kernel_sample)
add_executable(ze_context_test src/ze/context_test.cpp)
target_link_libraries(ze_context_test PRIVATE zero_ze)
add_test(NAME ze_context COMMAND ze_context_test)
add_executable(ze_buffer_test src/ze/buffer_test.cpp src/ze/buffer.cpp)
target_link_libraries(ze_buffer_test PRIVATE zero_ze)
target_link_options(ze_buffer_test PRIVATE -Wl,--wrap=zeMemFree)
add_test(NAME ze_buffer COMMAND ze_buffer_test)
add_executable(ze_module_test src/ze/module_test.cpp)
target_link_libraries(ze_module_test PRIVATE zero_ze)
add_dependencies(ze_module_test ze_kernel_add)
add_test(NAME ze_module COMMAND ze_module_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
add_executable(ze_zebin_info_test src/ze/zebin_info_test.cpp)
target_link_libraries(ze_zebin_info_test PRIVATE zero_ze)
add_test(NAME ze_zebin_info COMMAND ze_zebin_info_test)
add_executable(ze_metrics_test src/ze/metrics_test.cpp)
target_link_libraries(ze_metrics_test PRIVATE zero_ze)
add_dependencies(ze_metrics_test ze_kernel_add)
add_test(NAME ze_metrics COMMAND ze_metrics_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_metrics PROPERTIES SKIP_RETURN_CODE 77 RUN_SERIAL TRUE)
add_executable(ze_metric_window_test src/ze/metric_window_test.cpp src/ze/metric_window.cpp)
target_link_libraries(ze_metric_window_test PRIVATE zero_core)
add_test(NAME ze_metric_window COMMAND ze_metric_window_test)
add_executable(ze_metric_stream_test src/ze/metric_stream_test.cpp)
target_link_libraries(ze_metric_stream_test PRIVATE zero_ze)
add_dependencies(ze_metric_stream_test ze_kernel_add)
add_test(NAME ze_metric_stream COMMAND ze_metric_stream_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_metric_stream PROPERTIES SKIP_RETURN_CODE 77 RUN_SERIAL TRUE)
# Compile the allocator modules here so driver wrapping also covers shared-library builds.
add_executable(ze_arena_test src/ze/arena_test.cpp src/ze/arena.cpp src/ze/buffer.cpp)
target_link_libraries(ze_arena_test PRIVATE zero_ze)
# Inject allocation failures without exposing near-SIZE_MAX test sizes to the real driver.
target_link_options(ze_arena_test PRIVATE -Wl,--wrap=zeMemAllocDevice)
add_test(NAME ze_arena COMMAND ze_arena_test)
add_executable(ze_copier_test src/ze/copier_test.cpp)
target_link_libraries(ze_copier_test PRIVATE zero_ze)
add_test(NAME ze_copier COMMAND ze_copier_test)
add_executable(ze_kernels_test src/ze/kernels_test.cpp)
target_link_libraries(ze_kernels_test PRIVATE zero_ze)
add_test(NAME ze_kernels COMMAND ze_kernels_test)
add_executable(ze_batch_test src/ze/batch_test.cpp)
target_link_libraries(ze_batch_test PRIVATE zero_ze)
add_dependencies(ze_batch_test ze_kernel_add)
add_test(NAME ze_batch COMMAND ze_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
add_executable(ze_batch_times_test src/ze/batch_times_test.cpp)
target_link_libraries(ze_batch_times_test PRIVATE zero_ze)
add_test(NAME ze_batch_times COMMAND ze_batch_times_test)
add_executable(ze_batch_contract_test src/ze/batch_contract_test.cpp)
target_link_libraries(ze_batch_contract_test PRIVATE zero_ze)
add_dependencies(ze_batch_contract_test ze_kernel_add)
add_test(NAME ze_batch_contract COMMAND ze_batch_contract_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_batch_contract PROPERTIES RUN_SERIAL TRUE TIMEOUT 30)
add_executable(ze_batch_gate_test src/ze/batch_gate_test.cpp)
target_link_libraries(ze_batch_gate_test PRIVATE zero_ze)
add_dependencies(ze_batch_gate_test ze_kernel_add ze_kernel_tap_copy ze_kernel_hc_low)
add_test(NAME ze_batch_gate COMMAND ze_batch_gate_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
add_executable(ze_batch_failure_test src/ze/batch_failure_test.cpp ${zero_ze_batch_sources})
target_link_libraries(ze_batch_failure_test PRIVATE zero_ze)
target_link_options(ze_batch_failure_test PRIVATE -Wl,--wrap=zeCommandListAppendLaunchKernelIndirect
  -Wl,--wrap=zeCommandListAppendBarrier -Wl,--wrap=zeCommandQueueSynchronize -Wl,--wrap=zeEventQueryKernelTimestamp)
add_dependencies(ze_batch_failure_test ze_kernel_add)
add_test(NAME ze_batch_failure COMMAND ze_batch_failure_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_batch_gate ze_batch_failure PROPERTIES RUN_SERIAL TRUE TIMEOUT 30)
add_executable(ze_batch_group_test src/ze/batch_group_test.cpp)
target_link_libraries(ze_batch_group_test PRIVATE zero_ze)
add_dependencies(ze_batch_group_test ze_kernel_add)
add_test(NAME ze_batch_group COMMAND ze_batch_group_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_context ze_buffer ze_module ze_arena ze_copier ze_batch ze_batch_group PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(swiglu)
zero_ze_kernel(q8_pack)
zero_ze_kernel(conv)
zero_ze_kernel(conv_commit)
zero_ze_kernel(gdn_out)
zero_ze_kernel(attn_merge)
zero_ze_kernel(attn_merge_live)
zero_ze_kernel(attn_prep)
zero_ze_kernel(gdn)
zero_ze_kernel(q8_xmx)
zero_ze_kernel(dense_proj_q8)
zero_ze_kernel(embedding)
zero_ze_kernel(greedy)
add_executable(ze_qwen4_fit src/ze/qwen4_fit.cpp)
target_link_libraries(ze_qwen4_fit PRIVATE zero_core zero_ze)
zero_ze_kernel(read_bw)
add_executable(ze_bandwidth src/ze/bandwidth.cpp)
target_link_libraries(ze_bandwidth PRIVATE zero_core zero_ze)
add_dependencies(ze_bandwidth ze_kernel_read_bw)
add_executable(ze_proj_bench src/ze/proj_bench.cpp)
target_link_libraries(ze_proj_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_proj_bench ze_kernel_dense_proj_q8)
add_executable(ze_screen_bench src/ze/screen_bench.cpp)
target_link_libraries(ze_screen_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_screen_bench ze_kernel_screen)
# The probe and the screen bench refuse arguments they cannot work with.
function(zero_refuses test message)
  add_test(NAME ${test} COMMAND ${ARGN})
  set_tests_properties(${test} PROPERTIES PASS_REGULAR_EXPRESSION "${message}")
endfunction()
zero_refuses(ze_qwen4_fit_context "context must be" ze_qwen4_fit /nonexistent 0)
zero_refuses(ze_qwen4_fit_huge_context "context must be" ze_qwen4_fit /nonexistent 4294967296)
zero_refuses(ze_qwen4_fit_floor "floor_gib must be" ze_qwen4_fit /nonexistent 32 17179869184)
zero_refuses(ze_screen_bench_rows "rows_per_group must be" ze_screen_bench /nonexistent /nonexistent 16 32 0)
zero_refuses(ze_screen_bench_n "n must be" ze_screen_bench /nonexistent /nonexistent 0 32)
zero_refuses(ze_screen_bench_k "k must be" ze_screen_bench /nonexistent /nonexistent 16 40)
zero_ze_kernel(sample)
zero_ze_kernel(sample_mass)
zero_ze_kernel(sample_pick_pairs)
zero_ze_kernel(screen)
target_link_libraries(zero PRIVATE zero_ze)

# Qwen4: configuration, tensor check and the on-disk engram table.

target_sources(zero PRIVATE src/cli/run.cpp src/cli/chat_session.cpp)
add_executable(qwen4_config_test src/model/config_test.cpp)
target_link_libraries(qwen4_config_test PRIVATE zero_core)
add_test(NAME qwen4_config COMMAND qwen4_config_test)
add_executable(qwen4_tensors_test src/model/tensors_test.cpp)
target_link_libraries(qwen4_tensors_test PRIVATE zero_core)
add_test(NAME qwen4_tensors COMMAND qwen4_tensors_test)
add_executable(qwen4_draft_rule_test src/speculation/draft_rule_test.cpp src/speculation/draft_rule.cpp)
add_test(NAME qwen4_draft_rule COMMAND qwen4_draft_rule_test)
# DFlash 2 drafter (Qwen4): the model files and width policy, then the CPU reference of the drafter.
add_library(zero_dflash2 STATIC src/dflash2/model.cpp src/dflash2/config.cpp src/dflash2/width.cpp)
target_link_libraries(zero_dflash2 PUBLIC zero_core PRIVATE simdjson)
add_library(zero_dflash2_reference STATIC src/reference/dflash2/conv.cpp src/reference/dflash2/selector.cpp
  src/reference/dflash2/reference.cpp src/reference/dflash2/reference_forward.cpp)
target_link_libraries(zero_dflash2_reference PUBLIC zero_dflash2)
foreach(name conv selector reference)
  add_executable(dflash2_${name}_test src/reference/dflash2/${name}_test.cpp)
  target_link_libraries(dflash2_${name}_test PRIVATE zero_dflash2_reference)
  add_test(NAME dflash2_${name} COMMAND dflash2_${name}_test)
endforeach()
add_executable(dflash2_config_test src/dflash2/config_test.cpp)
target_link_libraries(dflash2_config_test PRIVATE zero_dflash2)
add_test(NAME dflash2_config COMMAND dflash2_config_test)
foreach(name dflash2_model dflash2_width)
  string(REPLACE dflash2_ "" stem ${name})
  add_executable(${name}_test src/dflash2/${stem}_test.cpp)
  target_link_libraries(${name}_test PRIVATE zero_dflash2)
  add_test(NAME ${name} COMMAND ${name}_test)
endforeach()
add_executable(qwen4_engram_test src/model/engram_test.cpp)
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
target_sources(zero PRIVATE src/serve/cli.cpp src/serve/backend.cpp src/serve/backend_chatml.cpp src/serve/backend_qwen4.cpp src/bench/cli.cpp
  src/bench/qwen4.cpp src/bench/metric_stream.cpp)
target_link_libraries(zero PRIVATE zero_serve zero_ze)
target_include_directories(zero PRIVATE ${CMAKE_BINARY_DIR})
target_compile_definitions(zero PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
add_dependencies(zero source_identity)

# Qwen4 CPU reference.
add_library(qwen4_reference STATIC src/reference/ops.cpp src/reference/reference.cpp
  src/reference/reference_layers.cpp src/reference/reference_draft.cpp src/reference/reference_qsa.cpp src/reference/qsa.cpp
  src/reference/kv_nvfp4.cpp)
target_include_directories(qwen4_reference PUBLIC src)
target_link_libraries(qwen4_reference PUBLIC reference_ops zero_core)
add_dependencies(qwen4_reference no_exceptions_policy)
add_executable(qwen4_decode_test src/format/qwen4_decode_test.cpp)
target_link_libraries(qwen4_decode_test PRIVATE zero_core)
add_test(NAME qwen4_decode COMMAND qwen4_decode_test)
add_executable(qwen4_ops_test src/reference/ops_test.cpp)
target_link_libraries(qwen4_ops_test PRIVATE qwen4_reference)
add_test(NAME qwen4_ops COMMAND qwen4_ops_test)
add_executable(qwen4_qsa_test src/reference/qsa_test.cpp)
target_link_libraries(qwen4_qsa_test PRIVATE qwen4_reference)
add_test(NAME qwen4_qsa COMMAND qwen4_qsa_test)
add_executable(qwen4_state_file_test src/model/state_file_test.cpp src/model/state_file.cpp)
target_include_directories(qwen4_state_file_test PRIVATE src)
add_dependencies(qwen4_state_file_test no_exceptions_policy)
add_test(NAME qwen4_state_file COMMAND qwen4_state_file_test)
add_executable(qwen4_checkpoints_test src/runner/checkpoints_test.cpp src/runner/checkpoints.cpp
    src/runner/checkpoint_file.cpp src/model/state_file.cpp)
target_include_directories(qwen4_checkpoints_test PRIVATE src)
add_dependencies(qwen4_checkpoints_test no_exceptions_policy)
add_test(NAME qwen4_checkpoints COMMAND qwen4_checkpoints_test)
add_executable(qwen4_kv_nvfp4_test src/reference/kv_nvfp4_test.cpp)
target_link_libraries(qwen4_kv_nvfp4_test PRIVATE qwen4_reference)
add_test(NAME qwen4_kv_nvfp4 COMMAND qwen4_kv_nvfp4_test)
add_executable(qwen4_check src/reference/check.cpp)
target_link_libraries(qwen4_check PRIVATE qwen4_reference)
add_executable(dflash2_check src/reference/dflash2/check.cpp)
target_link_libraries(dflash2_check PRIVATE zero_dflash2_reference qwen4_reference)
# DFlash 2 drafter kernels on Level Zero, each against the CPU reference.
zero_ze_kernel(dflash2_conv_ze)
add_executable(dflash2_ze_conv_test src/dflash2/ze_conv_test.cpp)
target_link_libraries(dflash2_ze_conv_test PRIVATE zero_dflash2_reference zero_ze)
add_dependencies(dflash2_ze_conv_test ze_kernel_dflash2_conv_ze)
add_test(NAME dflash2_ze_conv COMMAND dflash2_ze_conv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_conv PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_heads_ze)
add_executable(dflash2_ze_heads_test src/dflash2/ze_heads_test.cpp)
target_link_libraries(dflash2_ze_heads_test PRIVATE zero_dflash2_reference zero_ze)
add_dependencies(dflash2_ze_heads_test ze_kernel_dflash2_heads_ze)
add_test(NAME dflash2_ze_heads COMMAND dflash2_ze_heads_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_heads PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_attn_ze)
add_executable(dflash2_ze_attn_test src/dflash2/ze_attn_test.cpp)
target_link_libraries(dflash2_ze_attn_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_attn_test ze_kernel_dflash2_attn_ze)
add_test(NAME dflash2_ze_attn COMMAND dflash2_ze_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_attn PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_select_ze)
add_executable(dflash2_ze_select_test src/dflash2/ze_select_test.cpp)
target_link_libraries(dflash2_ze_select_test PRIVATE zero_dflash2_reference zero_ze)
add_dependencies(dflash2_ze_select_test ze_kernel_dflash2_select_ze)
add_test(NAME dflash2_ze_select COMMAND dflash2_ze_select_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_select PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(ngram_draft)
zero_ze_kernel(dflash2_topk_ze)
zero_ze_kernel(dflash2_topk_merge_ze)
add_executable(dflash2_ze_topk_test src/dflash2/ze_topk_test.cpp)
target_link_libraries(dflash2_ze_topk_test PRIVATE zero_dflash2_reference zero_ze)
add_dependencies(dflash2_ze_topk_test ze_kernel_dflash2_topk_ze ze_kernel_dflash2_topk_merge_ze)
add_test(NAME dflash2_ze_topk COMMAND dflash2_ze_topk_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_topk PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dense_q6k_m8)
zero_ze_kernel(route_log)
zero_ze_kernel(ple_bf16_m)
zero_ze_kernel(ple_bf16_m16)
zero_ze_kernel(moe_q4k_m8)
zero_ze_kernel(hc_up_q6k_m8)
zero_ze_kernel(moe_router_m8)
zero_ze_kernel(dense_proj_q8_m8)
zero_ze_kernel(hc_down_q8_m8)
zero_ze_kernel(moe_iq4xs_m8)
zero_ze_kernel(dense_q5k_m8)
zero_ze_kernel(dense_q5k_m16)
zero_ze_kernel(mtp_join_m_packed)
zero_ze_kernel(mtp_join_m)
zero_ze_kernel(dense_q5k_m16_packed)
add_executable(dflash2_ze_head_test src/dflash2/ze_head_test.cpp)
target_link_libraries(dflash2_ze_head_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_head_test ze_kernel_dense_q6k_m8 ze_kernel_dense_q6k_m)
add_test(NAME dflash2_ze_head COMMAND dflash2_ze_head_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_head PROPERTIES RUN_SERIAL TRUE)
add_library(dflash2_ze STATIC src/dflash2/ze.cpp src/dflash2/ze_pass.cpp)
target_link_libraries(dflash2_ze PUBLIC zero_dflash2 zero_ze)
add_executable(dflash2_ze_draft_test src/dflash2/ze_draft_test.cpp)
target_link_libraries(dflash2_ze_draft_test PRIVATE qwen4_ze)
add_test(NAME dflash2_ze_draft COMMAND dflash2_ze_draft_test)
add_executable(dflash2_ze_test src/dflash2/ze_test.cpp)
target_link_libraries(dflash2_ze_test PRIVATE dflash2_ze zero_dflash2_reference)
add_dependencies(dflash2_ze_test ze_kernel_ple_bf16_batch ze_kernel_hc_norm ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze
  ze_kernel_dflash2_attn_ze ze_kernel_add ze_kernel_swiglu ze_kernel_tap_copy)
add_test(NAME dflash2_ze COMMAND dflash2_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_kv_kl src/reference/kv_kl.cpp)
target_link_libraries(qwen4_kv_kl PRIVATE qwen4_reference)
# `zero` command line: its options, and the chat session.
add_executable(options_test src/cli/options_test.cpp)
target_link_libraries(options_test PRIVATE zero_core)
add_test(NAME options COMMAND options_test)
add_executable(chat_session_test src/cli/chat_session_test.cpp src/cli/chat_session.cpp)
target_link_libraries(chat_session_test PRIVATE zero_core)
add_test(NAME chat_session COMMAND chat_session_test)
add_executable(chat_turn_test src/cli/chat_turn_test.cpp src/cli/chat_session.cpp)
target_link_libraries(chat_turn_test PRIVATE zero_core)
add_test(NAME chat_turn COMMAND chat_turn_test)
add_executable(model_sampler_test src/cli/model_sampler_test.cpp)
target_link_libraries(model_sampler_test PRIVATE zero_core)
add_test(NAME model_sampler COMMAND model_sampler_test)
add_executable(qwen4_sampling_test src/runner/sampling_test.cpp src/runner/sampling.cpp)
target_link_libraries(qwen4_sampling_test PRIVATE zero_ze)
add_dependencies(qwen4_sampling_test ze_kernel_sample ze_kernel_sample_mass ze_kernel_sample_pick_pairs)
add_test(NAME qwen4_sampling COMMAND qwen4_sampling_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_sampling PROPERTIES RUN_SERIAL TRUE)

add_executable(qwen4_verify_selection_test src/speculation/selection_test.cpp)
target_link_libraries(qwen4_verify_selection_test PRIVATE zero_ze)
add_dependencies(qwen4_verify_selection_test ze_kernel_greedy ze_kernel_sample)
add_test(NAME qwen4_verify_selection COMMAND qwen4_verify_selection_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_verify_selection PROPERTIES RUN_SERIAL TRUE)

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
add_executable(qwen4_ze_tokens_test src/runner/tokens_test.cpp src/layers/dense.cpp)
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
add_executable(qwen4_ze_dense_test src/layers/dense_test.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_dense_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_dense_test ze_kernel_dense_iq4xs ze_kernel_dense_q4k ze_kernel_dense_q5k ze_kernel_dense_q6k
  ze_kernel_ple_bf16)
add_test(NAME qwen4_ze_dense COMMAND qwen4_ze_dense_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_dense PROPERTIES RUN_SERIAL TRUE)

# Qwen4 hyper-connections on Level Zero.
foreach(name hc_norm hc_down_q8 hc_mix hc_combine hc_low)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_hc_test src/layers/hc_test.cpp src/layers/hc.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_hc_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_test ze_kernel_hc_norm ze_kernel_hc_down_q8 ze_kernel_hc_mix ze_kernel_hc_combine
  ze_kernel_dense_proj_q8 ze_kernel_dense_q6k ze_kernel_hc_up_q6k ze_kernel_dense_q5k ze_kernel_hc_low)
add_test(NAME qwen4_ze_hc COMMAND qwen4_ze_hc_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc PROPERTIES RUN_SERIAL TRUE)
# The batched hyper-connection passes fused for prefill: the norm against hc_norm + f16_pack, the
# up projection and mix against the CPU reference.
foreach(name hc_norm_f16 hc_up_mix_batch hc_up_mix_batch16 hc_combine_norm)
  zero_ze_kernel(${name})
endforeach()
foreach(name hc_norm_f16_tile32 hc_combine_norm_tile32 dense_q8_f16_tile32)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_hc_batch_test src/layers/hc_batch_test.cpp)
target_link_libraries(qwen4_ze_hc_batch_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_batch_test ze_kernel_hc_norm ze_kernel_f16_pack ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch
  ze_kernel_hc_combine ze_kernel_hc_combine_norm)
add_test(NAME qwen4_ze_hc_batch COMMAND qwen4_ze_hc_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc_batch PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_hc_layout_test src/layers/hc_layout_test.cpp)
target_link_libraries(qwen4_ze_hc_layout_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_layout_test ze_kernel_hc_up_mix_batch ze_kernel_hc_up_mix_batch16)
add_test(NAME qwen4_ze_hc_layout COMMAND qwen4_ze_hc_layout_test
  ${CMAKE_CURRENT_BINARY_DIR}/ze ${CMAKE_CURRENT_BINARY_DIR}/ze 16 32 hc_up_mix_batch16)
set_tests_properties(qwen4_ze_hc_layout PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_hc_tiled_test src/layers/hc_tiled_test.cpp)
target_link_libraries(qwen4_ze_hc_tiled_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_tiled_test ze_kernel_hc_norm_f16 ze_kernel_dense_q8_f16 ze_kernel_hc_combine_norm
  ze_kernel_hc_norm_f16_tile32 ze_kernel_dense_q8_f16_tile32 ze_kernel_hc_combine_norm_tile32)
add_test(NAME qwen4_ze_hc_tiled COMMAND qwen4_ze_hc_tiled_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc_tiled PROPERTIES RUN_SERIAL TRUE)

# DFlash 2 taps: a window's mixed rows into the drafter's per-position ring.
zero_ze_kernel(tap_copy)
add_executable(qwen4_ze_tap_test src/speculation/tap_test.cpp)
target_link_libraries(qwen4_ze_tap_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_tap_test ze_kernel_tap_copy)
add_test(NAME qwen4_ze_tap COMMAND qwen4_ze_tap_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_tap PROPERTIES RUN_SERIAL TRUE)
# Qwen4 gated delta-net layer on Level Zero.
zero_ze_kernel(gdn_out_sigmoid)
add_executable(qwen4_ze_gdn_test src/layers/gdn_test.cpp src/layers/gdn.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_gdn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_gdn_test ze_kernel_gdn_out_sigmoid ze_kernel_dense_q5k ze_kernel_dense_proj_q8
  ze_kernel_conv ze_kernel_gdn)
add_test(NAME qwen4_ze_gdn COMMAND qwen4_ze_gdn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_gdn PROPERTIES RUN_SERIAL TRUE)

# Qwen4 attention layer on Level Zero.
zero_ze_kernel(attn_g8)
# Qwen4 sparse attention (QSA).
foreach(name qsa_keys qsa_score qsa_select attn_qsa attn_prep_nvfp4 attn_g8_nvfp4 attn_qsa_nvfp4 qsa_keys_nvfp4
    qsa_score_nvfp4 qsa_score_nvfp4_pair)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_qsa_test src/layers/qsa_test.cpp)
target_link_libraries(qwen4_ze_qsa_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_test ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_attn_g8)
add_test(NAME qwen4_ze_qsa COMMAND qwen4_ze_qsa_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_qsa_fp8_test src/layers/qsa_fp8_test.cpp)
target_link_libraries(qwen4_ze_qsa_fp8_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_fp8_test ze_kernel_qsa_keys_nvfp4 ze_kernel_qsa_score_nvfp4)
add_test(NAME qwen4_ze_qsa_fp8 COMMAND qwen4_ze_qsa_fp8_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa_fp8 PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_qsa_pair_test src/layers/qsa_pair_test.cpp)
target_link_libraries(qwen4_ze_qsa_pair_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_pair_test ze_kernel_qsa_score_nvfp4 ze_kernel_qsa_score_nvfp4_pair ze_kernel_qsa_select)
add_test(NAME qwen4_ze_qsa_pair COMMAND qwen4_ze_qsa_pair_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa_pair PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_test src/layers/kv_test.cpp)
target_link_libraries(qwen4_ze_kv_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_test ze_kernel_attn_prep ze_kernel_attn_prep_nvfp4)
add_test(NAME qwen4_ze_kv COMMAND qwen4_ze_kv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_attn_test src/layers/kv_attn_test.cpp)
target_link_libraries(qwen4_ze_kv_attn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_attn_test ze_kernel_attn_g8_nvfp4 ze_kernel_attn_qsa_nvfp4)
add_test(NAME qwen4_ze_kv_attn COMMAND qwen4_ze_kv_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv_attn PROPERTIES RUN_SERIAL TRUE)
# attn_g8_nvfp4.cl and attn_qsa_nvfp4.cl must be what the generator makes of their shared body.
add_test(NAME attn_nvfp4_generated COMMAND sh ${CMAKE_SOURCE_DIR}/scripts/gen_attn_nvfp4.sh --check)
add_executable(qwen4_ze_attn_merge_test src/layers/attn_merge_test.cpp)
target_link_libraries(qwen4_ze_attn_merge_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_attn_merge_test ze_kernel_attn_merge ze_kernel_attn_merge_live)
add_test(NAME qwen4_ze_attn_merge COMMAND qwen4_ze_attn_merge_test
  ${CMAKE_CURRENT_BINARY_DIR}/ze ${CMAKE_CURRENT_BINARY_DIR}/ze attn_merge_live)
set_tests_properties(qwen4_ze_attn_merge PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_attn_test src/layers/attn_test.cpp src/layers/attn.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_attn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_attn_test ze_kernel_attn_g8 ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_ple_bf16
  ze_kernel_dense_q5k_m8 ze_kernel_ple_bf16_m
  ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_dense_proj_q8 ze_kernel_dense_q5k)
add_test(NAME qwen4_ze_attn COMMAND qwen4_ze_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_attn PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_attn_sparse_test src/layers/attn_sparse_test.cpp src/layers/attn.cpp)
target_link_libraries(qwen4_ze_attn_sparse_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_attn_sparse_test ze_kernel_attn_g8 ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_ple_bf16
  ze_kernel_dense_q5k_m8 ze_kernel_ple_bf16_m
  ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_dense_proj_q8 ze_kernel_dense_q5k)
add_test(NAME qwen4_ze_attn_sparse COMMAND qwen4_ze_attn_sparse_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_attn_sparse PROPERTIES RUN_SERIAL TRUE)

# Qwen4 mixture of experts on Level Zero.
foreach(name moe_iq4xs moe_q4k moe_router_block moe_top moe_sum hc_up_q6k moe_q5k mtp_join mtp_gate moe_group moe_tile_f16 moe_iq4xs_f16 moe_q4k_f16 f16_pack dense_q5k_f16 dense_q8_f16 moe_router_batch ple_bf16_batch ple_bf16_wide)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_moe_q4k_test src/layers/moe_q4k_test.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_moe_q4k_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_moe_q4k_test ze_kernel_moe_q4k)
add_test(NAME qwen4_ze_moe_q4k COMMAND qwen4_ze_moe_q4k_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_moe_q4k PROPERTIES RUN_SERIAL TRUE)

add_executable(qwen4_ze_moe_test src/layers/moe_test.cpp src/layers/moe.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_moe_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_moe_test ze_kernel_moe_iq4xs ze_kernel_moe_q4k ze_kernel_moe_router_block ze_kernel_moe_top
  ze_kernel_moe_sum ze_kernel_dense_proj_q8 ze_kernel_swiglu ze_kernel_dense_q5k ze_kernel_moe_q5k)
add_test(NAME qwen4_ze_moe COMMAND qwen4_ze_moe_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_moe PROPERTIES RUN_SERIAL TRUE)
# The MTP block on Level Zero.
add_executable(qwen4_ze_draft_test src/speculation/draft_test.cpp)
target_link_libraries(qwen4_ze_draft_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_draft_test ze_kernel_mtp_join)
add_test(NAME qwen4_ze_draft COMMAND qwen4_ze_draft_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_draft_gate_test src/speculation/draft_gate_test.cpp src/speculation/draft_gate.cpp src/speculation/draft_rule.cpp)
target_link_libraries(qwen4_ze_draft_gate_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_draft_gate_test ze_kernel_mtp_gate ze_kernel_add)
add_test(NAME qwen4_ze_draft_gate COMMAND qwen4_ze_draft_gate_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft_gate PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_test src/layers/group_test.cpp)
target_link_libraries(qwen4_ze_group_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_test ze_kernel_moe_group)
add_test(NAME qwen4_ze_group COMMAND qwen4_ze_group_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_moe_joint_test src/layers/moe_joint_test.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_moe_joint_test PRIVATE qwen4_reference zero_ze)
zero_ze_kernel(moe_iq4xs_joint)
add_dependencies(qwen4_ze_moe_joint_test ze_kernel_moe_group ze_kernel_moe_tile_f16
  ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16 ze_kernel_moe_iq4xs_joint)
add_test(NAME qwen4_ze_moe_joint COMMAND qwen4_ze_moe_joint_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_moe_joint PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_experts_test src/layers/group_experts_test.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_group_experts_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_experts_test ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16
  ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch ze_kernel_ple_bf16_wide)
add_test(NAME qwen4_ze_group_experts COMMAND qwen4_ze_group_experts_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group_experts PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_dense_q5k_pipeline_test src/layers/dense_q5k_pipeline_test.cpp)
target_link_libraries(qwen4_ze_dense_q5k_pipeline_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_dense_q5k_pipeline_test ze_kernel_f16_pack ze_kernel_dense_q5k_f16
  ze_kernel_f16_pack_tiled ze_kernel_dense_q5k_f16_tiled)
add_test(NAME qwen4_ze_dense_q5k_pipeline COMMAND qwen4_ze_dense_q5k_pipeline_test
  ${CMAKE_CURRENT_BINARY_DIR}/ze ${CMAKE_CURRENT_BINARY_DIR}/ze dense_q5k_f16_tiled)
set_tests_properties(qwen4_ze_dense_q5k_pipeline PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_dense_q5k_batch_test src/layers/dense_q5k_batch_test.cpp)
target_link_libraries(qwen4_ze_dense_q5k_batch_test PRIVATE qwen4_reference zero_ze)
zero_ze_kernel(f16_pack_tiled)
zero_ze_kernel(dense_q5k_f16_tiled)
add_dependencies(qwen4_ze_dense_q5k_batch_test ze_kernel_f16_pack ze_kernel_dense_q5k_f16
  ze_kernel_f16_pack_tiled ze_kernel_dense_q5k_f16_tiled)
add_test(NAME qwen4_ze_dense_q5k_batch COMMAND qwen4_ze_dense_q5k_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_dense_q5k_batch PROPERTIES RUN_SERIAL TRUE)

# Qwen4 engram input, token embedding and output head on Level Zero.
add_executable(qwen4_ze_ple_batch_test src/layers/ple_batch_test.cpp)
target_link_libraries(qwen4_ze_ple_batch_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_ple_batch_test ze_kernel_hc_norm ze_kernel_ple_gate ze_kernel_ple_conv
  ze_kernel_ple_conv_m ze_kernel_ple_accept)
add_test(NAME qwen4_ze_ple_batch COMMAND qwen4_ze_ple_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_ple_batch PROPERTIES RUN_SERIAL TRUE)
foreach(name embed_q5k ple_decode ple_bf16 ple_gate ple_conv)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_input_batch_test src/layers/input_batch_test.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_input_batch_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_input_batch_test ze_kernel_embed_q5k ze_kernel_ple_decode)
add_test(NAME qwen4_ze_input_batch COMMAND qwen4_ze_input_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_input_batch PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_ple_test src/layers/ple_test.cpp src/layers/ple.cpp)
target_link_libraries(qwen4_ze_ple_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_ple_test ze_kernel_ple_decode ze_kernel_ple_bf16 ze_kernel_ple_gate ze_kernel_ple_conv
  ze_kernel_hc_norm)
add_executable(qwen4_ze_head_test src/layers/head_test.cpp src/layers/head.cpp src/layers/hc.cpp
  src/layers/dense.cpp)
target_link_libraries(qwen4_ze_head_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_head_test ze_kernel_embed_q5k ze_kernel_dense_q6k ze_kernel_greedy ze_kernel_hc_norm
  ze_kernel_dense_proj_q8 ze_kernel_hc_down_q8 ze_kernel_hc_mix ze_kernel_hc_combine ze_kernel_hc_up_q6k)
add_executable(qwen4_ze_screen_test src/layers/screen_test.cpp src/layers/screen.cpp src/layers/dense.cpp)
target_link_libraries(qwen4_ze_screen_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_screen_test ze_kernel_q8_pack ze_kernel_screen ze_kernel_greedy ze_kernel_dense_q6k
  ze_kernel_dense_q6k_screened)
foreach(name ple head screen)
  add_test(NAME qwen4_ze_${name} COMMAND qwen4_ze_${name}_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
  set_tests_properties(qwen4_ze_${name} PROPERTIES RUN_SERIAL TRUE)
endforeach()

# The whole Qwen4 trunk on Level Zero.
add_library(qwen4_ze STATIC src/runner/ze.cpp src/runner/state.cpp src/model/state_file.cpp src/runner/checkpoints.cpp
  src/runner/grammar.cpp src/runner/grammar_runtime.cpp
    src/runner/checkpoint_file.cpp src/core/memory.cpp src/runner/record.cpp src/runner/sampling.cpp src/runner/weights.cpp src/runner/upload.cpp src/layers/dense.cpp
  src/layers/hc.cpp src/layers/gdn.cpp src/layers/attn.cpp src/layers/moe.cpp src/layers/ple.cpp
  src/layers/head.cpp src/runner/prefill.cpp src/runner/prefill_record.cpp src/speculation/draft.cpp
  src/speculation/mtp_prefill.cpp src/speculation/mtp_cache.cpp
  src/speculation/taps.cpp src/speculation/verify.cpp src/speculation/verify_record.cpp src/speculation/speculate.cpp src/layers/screen.cpp
  src/speculation/draft_rule.cpp src/speculation/draft_gate.cpp src/dflash2/ze_draft.cpp src/speculation/dflash.cpp src/speculation/ngram.cpp)
target_link_libraries(qwen4_ze PUBLIC zero_core zero_ze dflash2_ze)
add_dependencies(qwen4_ze ze_kernel_grammar_prefix ze_kernel_grammar_mask ze_kernel_grammar_commit)
add_dependencies(qwen4_ze ze_kernel_dense_q6k_m8 ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze ze_kernel_dflash2_attn_ze ze_kernel_dflash2_select_ze
  ze_kernel_dflash2_topk_ze ze_kernel_dflash2_topk_merge_ze ze_kernel_sample ze_kernel_sample_mass ze_kernel_sample_pick_pairs ze_kernel_greedy ze_kernel_swiglu ze_kernel_conv ze_kernel_gdn
  ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_attn_merge_live ze_kernel_dense_proj_q8 ze_kernel_q8_pack ze_kernel_q8_xmx
  ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16 ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch ze_kernel_ple_bf16_wide
  ze_kernel_f16_pack_tiled ze_kernel_dense_q5k_f16_tiled ze_kernel_moe_iq4xs_joint
  ze_kernel_hc_norm_f16_tile32 ze_kernel_dense_q8_f16_tile32 ze_kernel_hc_combine_norm_tile32
  ze_kernel_dense_q5k ze_kernel_moe_q5k ze_kernel_hc_low ze_kernel_mtp_join ze_kernel_mtp_join_m ze_kernel_mtp_join_m_packed ze_kernel_dense_q5k_m ze_kernel_dense_q5k_m8 ze_kernel_dense_q5k_m16 ze_kernel_dense_q5k_m16_packed ze_kernel_ple_bf16_m16 ze_kernel_dense_q6k_m
  ze_kernel_hc_down_q8_m ze_kernel_hc_up_q6k_m ze_kernel_dense_proj_q8_m ze_kernel_gdn_accept ze_kernel_ple_conv_m
  ze_kernel_ple_accept ze_kernel_conv_commit ze_kernel_moe_router_m ze_kernel_screen ze_kernel_dense_q6k_screened
  ze_kernel_moe_iq4xs_m ze_kernel_moe_q4k_m ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch ze_kernel_hc_up_mix_batch16 ze_kernel_hc_combine_norm
  ze_kernel_tap_copy ze_kernel_mtp_gate ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_score_nvfp4_pair ze_kernel_qsa_select ze_kernel_attn_qsa ze_kernel_route_log ze_kernel_ple_bf16_m ze_kernel_ngram_draft)
add_executable(qwen4_ze_qsa_pair_check src/runner/qsa_pair_check.cpp)
target_link_libraries(qwen4_ze_qsa_pair_check PRIVATE qwen4_ze qwen4_reference)
add_executable(qwen4_ze_check src/runner/check.cpp)
target_link_libraries(qwen4_ze_check PRIVATE qwen4_ze qwen4_reference)
add_executable(qwen4_ze_weights_test src/runner/weights_test.cpp)
target_link_libraries(qwen4_ze_weights_test PRIVATE qwen4_ze)
add_test(NAME qwen4_ze_weights COMMAND qwen4_ze_weights_test)
set_tests_properties(qwen4_ze_weights PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kernel_test src/runner/kernel_test.cpp)
target_link_libraries(qwen4_ze_kernel_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_kernel_test ze_kernel_add)
add_test(NAME qwen4_ze_kernel COMMAND qwen4_ze_kernel_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kernel PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_state_test src/runner/state_test.cpp)
target_link_libraries(qwen4_state_test PRIVATE zero_core)
add_test(NAME qwen4_state COMMAND qwen4_state_test)
add_executable(qwen4_ze_prefill_test src/runner/prefill_test.cpp)
target_link_libraries(qwen4_ze_prefill_test PRIVATE qwen4_ze)
add_test(NAME qwen4_ze_prefill COMMAND qwen4_ze_prefill_test)
add_executable(qwen4_ze_mtp_prefill_test src/speculation/mtp_prefill_test.cpp)
target_link_libraries(qwen4_ze_mtp_prefill_test PRIVATE qwen4_ze)
add_dependencies(qwen4_ze_mtp_prefill_test ze_kernel_tap_copy)
add_test(NAME qwen4_ze_mtp_prefill COMMAND qwen4_ze_mtp_prefill_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_mtp_prefill PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_mtp_tile_test src/speculation/mtp_tile_test.cpp)
target_link_libraries(qwen4_ze_mtp_tile_test PRIVATE qwen4_ze qwen4_reference)
add_dependencies(qwen4_ze_mtp_tile_test ze_kernel_dense_q5k_m16 ze_kernel_ple_bf16_m16 ze_kernel_mtp_join_m)
add_test(NAME qwen4_ze_mtp_tile COMMAND qwen4_ze_mtp_tile_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_mtp_tile PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_mtp_prefill_check src/speculation/mtp_prefill_check.cpp)
target_link_libraries(qwen4_ze_mtp_prefill_check PRIVATE qwen4_ze)


# The check harness refuses bad arguments before it opens a model.
set(zero_check_args qwen4_ze_check /nonexistent /nonexistent /nonexistent)
zero_refuses(qwen4_ze_check_temp_nan "bad --temp" ${zero_check_args} --temp nan)
zero_refuses(qwen4_ze_check_temp_inf "bad --temp" ${zero_check_args} --temp inf)
add_test(NAME qwen4_ze_check_temp_empty COMMAND ${zero_check_args} --temp "")  # not through the function, which drops ""
set_tests_properties(qwen4_ze_check_temp_empty PROPERTIES PASS_REGULAR_EXPRESSION "bad --temp")
zero_refuses(qwen4_ze_check_ngram "not a number" ${zero_check_args} --ngram -5)
zero_refuses(qwen4_ze_check_missing "--layers needs a value" ${zero_check_args} --layers)
zero_refuses(qwen4_ze_check_unknown "unknown option --no-such" ${zero_check_args} --no-such)
zero_refuses(qwen4_ze_check_none "--speculate needs a count" ${zero_check_args} --speculate 0 1)
zero_refuses(qwen4_ze_check_prompt "--speculate needs a prompt" ${zero_check_args} --speculate 10 --text x)
zero_refuses(qwen4_ze_check_state_head "bad ZERO_STATE_HEAD" ${zero_check_args} --state --text x)
set_tests_properties(qwen4_ze_check_state_head PROPERTIES ENVIRONMENT "ZERO_STATE_HEAD=300abc")
add_executable(qwen4_ze_taps_check src/speculation/taps_check.cpp)
target_link_libraries(qwen4_ze_taps_check PRIVATE qwen4_ze qwen4_reference)
add_executable(qwen4_ze_dflash_check src/speculation/dflash_check.cpp)
target_link_libraries(qwen4_ze_dflash_check PRIVATE qwen4_ze zero_dflash2_reference qwen4_reference)
add_executable(qwen4_ze_dflash_accept src/speculation/dflash_accept.cpp)
target_link_libraries(qwen4_ze_dflash_accept PRIVATE qwen4_ze)
target_link_libraries(zero PRIVATE qwen4_ze)

add_executable(ngram_ze_test src/speculation/ngram_ze_test.cpp)
target_link_libraries(ngram_ze_test PRIVATE zero_ze)
add_dependencies(ngram_ze_test ze_kernel_ngram_draft)
add_test(NAME ngram_ze COMMAND ngram_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ngram_ze PROPERTIES RUN_SERIAL TRUE)

# `zero bench` option parsing, report formatting and model metadata.
add_executable(inference_bench_test src/bench/inference_bench_test.cpp)
target_link_libraries(inference_bench_test PRIVATE zero_core)
add_test(NAME inference_bench COMMAND inference_bench_test)
add_executable(inference_bench_metadata_test src/bench/metadata_test.cpp)
target_link_libraries(inference_bench_metadata_test PRIVATE zero_core simdjson)
add_test(NAME inference_bench_metadata COMMAND inference_bench_metadata_test)
add_test(NAME inference_bench_help COMMAND zero bench --help)
add_test(NAME inference_bench_invalid_options COMMAND zero bench --model missing.gguf -ub 65)
set_tests_properties(inference_bench_invalid_options PROPERTIES WILL_FAIL TRUE)
# The model command reports why a model cannot run, also when an option value looks like --model.
add_test(NAME model_command_errors COMMAND zero --prompt --model --model missing.gguf --ple missing)
set_tests_properties(model_command_errors PROPERTIES PASS_REGULAR_EXPRESSION "missing[.]gguf")

# Device-free unit gates, one process per gate.
add_executable(engine_tests src/core/engine_tests_main.cpp src/core/status_test.cpp src/format/gguf_test.cpp src/text/tokenizer_test.cpp
  src/format/q8_codec_test.cpp src/cli/model_chat_test.cpp src/format/safetensors_test.cpp)
target_link_libraries(engine_tests PRIVATE zero_core)
add_test(NAME engine_tests COMMAND engine_tests)
foreach(gate IN ITEMS gguf tokenizer q8_codec model_chat safetensors)
  add_test(NAME ${gate} COMMAND engine_tests ${gate})
endforeach()
set_tests_properties(gguf tokenizer PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR})
add_executable(read_ahead_test src/format/read_ahead_test.cpp)
target_link_libraries(read_ahead_test PRIVATE zero_core)
add_test(NAME read_ahead COMMAND read_ahead_test)
add_executable(parallel_test src/core/parallel_test.cpp)
target_link_libraries(parallel_test PRIVATE zero_core)
add_test(NAME parallel COMMAND parallel_test)
foreach(unit IN ITEMS loading_progress file_read startup_trace dispatch_trace)
  add_executable(${unit}_test src/core/${unit}_test.cpp)
  target_link_libraries(${unit}_test PRIVATE zero_core)
  add_test(NAME ${unit} COMMAND ${unit}_test)
endforeach()

include(cmake/TestRuntime.cmake)

# zero loads its kernels from ze/ next to it at run time: building it alone must assemble every one.
get_property(ze_kernels GLOBAL PROPERTY zero_ze_kernels)
add_dependencies(zero ${ze_kernels})

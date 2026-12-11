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
find_package(Vulkan REQUIRED)
find_package(Threads REQUIRED)
find_program(GLSLC glslc)
if(NOT GLSLC)
  find_program(GLSLC glslangValidator)
endif()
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
# Vulkan's {sType} initialization deliberately zeroes the remaining members.
# Keep aggregate initializer diagnostics enabled for the other project sources.
set_property(SOURCE
  src/bench_main.cpp src/gpu_cache.cpp src/gpu_cache_query.cpp src/gpu_cache_test.cpp
  src/moe_megakernel_test.cpp src/non_moe_gpu.cpp src/nvfp4_codec_test.cpp src/nvfp4_gpu.cpp
  src/q4k_codec_test.cpp src/vk_buffer.cpp src/vk_buffer_arena.cpp src/vk_buffer_plan.cpp
  src/vk_device.cpp src/vk_device_cache.cpp src/vk_device_test.cpp src/vk_pipeline.cpp
  src/vk_staging.cpp src/weight_repack.cpp src/weight_repack_commands.cpp src/xmx_nvfp4_test.cpp
  APPEND PROPERTY COMPILE_OPTIONS -Wno-missing-field-initializers)
add_library(zero_core src/vk_device.cpp src/vk_buffer.cpp src/vk_buffer_arena.cpp src/weight_repack.cpp src/vk_pipeline.cpp src/vk_subgroup.cpp src/q4k_codec.cpp src/nvfp4_codec.cpp src/nvfp4_moe_reference.cpp src/moe_reference.cpp src/gguf.cpp)
add_dependencies(zero_core no_exceptions_policy)
target_sources(zero_core PRIVATE src/kv_cache.cpp)
target_sources(zero_core PRIVATE src/gpu_state_lifecycle.cpp)
add_executable(gpu_state_lifecycle_test src/gpu_state_lifecycle_test.cpp)
target_link_libraries(gpu_state_lifecycle_test PRIVATE zero_core)
add_test(NAME gpu_state_lifecycle COMMAND gpu_state_lifecycle_test)
set_tests_properties(gpu_state_lifecycle PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(kv_cache_test src/kv_cache_test.cpp)
target_link_libraries(kv_cache_test PRIVATE zero_core)
add_test(NAME kv_cache COMMAND kv_cache_test)
set_tests_properties(kv_cache PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_sources(zero_core PRIVATE src/vk_validation.cpp)
target_sources(zero_core PRIVATE src/xmx_decode_screen.cpp)
target_sources(zero_core PRIVATE src/xmx_decode_record.cpp)
target_sources(zero_core PRIVATE src/xmx_decode_weights.cpp)
target_sources(zero_core PRIVATE src/xmx_decode_real_weights.cpp)
target_sources(zero_core PRIVATE src/xmx_decode_replay.cpp)
add_executable(xmx_decode_replay_test src/xmx_decode_replay_test.cpp)
target_link_libraries(xmx_decode_replay_test PRIVATE zero_core)
add_test(NAME xmx_decode_replay COMMAND xmx_decode_replay_test)
target_sources(zero_core PRIVATE src/model_weight_scales.cpp)
target_sources(zero_core PRIVATE src/model_moe_capture.cpp)
target_sources(zero_core PRIVATE src/model_head_capture.cpp)
target_sources(zero_core PRIVATE src/int8_activation_planes.cpp)
target_sources(zero_core PRIVATE src/q8_head_weights.cpp)
target_sources(zero_core PRIVATE src/q2_head_proxy.cpp)
add_executable(mtp_window_test src/mtp_window_test.cpp)
target_link_libraries(mtp_window_test PRIVATE zero_core)
add_test(NAME mtp_window COMMAND mtp_window_test)
target_sources(zero_core PRIVATE src/q2_head_gpu.cpp)
target_sources(zero_core PRIVATE src/q2_head_select.cpp)
add_executable(q2_head_proxy_test src/q2_head_proxy_test.cpp)
target_link_libraries(q2_head_proxy_test PRIVATE zero_core)
add_test(NAME q2_head_proxy COMMAND q2_head_proxy_test)
add_executable(q2_head_select_test src/q2_head_select_test.cpp)
add_executable(q2_head_select_bench src/q2_head_select_bench.cpp)
target_link_libraries(q2_head_select_bench PRIVATE zero_core)
target_link_libraries(q2_head_select_test PRIVATE zero_core)
add_test(NAME q2_head_select COMMAND q2_head_select_test)
set_tests_properties(q2_head_select PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(q2_head_gpu_test src/q2_head_gpu_test.cpp)
target_link_libraries(q2_head_gpu_test PRIVATE zero_core)
add_test(NAME q2_head_gpu COMMAND q2_head_gpu_test)
add_executable(q2_head_gpu_screen src/q2_head_gpu_screen.cpp)
target_link_libraries(q2_head_gpu_screen PRIVATE zero_core)
set_tests_properties(q2_head_gpu PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q2_head_proxy_screen src/q2_head_proxy_screen.cpp)
target_link_libraries(q2_head_proxy_screen PRIVATE zero_core)
add_executable(mtp_head_capture src/mtp_head_capture.cpp)
target_link_libraries(mtp_head_capture PRIVATE zero_core)
target_sources(zero_core PRIVATE src/q8_int8_screen.cpp)
target_sources(zero_core PRIVATE src/q8_int8_head.cpp)
target_sources(zero_core PRIVATE src/q8_int8_batch.cpp)
target_sources(zero_core PRIVATE src/q8_head_stream.cpp)
add_executable(q8_head_stream_test src/q8_head_stream_test.cpp)
add_executable(q8_int8_nonfinite_test src/q8_int8_nonfinite_test.cpp)
target_link_libraries(q8_int8_nonfinite_test PRIVATE zero_core)
add_test(NAME q8_int8_nonfinite COMMAND q8_int8_nonfinite_test)
set_tests_properties(q8_int8_nonfinite PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q8_head_stream_bench src/q8_head_stream_bench.cpp)
target_link_libraries(q8_head_stream_bench PRIVATE zero_core)
add_executable(q8_head_tuning_bench src/q8_head_tuning_bench.cpp)
target_link_libraries(q8_head_tuning_bench PRIVATE zero_core)
target_link_libraries(q8_head_stream_test PRIVATE zero_core)
add_test(NAME q8_head_stream COMMAND q8_head_stream_test)
set_tests_properties(q8_head_stream PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_sources(zero_core PRIVATE src/q8_int8_batch_prepare.cpp)
target_sources(zero_core PRIVATE src/model_gpu_int8_head.cpp)
add_executable(q8_int8_batch_test src/q8_int8_batch_test.cpp)
add_executable(q8_int8_batch_production_test src/q8_int8_batch_production_test.cpp)
target_link_libraries(q8_int8_batch_production_test PRIVATE zero_core)
add_test(NAME q8_int8_batch_production COMMAND q8_int8_batch_production_test)
set_tests_properties(q8_int8_batch_production PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q8_int8_batch_prepare_test src/q8_int8_batch_prepare_test.cpp)
target_link_libraries(q8_int8_batch_prepare_test PRIVATE zero_core)
add_test(NAME q8_int8_batch_prepare COMMAND q8_int8_batch_prepare_test)
set_tests_properties(q8_int8_batch_prepare PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q8_int8_batch_bench src/q8_int8_batch_bench.cpp)
target_link_libraries(q8_int8_batch_bench PRIVATE zero_core)
target_link_libraries(q8_int8_batch_test PRIVATE zero_core)
add_test(NAME q8_int8_batch COMMAND q8_int8_batch_test)
set_tests_properties(q8_int8_batch PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q8_int8_head_test src/q8_int8_head_test.cpp)
add_executable(q8_int8_head_bench src/q8_int8_head_bench.cpp)
target_link_libraries(q8_int8_head_bench PRIVATE zero_core)
target_link_libraries(q8_int8_head_test PRIVATE zero_core)
add_test(NAME q8_int8_head COMMAND q8_int8_head_test)
set_tests_properties(q8_int8_head PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(q8_int8_screen src/q8_int8_screen_cli.cpp)
target_link_libraries(q8_int8_screen PRIVATE zero_core)
add_executable(q8_head_capture src/q8_head_capture.cpp)
target_link_libraries(q8_head_capture PRIVATE zero_core)
add_executable(q8_int8_screen_test src/q8_int8_screen_test.cpp)
target_link_libraries(q8_int8_screen_test PRIVATE zero_core)
add_test(NAME q8_int8_screen COMMAND q8_int8_screen_test)
add_executable(q8_head_weights_test src/q8_head_weights_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(q8_head_weights_test PRIVATE zero_core)
add_test(NAME q8_head_weights COMMAND q8_head_weights_test)
add_executable(int8_activation_planes_test src/int8_activation_planes_test.cpp)
target_link_libraries(int8_activation_planes_test PRIVATE zero_core)
add_test(NAME int8_activation_planes COMMAND int8_activation_planes_test)
add_executable(model_head_capture_test src/model_head_capture_test.cpp)
target_link_libraries(model_head_capture_test PRIVATE zero_core)
add_test(NAME model_head_capture COMMAND model_head_capture_test)
add_executable(model_head_capture_gpu_test src/model_head_capture_gpu_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(model_head_capture_gpu_test PRIVATE zero_core)
add_test(NAME model_head_capture_gpu COMMAND model_head_capture_gpu_test)
set_tests_properties(model_head_capture_gpu PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_sources(zero_core PRIVATE src/mtp_direct_head.cpp)
target_sources(zero_core PRIVATE src/mtp_gpu_proxy.cpp)
target_sources(zero_core PRIVATE src/mtp_markov_state.cpp)
add_executable(mtp_direct_head_test src/mtp_direct_head_test.cpp)
target_link_libraries(mtp_direct_head_test PRIVATE zero_core)
add_test(NAME mtp_direct_head COMMAND mtp_direct_head_test)
set_tests_properties(mtp_direct_head PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_moe_capture_io_test src/model_moe_capture_io_test.cpp)
target_link_libraries(model_moe_capture_io_test PRIVATE zero_core)
add_test(NAME model_moe_capture_io COMMAND model_moe_capture_io_test)
add_executable(routing_normalization_test src/routing_normalization_test.cpp)
add_executable(model_weight_contract_test src/model_weight_contract_test.cpp src/model_runner_test_fixture.cpp)
add_executable(model_metadata_test src/model_metadata_test.cpp src/model_runner_test_fixture.cpp)
add_executable(model_warmup_sampling_test src/model_warmup_sampling_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(model_warmup_sampling_test PRIVATE zero_core)
add_test(NAME model_warmup_sampling COMMAND model_warmup_sampling_test)
set_tests_properties(model_warmup_sampling PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_link_libraries(model_metadata_test PRIVATE zero_core)
add_test(NAME model_metadata COMMAND model_metadata_test)
set_tests_properties(model_metadata PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR})
target_link_libraries(model_weight_contract_test PRIVATE zero_core)
add_test(NAME model_weight_contract COMMAND model_weight_contract_test)
set_tests_properties(model_weight_contract PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_link_libraries(routing_normalization_test PRIVATE zero_core)
add_test(NAME routing_normalization COMMAND routing_normalization_test)
set_tests_properties(routing_normalization PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(xmx_decode_real_weights_test src/xmx_decode_real_weights_test.cpp)
add_executable(model_moe_capture_test src/model_moe_capture_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(model_moe_capture_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_moe_capture_test shaders)
endif()
add_test(NAME model_moe_capture COMMAND model_moe_capture_test)
set_tests_properties(model_moe_capture PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
target_link_libraries(xmx_decode_real_weights_test PRIVATE zero_core)
add_test(NAME xmx_decode_real_weights COMMAND xmx_decode_real_weights_test)
set_tests_properties(xmx_decode_real_weights PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} SKIP_RETURN_CODE 77)
target_sources(zero_core PRIVATE src/xmx_decode_bench_stats.cpp)
add_executable(xmx_decode_bench_stats_test src/xmx_decode_bench_stats_test.cpp)
target_link_libraries(xmx_decode_bench_stats_test PRIVATE zero_core)
add_test(NAME xmx_decode_bench_stats COMMAND xmx_decode_bench_stats_test)
add_executable(xmx_decode_bench src/xmx_decode_bench.cpp src/xmx_decode_bench_fixture.cpp)
target_link_libraries(xmx_decode_bench PRIVATE zero_core)
add_executable(xmx_decode_capture src/xmx_decode_capture.cpp)
target_link_libraries(xmx_decode_capture PRIVATE zero_core)
add_executable(xmx_decode_replay_gpu_test src/xmx_decode_replay_gpu_test.cpp src/xmx_decode_bench_fixture.cpp)
target_link_libraries(xmx_decode_replay_gpu_test PRIVATE zero_core)
add_test(NAME xmx_decode_replay_gpu COMMAND xmx_decode_replay_gpu_test)
set_tests_properties(xmx_decode_replay_gpu PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(xmx_decode_profile src/xmx_decode_profile.cpp src/xmx_decode_bench_fixture.cpp)
target_link_libraries(xmx_decode_profile PRIVATE zero_core)
add_executable(xmx_decode_nonlinear_test src/xmx_decode_nonlinear_test.cpp)
target_link_libraries(xmx_decode_nonlinear_test PRIVATE zero_core)
add_test(NAME xmx_decode_nonlinear COMMAND xmx_decode_nonlinear_test)
set_tests_properties(xmx_decode_nonlinear PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_moe_xmx_decode_test src/model_moe_xmx_decode_test.cpp src/xmx_decode_bench_fixture.cpp)
target_link_libraries(model_moe_xmx_decode_test PRIVATE zero_core)
add_test(NAME model_moe_xmx_decode COMMAND model_moe_xmx_decode_test)
add_test(NAME model_moe_xmx_route_pack COMMAND model_moe_xmx_decode_test --route-pack)
add_test(NAME model_moe_xmx_sparse COMMAND model_moe_xmx_decode_test --sparse)
set_tests_properties(model_moe_xmx_sparse PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
set_tests_properties(model_moe_xmx_route_pack PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
set_tests_properties(model_moe_xmx_decode PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(xmx_decode_screen_test src/xmx_decode_screen_test.cpp)
target_link_libraries(xmx_decode_screen_test PRIVATE zero_core)
add_test(NAME xmx_decode_screen_contract COMMAND xmx_decode_screen_test)
add_executable(xmx_decode_gpu_test src/xmx_decode_gpu_test.cpp)
target_link_libraries(xmx_decode_gpu_test PRIVATE zero_core)
add_test(NAME xmx_decode_gpu_screen COMMAND xmx_decode_gpu_test)
add_test(NAME xmx_decode_gpu_sparse COMMAND xmx_decode_gpu_test 16 128 1 sparse)
add_test(NAME xmx_decode_gpu_sparse_local COMMAND xmx_decode_gpu_test 16 128 1 sparse-local)
set_tests_properties(xmx_decode_gpu_sparse_local PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
set_tests_properties(xmx_decode_gpu_sparse PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
set_tests_properties(xmx_decode_gpu_screen PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
foreach(split IN ITEMS 2 4)
  add_test(NAME xmx_decode_gpu_split${split} COMMAND xmx_decode_gpu_test ${split})
  set_tests_properties(xmx_decode_gpu_split${split} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
endforeach()
foreach(wg IN ITEMS 64 128)
  foreach(split IN ITEMS 1 2 4)
    add_test(NAME xmx_decode_gpu_wg${wg}_split${split} COMMAND xmx_decode_gpu_test ${split} ${wg})
    set_tests_properties(xmx_decode_gpu_wg${wg}_split${split} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
  endforeach()
endforeach()
foreach(wg IN ITEMS 32 64 128)
  foreach(split IN ITEMS 1 2 4)
    add_test(NAME xmx_decode_gpu_wg${wg}_tiles2_split${split} COMMAND xmx_decode_gpu_test ${split} ${wg} 2)
    set_tests_properties(xmx_decode_gpu_wg${wg}_tiles2_split${split} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
  endforeach()
endforeach()
add_executable(xmx_decode_coeff_test src/xmx_decode_coeff_test.cpp)
add_executable(xmx_decode_inactive_rows_test src/xmx_decode_inactive_rows_test.cpp)
add_executable(xmx_decode_fragment_map_test src/xmx_decode_fragment_map_test.cpp)
target_link_libraries(xmx_decode_fragment_map_test PRIVATE zero_core)
add_test(NAME xmx_decode_fragment_map COMMAND xmx_decode_fragment_map_test)
set_tests_properties(xmx_decode_fragment_map PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
target_link_libraries(xmx_decode_inactive_rows_test PRIVATE zero_core)
add_test(NAME xmx_decode_inactive_rows COMMAND xmx_decode_inactive_rows_test)
set_tests_properties(xmx_decode_inactive_rows PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_executable(xmx_decode_route_pack_test src/xmx_decode_route_pack_test.cpp)
target_link_libraries(xmx_decode_route_pack_test PRIVATE zero_core)
add_test(NAME xmx_decode_route_pack COMMAND xmx_decode_route_pack_test)
set_tests_properties(xmx_decode_route_pack PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
target_link_libraries(xmx_decode_coeff_test PRIVATE zero_core)
add_test(NAME xmx_decode_coefficients COMMAND xmx_decode_coeff_test)
set_tests_properties(xmx_decode_coefficients PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
add_custom_target(source_identity
  COMMAND ${CMAKE_COMMAND} -DSOURCE_ROOT=${CMAKE_SOURCE_DIR}
    -DDESTINATION=${CMAKE_BINARY_DIR}/source_identity.hpp -P ${CMAKE_SOURCE_DIR}/cmake/SourceIdentity.cmake
  BYPRODUCTS ${CMAKE_BINARY_DIR}/source_identity.hpp)
add_dependencies(zero_core source_identity)
target_include_directories(zero_core PRIVATE ${CMAKE_BINARY_DIR})
target_sources(zero_core PRIVATE src/nvfp4_gpu.cpp src/nvfp4_real.cpp
  src/kv_cache_type.cpp src/inference_bench.cpp src/inference_bench_options.cpp src/inference_bench_report.cpp
  src/inference_bench_model.cpp
  src/inference_bench_model_info.cpp
  src/gpu_submission_diagnostics.cpp
  src/gpu_cache.cpp src/gpu_cache_query.cpp src/vk_device_cache.cpp src/kernel_cache.cpp
  src/weight_repack_stream.cpp
  src/weight_repack_commands.cpp src/weight_repack_batch.cpp
  src/gguf_pages.cpp
  src/loading_progress.cpp src/terminal.cpp
  src/staging_copy.cpp
  src/vk_staging.cpp
  src/file_read.cpp src/gguf_read.cpp src/staging_read.cpp
  src/vk_buffer_plan.cpp
  src/vk_buffer_reserve.cpp
  src/dispatch_graph.cpp src/dispatch_graph_mermaid.cpp src/dispatch_identity.cpp src/dispatch_analytics.cpp
  src/dispatch_analytics_mermaid.cpp src/spirv_geometry.cpp
  src/dispatch_cache.cpp src/dispatch_cache_mermaid.cpp src/dispatch_traffic_qwen35.cpp
  src/model_graph_capture.cpp src/model_graph_options.cpp src/model_graph_measure.cpp
  src/startup_trace.cpp src/startup_trace_mermaid.cpp src/model_startup_capture.cpp
  src/dispatch_traffic.cpp src/dispatch_traffic_dense.cpp src/dispatch_traffic_attention.cpp src/dispatch_traffic_moe.cpp
  src/tokenizer.cpp src/tokenizer_pretokenize.cpp src/jinja_template.cpp src/jinja_template_time.cpp
  src/jinja_template_request.cpp src/jinja_template_tokens.cpp src/jinja_template_input.cpp src/inkling_chat_reply.cpp src/inkling_chat_template.cpp
  src/non_moe_gpu.cpp src/kernel_alias.cpp src/q8_codec.cpp src/block_reference.cpp
  src/inkling_kernels.cpp src/inkling_tensor_ops.cpp src/inkling_block.cpp
  src/model_runner.cpp src/model_weights.cpp src/model_gpu.cpp src/model_gpu_block.cpp
  src/model_weights_prepare.cpp
  src/model_weights_plan.cpp
  src/model_gpu_depth.cpp src/model_gpu_qkv.cpp src/model_gpu_attention.cpp src/model_gpu_loop.cpp src/model_gpu_loop_decode.cpp
  src/model_gpu_boundary.cpp src/model_gpu_head.cpp src/model_gpu_projections.cpp src/model_gpu_decode_projections.cpp src/model_gpu_embedding.cpp
  src/model_gpu_gqa.cpp
  src/model_gpu_dense.cpp
  src/model_gpu_boundary_route.cpp src/model_gpu_boundary_loop.cpp src/model_gpu_mix_loop.cpp
  src/model_gpu_mix_pair.cpp
  src/model_moe.cpp src/model_moe_routing.cpp src/model_moe_window.cpp src/model_cli.cpp src/model_graph_cli.cpp
  src/model_chat_turns.cpp src/model_chat_loop.cpp src/model_chat_cli.cpp src/model_chat_draft.cpp
  src/model_sampler.cpp
  src/model_hotspots.cpp src/model_hotspots_report.cpp src/model_hotspots_cli.cpp
  src/model_ngram.cpp src/model_sampling.cpp src/model_speculative.cpp
  src/safetensors.cpp src/native_quant.cpp src/native_expert.cpp src/mtp_model.cpp src/mtp_reference.cpp
  src/mtp_kernels.cpp src/mtp_gpu.cpp src/mtp_gpu_record.cpp src/mtp_gpu_weights.cpp
  src/mtp_bench.cpp)
target_link_libraries(zero_core PUBLIC Vulkan::Vulkan PRIVATE simdjson Threads::Threads zero_jinja ${CMAKE_DL_LIBS})
target_compile_definitions(zero_core PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
if(GLSLC)
  foreach(shader IN ITEMS attention_input_pack fused_attention_proj_xmx dense_input_pack dense_prefill_xmx)
    set(shader_optimization)
    # SPIR-V optimization keeps the full 16-token attention tile within 64 GRFs.
    if(shader STREQUAL "fused_attention_proj_xmx")
      set(shader_optimization -O)
    endif()
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3 ${shader_optimization} -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${shader}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      DEPENDS shaders/${shader}.comp shaders/attention_xmx_io.glsl shaders/attention_xmx_tiles.glsl
        shaders/inkling_fp16_parts.glsl shaders/q8_dequant.glsl src/specialization_ids.hpp)
    list(APPEND attention_xmx_shaders ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv)
  endforeach()
  add_custom_target(attention_xmx_shaders DEPENDS ${attention_xmx_shaders})
  foreach(shader IN ITEMS repack_nvfp4_xmx repack_q8_xmx split_q8_dense)
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${shader}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      DEPENDS shaders/${shader}.comp shaders/repack_source.glsl)
    list(APPEND repack_shaders ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv)
  endforeach()
  add_custom_target(weight_repack_shaders DEPENDS ${repack_shaders})
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/moe_megakernel.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/moe_megakernel.comp -o ${CMAKE_CURRENT_BINARY_DIR}/moe_megakernel.spv
    DEPENDS shaders/moe_megakernel.comp shaders/moe_publish_handoff.glsl shaders/q4k_dequant.glsl shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/q4k_decode_test.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/q4k_decode_test.comp -o ${CMAKE_CURRENT_BINARY_DIR}/q4k_decode_test.spv
    DEPENDS shaders/q4k_decode_test.comp shaders/q4k_dequant.glsl)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/nvfp4_decode_test.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/nvfp4_decode_test.comp -o ${CMAKE_CURRENT_BINARY_DIR}/nvfp4_decode_test.spv
    DEPENDS shaders/nvfp4_decode_test.comp shaders/nvfp4_dequant.glsl)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/xmx_nvfp4_test.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/xmx_nvfp4_test.comp -o ${CMAKE_CURRENT_BINARY_DIR}/xmx_nvfp4_test.spv
    DEPENDS shaders/xmx_nvfp4_test.comp)
  add_custom_target(shaders DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/moe_megakernel.spv ${CMAKE_CURRENT_BINARY_DIR}/q4k_decode_test.spv ${CMAKE_CURRENT_BINARY_DIR}/nvfp4_decode_test.spv ${CMAKE_CURRENT_BINARY_DIR}/xmx_nvfp4_test.spv)
  add_dependencies(shaders weight_repack_shaders)
  add_dependencies(shaders attention_xmx_shaders)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_nonlinear.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/xmx_decode_nonlinear.comp -o ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_nonlinear.spv
    DEPENDS shaders/xmx_decode_nonlinear.comp shaders/xmx_decode_nonlinear.glsl src/specialization_ids.hpp)
  foreach(shader IN ITEMS inkling_moe_m1_xmx_global inkling_moe_m1_reduce)
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${shader}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${shader}.spv
      DEPENDS shaders/${shader}.comp shaders/inkling_moe_m1_weights.glsl src/specialization_ids.hpp)
  endforeach()
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_pack.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_M1_INTERLEAVED
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_pack.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_pack.spv
    DEPENDS shaders/inkling_moe_pack.comp shaders/inkling_fp16_parts.glsl src/specialization_ids.hpp)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_m1_xmx.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx.spv
    DEPENDS shaders/inkling_moe_m1_xmx.comp shaders/inkling_moe_m1_weights.glsl shaders/xmx_decode_nonlinear.glsl
      shaders/inkling_moe.glsl src/specialization_ids.hpp)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx_fallback.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_M1_XMX_FALLBACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_gate_decode.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx_fallback.spv
    DEPENDS shaders/inkling_moe_gate_decode.comp shaders/inkling_moe_decode_tile.glsl
      shaders/inkling_packed_dot.glsl shaders/inkling_moe.glsl shaders/q8_dequant.glsl src/specialization_ids.hpp)
  add_custom_target(xmx_decode_screen_shaders DEPENDS
    ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_nonlinear.spv
    ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx_global.spv ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_reduce.spv
    ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_pack.spv
    ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx.spv ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_m1_xmx_fallback.spv)
  add_dependencies(shaders xmx_decode_screen_shaders)
  add_dependencies(routing_normalization_test shaders)
  add_dependencies(model_weight_contract_test shaders)
  add_dependencies(model_warmup_sampling_test shaders)
  add_dependencies(model_head_capture_gpu_test shaders)
  add_dependencies(q8_head_capture shaders)
  add_dependencies(mtp_head_capture shaders)
  add_dependencies(q8_int8_head_test shaders)
  add_dependencies(q8_int8_batch_test shaders)
  add_dependencies(q8_head_stream_test shaders)
  add_dependencies(q2_head_gpu_test shaders)
  add_dependencies(q2_head_gpu_screen shaders)
  add_dependencies(q8_head_stream_bench shaders)
  add_dependencies(q8_head_tuning_bench shaders)
  add_dependencies(q8_int8_batch_production_test shaders)
  add_dependencies(q8_int8_batch_prepare_test shaders)
  add_dependencies(q8_int8_batch_bench shaders)
  add_dependencies(q8_int8_head_bench shaders)
  add_dependencies(mtp_direct_head_test shaders)
  add_dependencies(q2_head_select_test shaders)
  add_dependencies(q2_head_select_bench shaders)
  add_dependencies(model_moe_capture_test shaders)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_route_top8_pack.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_M1_ROUTE_PACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_route_top8.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_route_top8_pack.spv
    DEPENDS shaders/inkling_route_top8.comp shaders/inkling_fp16_parts.glsl shaders/inkling_moe.glsl src/specialization_ids.hpp)
  add_custom_target(xmx_decode_route_pack_shader DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/inkling_route_top8_pack.spv)
  add_dependencies(shaders xmx_decode_route_pack_shader)
  add_dependencies(xmx_decode_route_pack_test shaders)
  add_dependencies(xmx_decode_gpu_test shaders)
  add_dependencies(xmx_decode_nonlinear_test shaders)
  add_dependencies(xmx_decode_bench shaders)
  add_dependencies(xmx_decode_inactive_rows_test shaders)
  add_dependencies(xmx_decode_fragment_map_test shaders)
  add_dependencies(xmx_decode_capture shaders)
  add_dependencies(xmx_decode_replay_gpu_test shaders)
  add_dependencies(xmx_decode_profile shaders)
  add_dependencies(model_moe_xmx_decode_test shaders)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_coefficients.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/xmx_decode_coefficients.comp -o ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_coefficients.spv
    DEPENDS shaders/xmx_decode_coefficients.comp shaders/inkling_moe_m1_weights.glsl src/specialization_ids.hpp)
  add_custom_target(xmx_decode_coefficient_shader DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/xmx_decode_coefficients.spv)
  add_dependencies(shaders xmx_decode_coefficient_shader)
  add_dependencies(xmx_decode_coeff_test shaders)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_simd8_map.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/xmx_int8_simd8_map.comp -o ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_simd8_map.spv
    DEPENDS shaders/xmx_int8_simd8_map.comp shaders/nvfp4_xmx_int8.glsl shaders/nvfp4_dequant.glsl)
  foreach(xmx_format IN ITEMS FP16)
    set(xmx_shader_file moe_xmx_megakernel_fp16.spv)
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${xmx_shader_file}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DXMX_${xmx_format}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/moe_xmx_megakernel.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${xmx_shader_file}
      DEPENDS shaders/moe_xmx_megakernel.comp shaders/moe_publish_handoff.glsl src/nvfp4_activation_layout.hpp shaders/nvfp4_xmx_int8.glsl shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
  endforeach()
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel_int8.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DXMX_INT8
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/moe_xmx_megakernel.comp
      -o ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel_int8.spv
    DEPENDS shaders/moe_xmx_megakernel.comp shaders/moe_publish_handoff.glsl src/nvfp4_activation_layout.hpp shaders/nvfp4_xmx_int8.glsl
      shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
  add_custom_target(xmx_shader DEPENDS
    ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel_fp16.spv
    ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel_int8.spv
    ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_simd8_map.spv)
  add_dependencies(shaders xmx_shader)
  foreach(phase IN ITEMS moe_route moe_route_finalize moe_gate_up moe_down)
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${phase}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${phase}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${phase}.spv
      DEPENDS shaders/${phase}.comp shaders/nvfp4_xmx_int8.glsl shaders/nvfp4_xmx_fp16.glsl
        shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
    list(APPEND phase_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/${phase}.spv)
  endforeach()
  add_custom_target(moe_phase_shaders DEPENDS ${phase_shader_outputs})
  add_dependencies(shaders moe_phase_shaders)
  foreach(kernel IN ITEMS state_clear state_zero_check lm_head_q8 lm_head_q8_decode dense_proj dense_prefill loop_gate loop_down loop_down_bf16 loop_down_grouped loop_down_qkv_grouped shortconv_gqa block_ops inkling_greedy
                          inkling_router_bf16 inkling_router_top8_bf16 inkling_route_top8 inkling_moe_router inkling_moe_route inkling_moe_gate inkling_moe_down inkling_moe_reduce
                          inkling_moe_gate_decode inkling_moe_gate_decode16 inkling_moe_down_decode packed_nvfp4_test inkling_moe_gate_virtual16 inkling_moe_down_output_virtual16
                          inkling_moe_pack inkling_moe_compact inkling_moe_fallback
                          fused_depth fused_qkv_post fused_qkv_post_decode fused_gqa_output fused_moe_output fused_loop_norm loop_gate_decode loop_gate_prefill
                          fused_attention_boundary fused_moe_route fused_moe_route_parallel fused_attention_proj fused_attention_proj_decode loop_down_qkv
                          inkling_moe_down_output embedding_norm embedding_norm_bf16 lm_head_bf16 fused_gqa_decode
                          fused_boundary_route boundary_loop_down depth_loop_down fused_depth_pair
                          inkling_sample mtp_dense mtp_ops mtp_qk mtp_attention mtp_markov mtp_direct_head mtp_head_confidence xmx_decode_inactive_rows xmx_decode_fragment_map16 q8_int8_head q8_int8_batch q8_int8_batch_prepare q8_head_stream q2_head_score q2_head_select q8_head_rescore)
    unset(kernel_includes)
    if(kernel STREQUAL "lm_head_q8" OR kernel STREQUAL "lm_head_q8_decode" OR kernel STREQUAL "dense_proj" OR kernel STREQUAL "dense_prefill" OR kernel STREQUAL "fused_depth" OR kernel STREQUAL "fused_attention_proj" OR kernel STREQUAL "fused_attention_proj_decode" OR kernel STREQUAL "embedding_norm")
      list(APPEND kernel_includes shaders/q8_dequant.glsl)
    elseif(kernel STREQUAL "shortconv_gqa")
      list(APPEND kernel_includes shaders/gqa_grouped.glsl)
    elseif(kernel STREQUAL "inkling_route_top8" OR kernel MATCHES "^inkling_moe_" OR kernel STREQUAL "fused_moe_route" OR kernel STREQUAL "fused_moe_route_parallel")
      list(APPEND kernel_includes shaders/inkling_moe.glsl shaders/q8_dequant.glsl)
    endif()
    if(kernel MATCHES "^(block_ops|embedding_norm|mtp_ops|fused_depth|fused_loop_norm|fused_attention_boundary)$")
      list(APPEND kernel_includes shaders/rms_sum128.glsl)
    endif()
    if(kernel STREQUAL "fused_depth" OR kernel STREQUAL "fused_attention_boundary" OR kernel STREQUAL "fused_depth_pair")
      list(APPEND kernel_includes shaders/fused_source_rms.glsl)
    endif()
    if(kernel STREQUAL "lm_head_q8" OR kernel STREQUAL "lm_head_q8_decode" OR kernel STREQUAL "lm_head_bf16" OR kernel STREQUAL "inkling_greedy" OR kernel STREQUAL "mtp_markov" OR kernel STREQUAL "mtp_direct_head")
      list(APPEND kernel_includes shaders/greedy_reduce.glsl)
    endif()
    if(kernel STREQUAL "inkling_moe_pack")
      list(APPEND kernel_includes shaders/inkling_fp16_parts.glsl)
    endif()
    if(kernel STREQUAL "fused_attention_proj")
      list(APPEND kernel_includes shaders/fused_attention_prefill.glsl)
    endif()
    if(kernel STREQUAL "inkling_moe_gate" OR kernel STREQUAL "inkling_moe_down" OR
       kernel STREQUAL "inkling_moe_gate_decode" OR kernel STREQUAL "inkling_moe_gate_decode16" OR kernel STREQUAL "inkling_moe_down_decode")
      list(APPEND kernel_includes shaders/inkling_moe_decode_tile.glsl shaders/inkling_packed_dot.glsl)
    elseif(kernel STREQUAL "packed_nvfp4_test")
      list(APPEND kernel_includes shaders/inkling_packed_dot.glsl)
    endif()
    if(kernel STREQUAL "inkling_moe_down_output")
      list(APPEND kernel_includes shaders/nvfp4_down_values.glsl)
    endif()
    if(kernel STREQUAL "boundary_loop_down" OR kernel STREQUAL "depth_loop_down")
      list(APPEND kernel_includes shaders/fused_mix_subgroup.glsl)
    endif()
    if(kernel STREQUAL "fused_boundary_route")
      list(APPEND kernel_includes shaders/inkling_moe.glsl
        shaders/fused_boundary_route_stage.glsl shaders/fused_boundary_router_stage.glsl)
    endif()
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${kernel}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${kernel}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${kernel}.spv
      DEPENDS shaders/${kernel}.comp src/specialization_ids.hpp ${kernel_includes})
    list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/${kernel}.spv)
  endforeach()
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/loop_down_bf16_prefill.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_LOOP_DOWN_PREFILL
      -I${CMAKE_CURRENT_SOURCE_DIR}/src ${CMAKE_CURRENT_SOURCE_DIR}/shaders/loop_down_bf16.comp
      -o ${CMAKE_CURRENT_BINARY_DIR}/loop_down_bf16_prefill.spv
    DEPENDS shaders/loop_down_bf16.comp src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/loop_down_bf16_prefill.spv)
  foreach(kernel IN ITEMS fused_depth fused_depth_pair fused_attention_boundary)
    set(prefill_output ${CMAKE_CURRENT_BINARY_DIR}/${kernel}_prefill.spv)
    add_custom_command(OUTPUT ${prefill_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_PREFILL_RESOURCES
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${kernel}.comp -o ${prefill_output}
      DEPENDS shaders/${kernel}.comp shaders/fused_source_rms.glsl shaders/rms_sum128.glsl
        shaders/q8_dequant.glsl src/specialization_ids.hpp)
    list(APPEND non_moe_shader_outputs ${prefill_output})
  endforeach()
  set(staged_boundary_output ${CMAKE_CURRENT_BINARY_DIR}/fused_attention_boundary_prefill_staged.spv)
  add_custom_command(OUTPUT ${staged_boundary_output}
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_PREFILL_BOUNDARY_STAGED
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/fused_attention_boundary.comp -o ${staged_boundary_output}
    DEPENDS shaders/fused_attention_boundary.comp shaders/fused_source_rms.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${staged_boundary_output})
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/shortconv_gqa_expert_prefill.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_EXPERT_PREFILL
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/shortconv_gqa.comp -o ${CMAKE_CURRENT_BINARY_DIR}/shortconv_gqa_expert_prefill.spv
    DEPENDS shaders/shortconv_gqa.comp shaders/gqa_grouped.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/shortconv_gqa_expert_prefill.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_simd.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_DENSE_PREFILL_SIMD
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/dense_prefill.comp -o ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_simd.spv
    DEPENDS shaders/dense_prefill.comp shaders/q8_dequant.glsl
      src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_simd.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_fallback.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_DENSE_FP32_FALLBACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/dense_prefill.comp -o ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_fallback.spv
    DEPENDS shaders/dense_prefill.comp shaders/q8_dequant.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/dense_prefill_fallback.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_prefill.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_BUCKET_COMPACT
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_compact.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_prefill.spv
    DEPENDS shaders/inkling_moe_compact.comp shaders/inkling_moe_bucket_compact.glsl shaders/inkling_moe.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_prefill.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_gather.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_BUCKET_COMPACT -DINKLING_MOE_GATHER_PACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_compact.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_gather.spv
    DEPENDS shaders/inkling_moe_compact.comp shaders/inkling_moe_bucket_compact.glsl shaders/inkling_moe.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_gather.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gather_pack.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_GATHER_PACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_pack.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gather_pack.spv
    DEPENDS shaders/inkling_moe_pack.comp shaders/inkling_fp16_parts.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gather_pack.spv)
  foreach(window_kernel IN ITEMS compact xmx_down down)
    if(window_kernel STREQUAL "xmx_down")
      set(window_source inkling_moe_xmx)
    elseif(window_kernel STREQUAL "down")
      set(window_source inkling_moe_down)
    else()
      set(window_source inkling_moe_compact)
    endif()
    set(window_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_${window_kernel}_finish.spv)
    add_custom_command(OUTPUT ${window_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_WINDOW_FINISH
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${window_source}.comp -o ${window_output}
      DEPENDS shaders/${window_source}.comp shaders/inkling_moe_window_finish.glsl
        shaders/inkling_moe.glsl shaders/inkling_moe_xmx_nvfp4.glsl
        shaders/inkling_moe_decode_tile.glsl shaders/inkling_packed_dot.glsl
        shaders/q8_dequant.glsl src/specialization_ids.hpp)
    list(APPEND non_moe_shader_outputs ${window_output})
  endforeach()
  foreach(projection IN ITEMS gate down)
    set(xmx_define)
    if(projection STREQUAL "gate")
      set(xmx_define -DXMX_GATE)
    endif()
    set(output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_xmx_${projection}.spv)
    add_custom_command(OUTPUT ${output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 ${xmx_define}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx.comp -o ${output}
      DEPENDS shaders/inkling_moe_xmx.comp shaders/inkling_moe.glsl
        shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp)
    list(APPEND non_moe_shader_outputs ${output})
    set(bucket_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill_bucket_${projection}.spv)
    set(bucket_define)
    if(projection STREQUAL "gate")
      set(bucket_define -DXMX_GATE)
    endif()
    add_custom_command(OUTPUT ${bucket_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 ${bucket_define}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx.comp -o ${bucket_output}
      DEPENDS shaders/inkling_moe_xmx.comp
        shaders/inkling_moe.glsl shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp)
    list(APPEND non_moe_shader_outputs ${bucket_output})
    set(eight_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill8_${projection}.spv)
    add_custom_command(OUTPUT ${eight_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 ${xmx_define}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx_prefill8.comp -o ${eight_output}
      DEPENDS shaders/inkling_moe_xmx_prefill8.comp shaders/inkling_moe_inline_fallback.glsl
        shaders/q8_dequant.glsl shaders/inkling_moe.glsl
        shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp)
    list(APPEND non_moe_shader_outputs ${eight_output})
    set(short_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill4_${projection}.spv)
    add_custom_command(OUTPUT ${short_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 ${xmx_define} -DSHORT_JOBS
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx_prefill8.comp -o ${short_output}
      DEPENDS shaders/inkling_moe_xmx_prefill8.comp shaders/inkling_moe_inline_fallback.glsl
        shaders/q8_dequant.glsl shaders/inkling_moe.glsl
              shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp VERBATIM)
    list(APPEND non_moe_shader_outputs ${short_output})
  endforeach()
  foreach(rows IN ITEMS 8 4 2)
    set(pack_define)
    if(rows EQUAL 2)
      set(pack_define -DSHORT_JOBS -DTINY_JOBS)
    elseif(rows EQUAL 4)
      set(pack_define -DSHORT_JOBS)
    endif()
    set(pack_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill${rows}_gate_pack.spv)
    add_custom_command(OUTPUT ${pack_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DXMX_GATE -DINKLING_MOE_EPILOGUE_PACK ${pack_define}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx_prefill8.comp -o ${pack_output}
      DEPENDS shaders/inkling_moe_xmx_prefill8.comp shaders/inkling_moe_inline_fallback.glsl
        shaders/q8_dequant.glsl shaders/inkling_fp16_parts.glsl
        shaders/inkling_moe.glsl shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp VERBATIM)
    list(APPEND non_moe_shader_outputs ${pack_output})
    set(down_pack_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill${rows}_down_pack.spv)
    add_custom_command(OUTPUT ${down_pack_output}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_EPILOGUE_PACK ${pack_define}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx_prefill8.comp -o ${down_pack_output}
      DEPENDS shaders/inkling_moe_xmx_prefill8.comp shaders/inkling_moe_inline_fallback.glsl
        shaders/q8_dequant.glsl shaders/inkling_fp16_parts.glsl
        shaders/inkling_moe.glsl shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp VERBATIM)
    list(APPEND non_moe_shader_outputs ${down_pack_output})
  endforeach()
  foreach(q8_rows IN ITEMS 8 4 2)
    foreach(q8_projection IN ITEMS gate down)
      set(q8_defines -DINKLING_MOE_EPILOGUE_PACK -DINKLING_MOE_Q8)
      if(q8_rows EQUAL 2)
        list(APPEND q8_defines -DSHORT_JOBS -DTINY_JOBS)
      elseif(q8_rows EQUAL 4)
        list(APPEND q8_defines -DSHORT_JOBS)
      endif()
      if(q8_projection STREQUAL "gate")
        list(APPEND q8_defines -DXMX_GATE)
      endif()
      if(q8_rows EQUAL 8 AND q8_projection STREQUAL "down")
        list(APPEND q8_defines -O)
      endif()
      set(q8_output ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_prefill${q8_rows}_${q8_projection}_q8_pack.spv)
      add_custom_command(OUTPUT ${q8_output}
        COMMAND ${GLSLC} --target-env=vulkan1.3 ${q8_defines} -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
          ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_xmx_prefill8.comp -o ${q8_output}
        DEPENDS shaders/inkling_moe_xmx_prefill8.comp shaders/inkling_moe_inline_fallback.glsl
        shaders/q8_dequant.glsl shaders/inkling_moe.glsl
          shaders/inkling_fp16_parts.glsl
          shaders/inkling_moe_xmx_nvfp4.glsl src/specialization_ids.hpp)
      list(APPEND non_moe_shader_outputs ${q8_output})
    endforeach()
  endforeach()
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gate_pack.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_EPILOGUE_PACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_gate.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gate_pack.spv
    DEPENDS shaders/inkling_moe_gate.comp shaders/inkling_moe.glsl shaders/inkling_fp16_parts.glsl
      shaders/q8_dequant.glsl src/specialization_ids.hpp VERBATIM)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_gate_pack.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_epilogue.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_BUCKET_COMPACT -DINKLING_MOE_GATHER_PACK -DINKLING_MOE_EPILOGUE_PACK
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_compact.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_epilogue.spv
    DEPENDS shaders/inkling_moe_compact.comp shaders/inkling_moe_bucket_compact.glsl shaders/inkling_moe.glsl src/specialization_ids.hpp VERBATIM)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_compact_epilogue.spv)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_fallback_down_pack.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_MOE_DOWN_PACK_FLAGS
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/inkling_moe_fallback.comp -o ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_fallback_down_pack.spv
    DEPENDS shaders/inkling_moe_fallback.comp shaders/inkling_moe.glsl src/specialization_ids.hpp VERBATIM)
  list(APPEND non_moe_shader_outputs ${CMAKE_CURRENT_BINARY_DIR}/inkling_moe_fallback_down_pack.spv)
  set(sliding_projection ${CMAKE_CURRENT_BINARY_DIR}/fused_attention_proj_sliding_decode.spv)
  add_custom_command(OUTPUT ${sliding_projection}
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_SLIDING_PROJECTION
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/fused_attention_proj_decode.comp -o ${sliding_projection}
    DEPENDS shaders/fused_attention_proj_decode.comp shaders/q8_dequant.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${sliding_projection})
  set(staged_q8 ${CMAKE_CURRENT_BINARY_DIR}/lm_head_q8_staged.spv)
  add_custom_command(OUTPUT ${staged_q8}
    COMMAND ${GLSLC} --target-env=vulkan1.3 -DINKLING_BUILD_STAGED_Q8
      -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/lm_head_q8.comp -o ${staged_q8}
    DEPENDS shaders/lm_head_q8.comp shaders/q8_dequant.glsl shaders/greedy_reduce.glsl src/specialization_ids.hpp)
  list(APPEND non_moe_shader_outputs ${staged_q8})
  add_custom_target(non_moe_shaders DEPENDS ${non_moe_shader_outputs})
  add_dependencies(shaders non_moe_shaders)
  add_dependencies(kv_cache_test shaders)
  add_dependencies(gpu_state_lifecycle_test shaders)
endif()
add_executable(engine_tests src/moe_megakernel_test.cpp src/vk_device_test.cpp src/vk_buffer_test.cpp src/vk_pipeline_test.cpp src/q4k_codec_test.cpp src/nvfp4_codec_test.cpp src/xmx_nvfp4_test.cpp src/nvfp4_moe_reference_test.cpp src/moe_reference_test.cpp src/gguf_test.cpp)
target_sources(engine_tests PRIVATE src/status_test.cpp src/nvfp4_gpu_test.cpp src/tokenizer_test.cpp
  src/dispatch_graph_test.cpp
  src/fused_depth_test.cpp src/fused_qkv_test.cpp src/fused_output_test.cpp src/fused_loop_test.cpp
  src/fused_boundary_test.cpp src/fused_router_test.cpp src/model_moe_routing_test.cpp src/fused_head_test.cpp
  src/model_gpu_projections_test.cpp src/loop_down_test.cpp src/loop_decode_test.cpp src/fused_moe_down_test.cpp src/embedding_norm_test.cpp
  src/fused_gqa_decode_test.cpp
  src/boundary_route_test.cpp src/boundary_loop_test.cpp src/depth_loop_test.cpp
  src/non_moe_test.cpp src/non_moe_gpu_test.cpp src/q8_codec_test.cpp src/block_reference_test.cpp
  src/model_runner_test.cpp src/model_runner_test_fixture.cpp src/model_moe_test.cpp src/model_cli_test.cpp
  src/inkling_chat_test_fixture.cpp src/jinja_template_regression_test.cpp
  src/model_ngram_test.cpp src/model_sampling_test.cpp src/model_chat_test.cpp
  src/model_sampler_test.cpp src/model_hotspots_test.cpp src/safetensors_test.cpp
  src/mtp_model_test.cpp src/mtp_reference_test.cpp src/mtp_gpu_test.cpp
  src/mtp_dense_test.cpp src/mtp_ops_test.cpp src/mtp_qk_test.cpp src/mtp_attention_test.cpp
  src/mtp_markov_test.cpp src/mtp_test_fixture.cpp src/model_runner_mtp_test.cpp
  src/model_chat_draft_test.cpp src/kernel_alias_test.cpp src/model_moe_compact_test.cpp src/vk_subgroup_test.cpp)
add_executable(gguf_inspect src/gguf_inspect_main.cpp)
target_link_libraries(gguf_inspect PRIVATE zero_core)
add_executable(gguf_prime src/gguf_prime.cpp)
target_link_libraries(gguf_prime PRIVATE zero_core)
add_executable(weight_repack_verify src/weight_repack_verify.cpp)
target_link_libraries(weight_repack_verify PRIVATE zero_core)
add_executable(model_startup_parity src/model_startup_parity.cpp)
target_link_libraries(model_startup_parity PRIVATE zero_core)
add_executable(model_prefill_check src/model_prefill_check.cpp)
target_link_libraries(model_prefill_check PRIVATE zero_core)
add_executable(logit_compare src/logit_compare.cpp)
target_link_libraries(logit_compare PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(weight_repack_verify shaders)
endif()
target_link_libraries(engine_tests PRIVATE zero_core)
add_executable(zero src/bench_main.cpp src/non_moe_bench.cpp)
target_link_libraries(zero PRIVATE zero_core)
add_executable(jinja_template_bench src/jinja_template_bench.cpp)
target_link_libraries(jinja_template_bench PRIVATE zero_core)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/tokenizer_bench.cpp")
  add_executable(tokenizer_bench src/tokenizer_bench.cpp)
  target_link_libraries(tokenizer_bench PRIVATE zero_core)
else()
  message(STATUS "Optional tokenizer_bench unavailable: source file is absent")
endif()
add_executable(model_fusion_bench src/model_fusion_bench.cpp)
target_link_libraries(model_fusion_bench PRIVATE zero_core)
add_executable(moe_output_bench src/moe_output_bench.cpp)
target_link_libraries(moe_output_bench PRIVATE zero_core)
add_executable(moe_q8_window_bench src/moe_q8_window_bench.cpp)
target_link_libraries(moe_q8_window_bench PRIVATE zero_core)
add_executable(moe_q8_tiny_test src/moe_q8_tiny_test.cpp)
target_link_libraries(moe_q8_tiny_test PRIVATE zero_core)
add_executable(router_bf16_fused_test src/router_bf16_fused_test.cpp)
target_link_libraries(router_bf16_fused_test PRIVATE zero_core)
add_executable(router_bf16_fused_bench src/router_bf16_fused_bench.cpp)
target_link_libraries(router_bf16_fused_bench PRIVATE zero_core)
target_include_directories(router_bf16_fused_bench PRIVATE ${CMAKE_BINARY_DIR})
add_executable(mtp_graph_options_test src/mtp_graph_options_test.cpp)
target_link_libraries(mtp_graph_options_test PRIVATE zero_core)
add_executable(mtp_graph_capture src/mtp_graph_capture.cpp)
target_link_libraries(mtp_graph_capture PRIVATE zero_core)
target_include_directories(mtp_graph_capture PRIVATE ${CMAKE_BINARY_DIR})
if(TARGET shaders)
  add_dependencies(engine_tests shaders)
  add_dependencies(zero shaders)
  add_dependencies(model_fusion_bench shaders)
  add_dependencies(moe_q8_window_bench shaders)
  add_dependencies(moe_q8_tiny_test shaders)
  add_dependencies(router_bf16_fused_test shaders)
  add_dependencies(router_bf16_fused_bench shaders)
  add_dependencies(mtp_graph_capture shaders)
endif()
enable_testing()
add_test(NAME moe_q8_tiny COMMAND moe_q8_tiny_test)
add_test(NAME router_bf16_fused COMMAND router_bf16_fused_test)
set_tests_properties(router_bf16_fused PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(moe_q8_tiny PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME mtp_graph_options COMMAND mtp_graph_options_test)
add_test(NAME mtp_graph_export COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/scripts/export_mermaid_mtp_test.sh)
add_test(NAME mtp_oa_export COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/scripts/mermaid_mtp_oa_test.sh)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/tokenizer_bench_test.cpp")
  add_executable(tokenizer_bench_test src/tokenizer_bench_test.cpp)
  add_test(NAME tokenizer_bench_options COMMAND tokenizer_bench_test)
else()
  message(STATUS "Optional tokenizer_bench_options unavailable: test source is absent")
endif()
add_executable(mermaid_oa_window_test src/mermaid_oa_window_test.cpp)
add_test(NAME mermaid_oa_window COMMAND mermaid_oa_window_test)
add_test(NAME mermaid_oa_render COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/scripts/mermaid_oa_test.sh)
add_executable(vk_validation_test src/vk_validation_test.cpp)
target_link_libraries(vk_validation_test PRIVATE zero_core)
add_test(NAME vk_validation COMMAND vk_validation_test)
add_test(NAME vk_validation_runtime COMMAND vk_validation_test --runtime)
set_tests_properties(vk_validation_runtime PROPERTIES SKIP_RETURN_CODE 77 RUN_SERIAL TRUE)
add_executable(fused_moe_output_test src/fused_moe_output_test.cpp)
target_link_libraries(fused_moe_output_test PRIVATE zero_core)
add_executable(moe_window_finish_test src/moe_window_finish_test.cpp)
target_link_libraries(moe_window_finish_test PRIVATE zero_core)
add_test(NAME moe_window_finish COMMAND moe_window_finish_test)
set_tests_properties(moe_window_finish PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE SKIP_RETURN_CODE 77)
if(TARGET shaders)
  add_dependencies(fused_moe_output_test shaders)
  add_dependencies(moe_window_finish_test shaders)
endif()
add_test(NAME fused_moe_output COMMAND fused_moe_output_test)
set_tests_properties(fused_moe_output PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_weights_prepare_test src/model_weights_prepare_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(model_weights_prepare_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_weights_prepare_test shaders)
endif()
add_test(NAME model_weights_prepare COMMAND model_weights_prepare_test)
set_tests_properties(model_weights_prepare PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_prefill_recovery_test src/model_prefill_recovery_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(model_prefill_recovery_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_prefill_recovery_test shaders)
endif()
add_test(NAME model_prefill_recovery COMMAND model_prefill_recovery_test)
set_tests_properties(model_prefill_recovery PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_gpu_dense_test src/model_gpu_dense_test.cpp)
target_link_libraries(model_gpu_dense_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_gpu_dense_test shaders)
endif()
add_test(NAME model_gpu_dense COMMAND model_gpu_dense_test)
set_tests_properties(model_gpu_dense PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(shader_grf_test src/shader_grf_test.cpp)
target_link_libraries(shader_grf_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(shader_grf_test shaders)
endif()
add_test(NAME shader_grf COMMAND shader_grf_test)
set_tests_properties(shader_grf PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(decode_resources_test src/decode_resources_test.cpp)
target_link_libraries(decode_resources_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(decode_resources_test shaders)
endif()
add_test(NAME decode_resources COMMAND decode_resources_test)
set_tests_properties(decode_resources PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(prefill_resources_test src/prefill_resources_test.cpp)
target_link_libraries(prefill_resources_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(prefill_resources_test shaders)
endif()
add_test(NAME prefill_resources COMMAND prefill_resources_test)
set_tests_properties(prefill_resources PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(inference_bench_test src/inference_bench_test.cpp)
target_link_libraries(inference_bench_test PRIVATE zero_core)
add_test(NAME inference_bench COMMAND inference_bench_test)
add_executable(inference_bench_metadata_test src/inference_bench_metadata_test.cpp)
target_link_libraries(inference_bench_metadata_test PRIVATE zero_core simdjson)
add_test(NAME inference_bench_metadata COMMAND inference_bench_metadata_test)
add_executable(inference_bench_model_test src/inference_bench_model_test.cpp src/model_runner_test_fixture.cpp)
target_link_libraries(inference_bench_model_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(inference_bench_model_test shaders)
endif()
add_test(NAME inference_bench_model COMMAND inference_bench_model_test)
set_tests_properties(inference_bench_model PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME inference_bench_help COMMAND zero bench --help)
add_test(NAME inference_bench_invalid_options COMMAND zero bench --model missing.gguf -ub 65)
set_tests_properties(inference_bench_invalid_options PROPERTIES WILL_FAIL TRUE)
add_executable(gpu_submission_diagnostics_test src/gpu_submission_diagnostics_test.cpp)
target_link_libraries(gpu_submission_diagnostics_test PRIVATE zero_core)
add_test(NAME gpu_submission_diagnostics COMMAND gpu_submission_diagnostics_test)
add_executable(loading_progress_test src/loading_progress_test.cpp)
target_link_libraries(loading_progress_test PRIVATE zero_core)
add_test(NAME loading_progress COMMAND loading_progress_test)
add_executable(staging_copy_test src/staging_copy_test.cpp)
target_link_libraries(staging_copy_test PRIVATE zero_core)
add_test(NAME staging_copy COMMAND staging_copy_test)
add_executable(file_read_test src/file_read_test.cpp)
target_link_libraries(file_read_test PRIVATE zero_core)
add_test(NAME file_read COMMAND file_read_test)
add_executable(vk_staging_test src/vk_staging_test.cpp)
target_link_libraries(vk_staging_test PRIVATE zero_core)
add_test(NAME vk_staging COMMAND vk_staging_test)
add_executable(model_prefill_test src/model_prefill_test.cpp)
target_link_libraries(model_prefill_test PRIVATE zero_core)
add_test(NAME model_prefill COMMAND model_prefill_test)
add_executable(model_ring_test src/model_ring_test.cpp)
target_link_libraries(model_ring_test PRIVATE zero_core)
add_test(NAME model_ring COMMAND model_ring_test)
set_tests_properties(model_ring PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
foreach(test IN ITEMS weight_repack weight_repack_ring vk_buffer_arena)
  add_executable(${test}_test src/${test}_test.cpp)
  target_link_libraries(${test}_test PRIVATE zero_core)
  if(TARGET shaders)
    add_dependencies(${test}_test shaders)
  endif()
  add_test(NAME ${test} COMMAND ${test}_test)
  set_tests_properties(${test} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
endforeach()
# This layout prototype remains runnable without linking or initializing Vulkan.
add_executable(weight_repack_inplace_test src/weight_repack_inplace_test.cpp src/weight_repack_inplace.cpp)
add_dependencies(weight_repack_inplace_test no_exceptions_policy)
add_test(NAME weight_repack_inplace COMMAND weight_repack_inplace_test)
add_executable(startup_trace_test src/startup_trace_test.cpp)
target_link_libraries(startup_trace_test PRIVATE zero_core)
add_test(NAME startup_trace COMMAND startup_trace_test)
add_executable(dispatch_analytics_test src/dispatch_analytics_test.cpp)
target_link_libraries(dispatch_analytics_test PRIVATE zero_core)
add_test(NAME dispatch_analytics COMMAND dispatch_analytics_test)
add_executable(gpu_cache_test src/gpu_cache_test.cpp)
target_link_libraries(gpu_cache_test PRIVATE zero_core)
add_test(NAME gpu_cache COMMAND gpu_cache_test)
add_executable(dispatch_cache_test src/dispatch_cache_test.cpp)
target_link_libraries(dispatch_cache_test PRIVATE zero_core)
add_test(NAME dispatch_cache COMMAND dispatch_cache_test)
add_executable(gpu_cache_query_test src/gpu_cache_query_test.cpp)
target_link_libraries(gpu_cache_query_test PRIVATE zero_core)
add_test(NAME gpu_cache_query COMMAND gpu_cache_query_test)
set_tests_properties(gpu_cache_query PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(spirv_geometry_test src/spirv_geometry_test.cpp)
target_link_libraries(spirv_geometry_test PRIVATE zero_core)
add_test(NAME spirv_geometry COMMAND spirv_geometry_test)
add_executable(model_graph_options_test src/model_graph_options_test.cpp)
target_link_libraries(model_graph_options_test PRIVATE zero_core)
add_test(NAME model_graph_options COMMAND model_graph_options_test)
add_executable(dispatch_traffic_test src/dispatch_traffic_test.cpp)
target_link_libraries(dispatch_traffic_test PRIVATE zero_core)
add_test(NAME dispatch_traffic COMMAND dispatch_traffic_test)
add_executable(model_moe_pack_test src/model_moe_pack_test.cpp)
target_link_libraries(model_moe_pack_test PRIVATE zero_core)
add_test(NAME model_moe_pack COMMAND model_moe_pack_test)
add_executable(model_moe_q8_test src/model_moe_q8_test.cpp)
target_link_libraries(model_moe_q8_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_moe_q8_test shaders)
endif()
add_test(NAME model_moe_q8 COMMAND model_moe_q8_test)
set_tests_properties(model_moe_q8 PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(model_moe_fallback_test src/model_moe_fallback_test.cpp)
target_link_libraries(model_moe_fallback_test PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(model_moe_fallback_test shaders)
endif()
add_test(NAME model_moe_fallback COMMAND model_moe_fallback_test)
set_tests_properties(model_moe_fallback PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(nvfp4_phase_pack_test src/nvfp4_phase_pack_test.cpp)
target_link_libraries(nvfp4_phase_pack_test PRIVATE zero_core)
add_test(NAME nvfp4_phase_pack_parity COMMAND nvfp4_phase_pack_test)
add_test(NAME engine_tests COMMAND engine_tests)
add_test(NAME tokenizer COMMAND engine_tests tokenizer)
add_test(NAME nvfp4_xmx_megakernel COMMAND engine_tests --xmx)
add_test(NAME xmx_int8_simd8_fragments COMMAND engine_tests xmx_int8)
add_test(NAME nvfp4_xmx_phases COMMAND engine_tests --xmx-phases)
add_test(NAME q8_codec COMMAND engine_tests q8_codec)
add_test(NAME block_reference COMMAND engine_tests block_reference)
add_test(NAME non_moe_kernels COMMAND engine_tests non_moe)
add_test(NAME kernel_profile_schedule COMMAND engine_tests profile_schedule)
add_test(NAME kernel_alias COMMAND engine_tests kernel_alias)
add_test(NAME moe_compact COMMAND engine_tests moe_compact)
add_test(NAME vk_subgroup COMMAND engine_tests vk_subgroup)
set_tests_properties(vk_subgroup PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR})
set_tests_properties(moe_compact PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(kernel_alias PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(kernel_profile_schedule PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME model_runner COMMAND engine_tests model_runner)
add_test(NAME inkling_moe COMMAND engine_tests inkling_moe)
add_test(NAME model_cli COMMAND engine_tests model_cli)
foreach(review_case IN ITEMS prompt_flag_value hardlink_alias repack_preflight repack_no_eligible)
  add_test(NAME cli_${review_case} COMMAND "${CMAKE_COMMAND}" "-Dcase=${review_case}"
    "-Dzero=$<TARGET_FILE:zero>" "-Dverify=$<TARGET_FILE:weight_repack_verify>"
    "-Dfixture=${CMAKE_SOURCE_DIR}/evidence/native/gguf-expert-rows.fixture"
    "-Dempty_fixture=${CMAKE_BINARY_DIR}/inkling-tokenizer.fixture" -P "${CMAKE_SOURCE_DIR}/cmake/ReviewCliTest.cmake")
endforeach()
set(jinja_reference_dir "${CMAKE_CURRENT_SOURCE_DIR}/evidence/jinja")
add_test(NAME parity_prompt_read_error COMMAND "${CMAKE_COMMAND}" "-Dparity=$<TARGET_FILE:model_startup_parity>"
  -P "${CMAKE_SOURCE_DIR}/cmake/ReviewParityInputTest.cmake")
set(jinja_reference_models inkling-tokenizer.fixture inkling-reformatted.fixture)
add_custom_command(OUTPUT ${jinja_reference_models}
  COMMAND "${CMAKE_COMMAND}" -E tar xf "${jinja_reference_dir}/tokenizers.tar.xz"
  COMMAND "${CMAKE_COMMAND}" -E touch_nocreate ${jinja_reference_models}
  DEPENDS "${jinja_reference_dir}/tokenizers.tar.xz"
  WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}" VERBATIM)
add_executable(jinja_template_reference_test src/jinja_template_reference_test.cpp ${jinja_reference_models})
target_link_libraries(jinja_template_reference_test PRIVATE zero_core simdjson)
foreach(model IN LISTS jinja_reference_models)
  add_test(NAME jinja_reference_${model} COMMAND jinja_template_reference_test
    "${CMAKE_CURRENT_BINARY_DIR}/${model}" "${jinja_reference_dir}/reference.json")
endforeach()
add_test(NAME jinja_cargo_artifact COMMAND "${CMAKE_COMMAND}" -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/CargoArtifactTest.cmake")
add_test(NAME jinja_assistant_masks_cli COMMAND "${CMAKE_COMMAND}"
  "-Dzero=$<TARGET_FILE:zero>" "-Dmodel=${CMAKE_CURRENT_BINARY_DIR}/inkling-tokenizer.fixture"
  "-Dreference=${jinja_reference_dir}/assistant-masks.json" -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/JinjaMaskTest.cmake")
add_test(NAME model_chat COMMAND engine_tests model_chat)
add_test(NAME model_multi_turn COMMAND engine_tests model_multi_turn)
add_test(NAME model_mtp COMMAND engine_tests model_mtp)
add_test(NAME model_chat_draft COMMAND engine_tests model_chat_draft)
set_tests_properties(model_chat_draft PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(model_mtp PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(model_multi_turn PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME model_sampling COMMAND engine_tests model_sampling)
add_test(NAME model_hotspots COMMAND engine_tests model_hotspots)
set_tests_properties(model_hotspots PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME gpu_sampler COMMAND engine_tests gpu_sampler)
set_tests_properties(gpu_sampler PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME model_ngram COMMAND engine_tests model_ngram)
add_test(NAME model_speculative COMMAND engine_tests model_speculative)
add_test(NAME dispatch_graph COMMAND engine_tests dispatch_graph)
add_test(NAME safetensors COMMAND engine_tests safetensors)
add_test(NAME mtp_reference COMMAND engine_tests mtp_reference)
add_test(NAME mtp_model COMMAND engine_tests mtp_model)
set_tests_properties(mtp_model PROPERTIES SKIP_RETURN_CODE 77)
foreach(kernel dense ops qk attention markov gpu)
  add_test(NAME mtp_${kernel} COMMAND engine_tests mtp_${kernel})
  set_tests_properties(mtp_${kernel} PROPERTIES SKIP_RETURN_CODE 77
    WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
endforeach()
foreach(fusion depth qkv output loop boundary router head projections)
  add_test(NAME fused_${fusion} COMMAND engine_tests fused_${fusion})
  set_tests_properties(fused_${fusion} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
endforeach()
add_test(NAME loop_down_qkv COMMAND engine_tests loop_down_qkv)
set_tests_properties(loop_down_qkv PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME loop_decode COMMAND engine_tests loop_decode)
set_tests_properties(loop_decode PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME fused_moe_down COMMAND engine_tests fused_moe_down)
set_tests_properties(fused_moe_down PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME embedding_norm COMMAND engine_tests embedding_norm)
set_tests_properties(embedding_norm PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME fused_gqa_decode COMMAND engine_tests fused_gqa_decode)
set_tests_properties(fused_gqa_decode PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
foreach(boundary route loop)
  add_test(NAME boundary_${boundary} COMMAND engine_tests boundary_${boundary})
  set_tests_properties(boundary_${boundary} PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
endforeach()
add_test(NAME depth_loop COMMAND engine_tests depth_loop)
set_tests_properties(depth_loop PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_test(NAME mermaid_cli_missing_model COMMAND zero --dump-mermaid missing.mmd)
add_test(NAME mermaid_cli_missing_path COMMAND zero --model missing.gguf --dump-mermaid)
add_test(NAME mtp_bench_cli_missing_weights COMMAND zero --bench-mtp --model missing.gguf)
set_tests_properties(mtp_bench_cli_missing_weights PROPERTIES WILL_FAIL TRUE)
set_tests_properties(mermaid_cli_missing_model mermaid_cli_missing_path PROPERTIES WILL_FAIL TRUE)
set_tests_properties(dispatch_graph PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
set_tests_properties(model_runner model_speculative inkling_moe non_moe_kernels engine_tests nvfp4_xmx_megakernel xmx_int8_simd8_fragments nvfp4_xmx_phases PROPERTIES
  WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(native_quant_test src/native_quant_test.cpp)
target_link_libraries(native_quant_test PRIVATE zero_core)
add_test(NAME native_quant COMMAND native_quant_test)
add_executable(native_expert_test src/native_expert_test.cpp)
target_link_libraries(native_expert_test PRIVATE zero_core)
add_test(NAME native_expert COMMAND native_expert_test)
add_executable(native_gguf_probe src/native_gguf_probe.cpp)
target_link_libraries(native_gguf_probe PRIVATE zero_core)
target_compile_definitions(native_gguf_probe PRIVATE ZERO_NATIVE_FIXTURE_DIR="${CMAKE_SOURCE_DIR}/evidence/native/")
add_test(NAME native_gguf_parity COMMAND native_gguf_probe "${CMAKE_SOURCE_DIR}/evidence/native/gguf-expert-rows.fixture")
add_executable(nvfp4_scalar_test src/nvfp4_scalar_test.cpp)
target_link_libraries(nvfp4_scalar_test PRIVATE zero_core)
if(GLSLC)
  add_dependencies(nvfp4_scalar_test shaders)
  add_test(NAME moe_handoff_memory_model COMMAND "${CMAKE_COMMAND}" "-Dcompiler=${GLSLC}"
      "-Droot=${CMAKE_SOURCE_DIR}" -P "${CMAKE_SOURCE_DIR}/cmake/MoeHandoffTest.cmake")
  add_test(NAME moe_window_memory_model COMMAND "${CMAKE_COMMAND}" "-Dcompiler=${GLSLC}"
      "-Droot=${CMAKE_SOURCE_DIR}" -P "${CMAKE_SOURCE_DIR}/cmake/MoeWindowMemoryModelTest.cmake")
endif()
add_test(NAME nvfp4_scalar COMMAND nvfp4_scalar_test)
set_tests_properties(nvfp4_scalar PROPERTIES WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}" RUN_SERIAL TRUE)
add_executable(nvfp4_real_layout_test src/nvfp4_real_test.cpp)
target_link_libraries(nvfp4_real_layout_test PRIVATE zero_core)
foreach(part IN ITEMS row scales router)
  add_test(NAME nvfp4_real_${part} COMMAND nvfp4_real_layout_test "${CMAKE_SOURCE_DIR}/evidence/native/gguf-expert-rows.fixture" ${part})
endforeach()
if(GLSLC)
  foreach(native_shader native_quant_nvfp4 native_quant_mxfp8)
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${native_shader}.spv
      COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/${native_shader}.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${native_shader}.spv
      DEPENDS shaders/${native_shader}.comp shaders/native_quant.glsl VERBATIM)
    list(APPEND native_shaders ${CMAKE_CURRENT_BINARY_DIR}/${native_shader}.spv)
  endforeach()
  add_custom_target(native_quant_shaders DEPENDS ${native_shaders})
  add_executable(native_quant_gpu_test src/native_quant_gpu_test.cpp)
  target_link_libraries(native_quant_gpu_test PRIVATE zero_core)
  target_compile_definitions(native_quant_gpu_test PRIVATE ZERO_NATIVE_FIXTURE_DIR="${CMAKE_SOURCE_DIR}/evidence/native/")
  add_dependencies(native_quant_gpu_test native_quant_shaders)
  add_test(NAME native_quant_gpu COMMAND native_quant_gpu_test)
  set_tests_properties(native_quant_gpu PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
endif()
include(cmake/TestRuntime.cmake)

# Qwen3.5 CPU reference: independent of Vulkan and zero_core.
add_library(qwen35_reference STATIC src/qwen35_ops.cpp src/qwen35_config.cpp src/qwen35_reference.cpp src/qwen35_screen.cpp src/q8_codec.cpp src/gguf.cpp src/gguf_read.cpp src/gguf_pages.cpp src/startup_trace.cpp)
target_include_directories(qwen35_reference PUBLIC src)
target_link_libraries(qwen35_reference PUBLIC Threads::Threads)
add_dependencies(qwen35_reference no_exceptions_policy)
add_executable(qwen35_reference_test src/qwen35_reference_test.cpp)
target_link_libraries(qwen35_reference_test PRIVATE qwen35_reference)
add_test(NAME qwen35_reference COMMAND qwen35_reference_test)
add_executable(qwen35_screen_test src/qwen35_screen_test.cpp)
target_link_libraries(qwen35_screen_test PRIVATE qwen35_reference)
add_test(NAME qwen35_screen COMMAND qwen35_screen_test)
add_executable(qwen35_check src/qwen35_check_main.cpp)
target_sources(qwen35_check PRIVATE src/qwen35_gpu.cpp src/qwen35_gpu_record.cpp src/qwen35_gpu_draft.cpp src/qwen35_gpu_draft_record.cpp src/qwen35_gpu_screen_record.cpp src/qwen35_gpu_gate_record.cpp)
target_link_libraries(qwen35_check PRIVATE zero_core qwen35_reference)
set(qwen35_shaders)
foreach(kernel IN ITEMS norm conv conv_commit gdn gdn_commit gdn_out swiglu attn_prep attn attn_merge q8_pack q8_xmx draft
    screen_pack screen screen_rescore draft_gate)
  set(spv ${CMAKE_CURRENT_BINARY_DIR}/qwen35_${kernel}.spv)
  add_custom_command(OUTPUT ${spv}
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/qwen35_${kernel}.comp -o ${spv}
    DEPENDS shaders/qwen35_${kernel}.comp shaders/qwen35_common.glsl shaders/q8_dequant.glsl src/specialization_ids.hpp VERBATIM)
  list(APPEND qwen35_shaders ${spv})
endforeach()
add_custom_target(qwen35_kernels ALL DEPENDS ${qwen35_shaders})
add_executable(qwen35_gpu_test src/qwen35_gpu_test.cpp)
target_link_libraries(qwen35_gpu_test PRIVATE zero_core qwen35_reference)
add_dependencies(qwen35_gpu_test qwen35_kernels)
add_test(NAME qwen35_gpu COMMAND qwen35_gpu_test)
set_tests_properties(qwen35_gpu PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_dependencies(qwen35_check qwen35_kernels shaders attention_xmx_shaders)
# `zero --prompt` and `zero --conversation` dispatch Qwen3.5 models to this front end.
target_sources(zero PRIVATE src/qwen35_ze.cpp src/qwen35_ze_record.cpp src/qwen35_ze_draft.cpp src/qwen35_ze_verify.cpp src/qwen35_ze_screen.cpp src/qwen35_cli.cpp src/qwen35_cli_options.cpp src/qwen35_prompt.cpp
  src/qwen35_gpu.cpp src/qwen35_gpu_record.cpp src/qwen35_gpu_draft.cpp src/qwen35_gpu_draft_record.cpp
  src/qwen35_gpu_screen_record.cpp src/qwen35_gpu_gate_record.cpp)
target_link_libraries(zero PRIVATE qwen35_reference)
add_dependencies(zero qwen35_kernels)
if(TARGET shaders)
  add_dependencies(zero shaders)
endif()
add_executable(qwen35_cli_test src/qwen35_cli_test.cpp src/qwen35_cli_options.cpp)
target_link_libraries(qwen35_cli_test PRIVATE zero_core)
add_test(NAME qwen35_cli COMMAND qwen35_cli_test)
add_executable(qwen35_tokenizer_test src/qwen35_tokenizer_test.cpp)
target_link_libraries(qwen35_tokenizer_test PRIVATE zero_core)
add_test(NAME qwen35_tokenizer COMMAND qwen35_tokenizer_test)
add_executable(qwen35_config_test src/qwen35_config_test.cpp)
target_link_libraries(qwen35_config_test PRIVATE qwen35_reference)
add_test(NAME qwen35_config COMMAND qwen35_config_test)
add_executable(qwen35_graph src/qwen35_graph_main.cpp src/qwen35_prompt.cpp src/qwen35_graph_options.cpp src/qwen35_gpu.cpp src/qwen35_gpu_record.cpp src/qwen35_gpu_draft.cpp src/qwen35_gpu_draft_record.cpp src/qwen35_gpu_screen_record.cpp src/qwen35_gpu_gate_record.cpp)
target_link_libraries(qwen35_graph PRIVATE zero_core qwen35_reference)
target_include_directories(qwen35_graph PRIVATE ${CMAKE_BINARY_DIR})
add_dependencies(qwen35_graph qwen35_kernels shaders source_identity)
add_executable(qwen35_traffic_test src/qwen35_traffic_test.cpp)
target_link_libraries(qwen35_traffic_test PRIVATE zero_core)
add_test(NAME qwen35_traffic COMMAND qwen35_traffic_test)
add_executable(qwen35_graph_options_test src/qwen35_graph_options_test.cpp src/qwen35_graph_options.cpp)
target_link_libraries(qwen35_graph_options_test PRIVATE zero_core)
add_test(NAME qwen35_graph_options COMMAND qwen35_graph_options_test)

# OpenAI-compatible server. The core and HTTP layer are testable without a device.
include(cmake/Civetweb.cmake)
add_library(zero_serve STATIC src/serve_json.cpp src/serve_request.cpp src/serve_reply.cpp
  src/serve_reply_channels.cpp src/serve_generate.cpp src/serve_metrics.cpp src/serve_device.cpp src/serve_api.cpp src/serve_fake.cpp src/serve_http.cpp)
target_link_libraries(zero_serve PUBLIC zero_core civetweb PRIVATE simdjson)
add_executable(serve_test src/serve_test.cpp src/inkling_chat_test_fixture.cpp)
target_link_libraries(serve_test PRIVATE zero_serve simdjson)
add_test(NAME serve COMMAND serve_test)
add_executable(serve_http_test src/serve_http_test.cpp)
target_link_libraries(serve_http_test PRIVATE zero_serve)
add_test(NAME serve_http COMMAND serve_http_test)
add_executable(serve_runner_model_test src/serve_runner_model_test.cpp)
target_link_libraries(serve_runner_model_test PRIVATE zero_serve)
add_test(NAME serve_runner_model COMMAND serve_runner_model_test)

# GCC reports a false null dereference inside simdjson's inlined array access.
set_source_files_properties(src/serve_test.cpp src/jinja_template_reference_test.cpp
  PROPERTIES COMPILE_OPTIONS -Wno-null-dereference)

# Level Zero backend. Kernels are Xe assembly kept in shaders/ze/<name>/ (an `ocloc disasm`
# dump whose .text.<name>.asm is hand-commented) and assembled to build/ze/<name>.bin;
# no SPIR-V and no GPU compiler are involved at run time.
find_library(ZERO_ZE_LOADER ze_loader REQUIRED)
find_program(ZERO_OCLOC ocloc REQUIRED)
set(ZERO_ZE_DEVICE arl-h CACHE STRING "ocloc device name of the Level Zero target (Arc 140T)")
# Level Zero descriptors are initialised by sType, like the Vulkan ones above.
set_property(SOURCE src/ze_context.cpp src/ze_buffer.cpp src/ze_module.cpp src/ze_batch.cpp
  APPEND PROPERTY COMPILE_OPTIONS -Wno-missing-field-initializers)
add_library(zero_ze src/ze_context.cpp src/ze_buffer.cpp src/ze_arena.cpp src/ze_module.cpp src/ze_batch.cpp)
target_link_libraries(zero_ze PUBLIC ${ZERO_ZE_LOADER})
add_dependencies(zero_ze no_exceptions_policy)
function(zero_ze_kernel name)
  set(source ${CMAKE_CURRENT_SOURCE_DIR}/shaders/ze/${name})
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
add_executable(ze_context_test src/ze_context_test.cpp)
target_link_libraries(ze_context_test PRIVATE zero_ze)
add_test(NAME ze_context COMMAND ze_context_test)
add_executable(ze_arena_test src/ze_arena_test.cpp)
target_link_libraries(ze_arena_test PRIVATE zero_ze)
add_test(NAME ze_arena COMMAND ze_arena_test)
add_executable(ze_batch_test src/ze_batch_test.cpp)
target_link_libraries(ze_batch_test PRIVATE zero_ze)
add_dependencies(ze_batch_test ze_kernel_add)
add_test(NAME ze_batch COMMAND ze_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze/add.bin)
set_tests_properties(ze_context ze_arena ze_batch PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(swiglu)
zero_ze_kernel(q8_pack)
zero_ze_kernel(norm)
zero_ze_kernel(conv)
zero_ze_kernel(conv_commit)
zero_ze_kernel(gdn_out)
zero_ze_kernel(attn_merge)
zero_ze_kernel(attn_prep)
zero_ze_kernel(gdn_commit)
zero_ze_kernel(gdn)
zero_ze_kernel(q8_xmx)
zero_ze_kernel(attn1)
zero_ze_kernel(attn4)
zero_ze_kernel(dense_proj_q8)
zero_ze_kernel(embedding)
zero_ze_kernel(greedy)
add_executable(ze_parity_test src/ze_parity_test.cpp)
target_link_libraries(ze_parity_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_test qwen35_kernels ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_norm ze_kernel_conv ze_kernel_conv_commit ze_kernel_gdn_out ze_kernel_attn_merge ze_kernel_attn_prep ze_kernel_gdn_commit ze_kernel_gdn ze_kernel_q8_xmx ze_kernel_attn1 ze_kernel_attn4 ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_dense_exact ze_kernel_dense_exact8 ze_kernel_draft ze_kernel_draft_gate ze_kernel_conv_commit ze_kernel_gdn_commit ze_kernel_screen ze_kernel_screen_rescore)
add_test(NAME ze_parity COMMAND ze_parity_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(ze_xmx_bench src/ze_xmx_bench.cpp)
target_link_libraries(ze_xmx_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_xmx_bench qwen35_kernels ze_kernel_q8_xmx ze_kernel_attn1 ze_kernel_attn4 ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_dense_exact ze_kernel_dense_exact8 ze_kernel_draft ze_kernel_draft_gate ze_kernel_conv_commit ze_kernel_gdn_commit ze_kernel_screen ze_kernel_screen_rescore)
add_executable(qwen35_ze_check src/qwen35_ze_check_main.cpp src/qwen35_ze.cpp src/qwen35_ze_record.cpp src/qwen35_ze_draft.cpp src/qwen35_ze_verify.cpp src/qwen35_ze_screen.cpp)
target_sources(qwen35_ze_check PRIVATE src/qwen35_gpu.cpp src/qwen35_gpu_record.cpp src/qwen35_gpu_draft.cpp src/qwen35_gpu_draft_record.cpp src/qwen35_gpu_screen_record.cpp src/qwen35_gpu_gate_record.cpp)
target_link_libraries(qwen35_ze_check PRIVATE zero_core zero_ze qwen35_reference)
add_dependencies(qwen35_ze_check qwen35_kernels shaders attention_xmx_shaders ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_norm ze_kernel_conv ze_kernel_gdn ze_kernel_gdn_out ze_kernel_attn_prep ze_kernel_attn1 ze_kernel_attn4 ze_kernel_attn_merge ze_kernel_q8_xmx ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_dense_exact ze_kernel_dense_exact8 ze_kernel_draft ze_kernel_draft_gate ze_kernel_conv_commit ze_kernel_gdn_commit ze_kernel_screen ze_kernel_screen_rescore ze_kernel_dense_pack ze_kernel_dense_xmx ze_kernel_dense_fallback)
add_executable(ze_qwen4_fit src/ze_qwen4_fit.cpp)
target_link_libraries(ze_qwen4_fit PRIVATE zero_core zero_ze)
zero_ze_kernel(read_bw)
add_executable(ze_bandwidth src/ze_bandwidth.cpp)
target_link_libraries(ze_bandwidth PRIVATE zero_core zero_ze)
add_dependencies(ze_bandwidth ze_kernel_read_bw)
add_executable(ze_proj_bench src/ze_proj_bench.cpp)
target_link_libraries(ze_proj_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_proj_bench ze_kernel_dense_proj_q8)
add_executable(ze_screen_bench src/ze_screen_bench.cpp)
target_link_libraries(ze_screen_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_screen_bench ze_kernel_screen)
add_executable(ze_exact_bench src/ze_exact_bench.cpp)
target_link_libraries(ze_exact_bench PRIVATE zero_core zero_ze)
add_dependencies(ze_exact_bench ze_kernel_dense_exact ze_kernel_dense_exact8)
zero_ze_kernel(sample)
zero_ze_kernel(screen)
zero_ze_kernel(screen_rescore)
zero_ze_kernel(draft)
zero_ze_kernel(draft_gate)
zero_ze_kernel(dense_exact)
zero_ze_kernel(dense_exact8)
zero_ze_kernel(dense_pack)
zero_ze_kernel(dense_xmx)
zero_ze_kernel(dense_fallback)
add_executable(ze_parity_sample_test src/ze_parity_sample_test.cpp)
target_link_libraries(ze_parity_sample_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_sample_test qwen35_kernels ze_kernel_greedy ze_kernel_sample)
add_test(NAME ze_parity_sample COMMAND ze_parity_sample_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_sample PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
# The zero CLI runs Qwen3.5 on Level Zero by default; the kernels are assembled next to it in build/ze.
target_link_libraries(zero PRIVATE zero_ze)
add_dependencies(zero ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_norm ze_kernel_conv ze_kernel_gdn ze_kernel_gdn_out ze_kernel_attn_prep ze_kernel_attn1 ze_kernel_attn4 ze_kernel_attn_merge ze_kernel_q8_xmx ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_dense_exact ze_kernel_dense_exact8 ze_kernel_draft ze_kernel_draft_gate ze_kernel_conv_commit ze_kernel_gdn_commit ze_kernel_screen ze_kernel_screen_rescore ze_kernel_dense_pack ze_kernel_dense_xmx ze_kernel_dense_fallback)
add_dependencies(zero ze_kernel_swiglu ze_kernel_q8_pack ze_kernel_norm ze_kernel_conv ze_kernel_gdn ze_kernel_gdn_out ze_kernel_attn_prep ze_kernel_attn1 ze_kernel_attn4 ze_kernel_attn_merge ze_kernel_q8_xmx ze_kernel_dense_proj_q8 ze_kernel_embedding ze_kernel_greedy ze_kernel_sample ze_kernel_dense_exact ze_kernel_dense_exact8 ze_kernel_draft ze_kernel_draft_gate ze_kernel_conv_commit ze_kernel_gdn_commit ze_kernel_screen ze_kernel_screen_rescore ze_kernel_dense_pack ze_kernel_dense_xmx ze_kernel_dense_fallback)
add_executable(ze_parity_screen_test src/ze_parity_screen_test.cpp)
target_link_libraries(ze_parity_screen_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_screen_test qwen35_kernels ze_kernel_screen ze_kernel_screen_rescore)
add_test(NAME ze_parity_screen COMMAND ze_parity_screen_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_screen PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(ze_parity_draft_test src/ze_parity_draft_test.cpp)
target_link_libraries(ze_parity_draft_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_draft_test qwen35_kernels ze_kernel_draft)
add_test(NAME ze_parity_draft COMMAND ze_parity_draft_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_draft PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(ze_parity_gate_test src/ze_parity_gate_test.cpp)
target_link_libraries(ze_parity_gate_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_gate_test qwen35_kernels ze_kernel_draft_gate)
add_test(NAME ze_parity_gate COMMAND ze_parity_gate_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_gate PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(ze_parity_dense_test src/ze_parity_dense_test.cpp)
target_link_libraries(ze_parity_dense_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_dense_test qwen35_kernels ze_kernel_dense_exact ze_kernel_dense_exact8)
add_test(NAME ze_parity_dense COMMAND ze_parity_dense_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_dense PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)
add_executable(ze_parity_densexmx_test src/ze_parity_densexmx_test.cpp)
target_link_libraries(ze_parity_densexmx_test PRIVATE zero_core zero_ze)
add_dependencies(ze_parity_densexmx_test qwen35_kernels shaders attention_xmx_shaders ze_kernel_dense_pack ze_kernel_dense_xmx ze_kernel_dense_fallback)
add_test(NAME ze_parity_densexmx COMMAND ze_parity_densexmx_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ze_parity_densexmx PROPERTIES WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)

# Qwen4: configuration, tensor check and the on-disk engram table.
target_sources(zero_core PRIVATE src/qwen4_config.cpp src/qwen4_tensors.cpp src/qwen4_engram.cpp src/qwen4_ple_hash.cpp)
target_sources(zero PRIVATE src/qwen4_cli.cpp src/qwen4_cli_options.cpp src/chat_session.cpp)
add_executable(qwen4_config_test src/qwen4_config_test.cpp)
target_link_libraries(qwen4_config_test PRIVATE zero_core)
add_test(NAME qwen4_config COMMAND qwen4_config_test)
add_executable(qwen4_draft_rule_test src/qwen4_draft_rule_test.cpp src/qwen4_draft_rule.cpp)
add_test(NAME qwen4_draft_rule COMMAND qwen4_draft_rule_test)
# DFlash 2 drafter (Qwen4): CPU reference, independent of the GPU path.
add_library(zero_dflash2 STATIC src/dflash2_conv.cpp src/dflash2_selector.cpp src/dflash2_model.cpp src/dflash2_config.cpp
  src/dflash2_reference.cpp src/dflash2_reference_forward.cpp src/dflash2_width.cpp)
target_link_libraries(zero_dflash2 PUBLIC zero_core PRIVATE simdjson)
foreach(name dflash2_conv dflash2_selector dflash2_model dflash2_reference dflash2_width)
  add_executable(${name}_test src/${name}_test.cpp)
  target_link_libraries(${name}_test PRIVATE zero_dflash2)
  add_test(NAME ${name} COMMAND ${name}_test)
endforeach()
add_executable(qwen4_engram_test src/qwen4_engram_test.cpp)
target_link_libraries(qwen4_engram_test PRIVATE zero_core)
add_test(NAME qwen4_engram COMMAND qwen4_engram_test)

# llama.cpp option names for `zero` and `zero serve`.
target_sources(zero_core PRIVATE src/cli.cpp)
add_executable(cli_test src/cli_test.cpp)
target_link_libraries(cli_test PRIVATE zero_core)
add_test(NAME cli COMMAND cli_test)
add_executable(kv_cache_type_test src/kv_cache_type_test.cpp)
target_link_libraries(kv_cache_type_test PRIVATE zero_core)
add_test(NAME kv_cache_type COMMAND kv_cache_type_test)

# `zero serve` and `zero bench`.
target_sources(zero PRIVATE src/serve_cli.cpp src/serve_backend.cpp src/serve_backend_chatml.cpp src/serve_backend_qwen4.cpp src/inference_bench_cli.cpp
  src/inference_bench_qwen35.cpp src/inference_bench_qwen4.cpp)
target_link_libraries(zero PRIVATE zero_serve qwen35_reference zero_ze)
target_include_directories(zero PRIVATE ${CMAKE_BINARY_DIR})
target_compile_definitions(zero PRIVATE ZERO_BENCH_BUILD_TYPE="${CMAKE_BUILD_TYPE}")
add_dependencies(zero source_identity)

# Qwen4 CPU reference.
add_library(qwen4_reference STATIC src/qwen4_decode.cpp src/qwen4_ops.cpp src/qwen4_reference.cpp
  src/qwen4_reference_layers.cpp src/qwen4_reference_draft.cpp src/qwen4_reference_qsa.cpp src/qwen4_qsa.cpp
  src/qwen4_kv_nvfp4.cpp)
target_include_directories(qwen4_reference PUBLIC src)
target_link_libraries(qwen4_reference PUBLIC qwen35_reference zero_core)
add_dependencies(qwen4_reference no_exceptions_policy)
add_executable(qwen4_decode_test src/qwen4_decode_test.cpp)
target_link_libraries(qwen4_decode_test PRIVATE qwen4_reference)
add_test(NAME qwen4_decode COMMAND qwen4_decode_test)
add_executable(qwen4_ops_test src/qwen4_ops_test.cpp)
target_link_libraries(qwen4_ops_test PRIVATE qwen4_reference)
add_test(NAME qwen4_ops COMMAND qwen4_ops_test)
add_executable(qwen4_qsa_test src/qwen4_qsa_test.cpp)
target_link_libraries(qwen4_qsa_test PRIVATE qwen4_reference)
add_test(NAME qwen4_qsa COMMAND qwen4_qsa_test)
add_executable(qwen4_state_file_test src/qwen4_state_file_test.cpp src/qwen4_state_file.cpp)
target_include_directories(qwen4_state_file_test PRIVATE src)
add_dependencies(qwen4_state_file_test no_exceptions_policy)
add_test(NAME qwen4_state_file COMMAND qwen4_state_file_test)
add_executable(qwen4_kv_nvfp4_test src/qwen4_kv_nvfp4_test.cpp)
target_link_libraries(qwen4_kv_nvfp4_test PRIVATE qwen4_reference)
add_test(NAME qwen4_kv_nvfp4 COMMAND qwen4_kv_nvfp4_test)
add_executable(qwen4_check src/qwen4_check.cpp)
target_link_libraries(qwen4_check PRIVATE qwen4_reference)
add_executable(dflash2_check src/dflash2_check.cpp)
target_link_libraries(dflash2_check PRIVATE zero_dflash2 qwen4_reference)
# DFlash 2 drafter kernels on Level Zero, each against the CPU reference.
zero_ze_kernel(dflash2_conv_ze)
add_executable(dflash2_ze_conv_test src/dflash2_ze_conv_test.cpp)
target_link_libraries(dflash2_ze_conv_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_conv_test ze_kernel_dflash2_conv_ze)
add_test(NAME dflash2_ze_conv COMMAND dflash2_ze_conv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_conv PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_heads_ze)
add_executable(dflash2_ze_heads_test src/dflash2_ze_heads_test.cpp)
target_link_libraries(dflash2_ze_heads_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_heads_test ze_kernel_dflash2_heads_ze)
add_test(NAME dflash2_ze_heads COMMAND dflash2_ze_heads_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_heads PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_attn_ze)
add_executable(dflash2_ze_attn_test src/dflash2_ze_attn_test.cpp)
target_link_libraries(dflash2_ze_attn_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_attn_test ze_kernel_dflash2_attn_ze)
add_test(NAME dflash2_ze_attn COMMAND dflash2_ze_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_attn PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(dflash2_select_ze)
add_executable(dflash2_ze_select_test src/dflash2_ze_select_test.cpp)
target_link_libraries(dflash2_ze_select_test PRIVATE zero_dflash2 zero_ze)
add_dependencies(dflash2_ze_select_test ze_kernel_dflash2_select_ze)
add_test(NAME dflash2_ze_select COMMAND dflash2_ze_select_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_select PROPERTIES RUN_SERIAL TRUE)
zero_ze_kernel(ngram_draft)
zero_ze_kernel(dflash2_topk_ze)
zero_ze_kernel(dflash2_topk_merge_ze)
add_executable(dflash2_ze_topk_test src/dflash2_ze_topk_test.cpp)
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
add_executable(dflash2_ze_head_test src/dflash2_ze_head_test.cpp)
target_link_libraries(dflash2_ze_head_test PRIVATE zero_ze)
add_dependencies(dflash2_ze_head_test ze_kernel_dense_q6k_m8 ze_kernel_dense_q6k_m)
add_test(NAME dflash2_ze_head COMMAND dflash2_ze_head_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze_head PROPERTIES RUN_SERIAL TRUE)
add_library(dflash2_ze STATIC src/dflash2_ze.cpp src/dflash2_ze_pass.cpp)
target_link_libraries(dflash2_ze PUBLIC zero_dflash2 zero_ze)
add_executable(dflash2_ze_test src/dflash2_ze_test.cpp)
target_link_libraries(dflash2_ze_test PRIVATE dflash2_ze)
add_dependencies(dflash2_ze_test ze_kernel_ple_bf16_batch ze_kernel_hc_norm ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze
  ze_kernel_dflash2_attn_ze ze_kernel_add ze_kernel_swiglu ze_kernel_tap_copy)
add_test(NAME dflash2_ze COMMAND dflash2_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(dflash2_ze PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_kv_kl src/qwen4_kv_kl.cpp)
target_link_libraries(qwen4_kv_kl PRIVATE qwen4_reference)
# `zero` on Qwen4: its options, and the chat session it shares with Qwen3.5.
add_executable(qwen4_cli_test src/qwen4_cli_test.cpp src/qwen4_cli_options.cpp src/qwen35_cli_options.cpp)
target_link_libraries(qwen4_cli_test PRIVATE zero_core)
add_test(NAME qwen4_cli COMMAND qwen4_cli_test)
add_executable(chat_session_test src/chat_session_test.cpp src/chat_session.cpp)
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
add_executable(qwen4_ze_tokens_test src/qwen4_ze_tokens_test.cpp src/qwen4_ze_dense.cpp)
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
add_executable(qwen4_ze_dense_test src/qwen4_ze_dense_test.cpp src/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_dense_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_dense_test ze_kernel_dense_iq4xs ze_kernel_dense_q4k ze_kernel_dense_q5k ze_kernel_dense_q6k)
add_test(NAME qwen4_ze_dense COMMAND qwen4_ze_dense_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_dense PROPERTIES RUN_SERIAL TRUE)

# Qwen4 hyper-connections on Level Zero.
foreach(name hc_norm hc_down_q8 hc_mix hc_combine hc_low)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_hc_test src/qwen4_ze_hc_test.cpp src/qwen4_ze_hc.cpp src/qwen4_ze_dense.cpp)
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
add_executable(qwen4_ze_hc_batch_test src/qwen4_ze_hc_batch_test.cpp)
target_link_libraries(qwen4_ze_hc_batch_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_hc_batch_test ze_kernel_hc_norm ze_kernel_f16_pack ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch
  ze_kernel_hc_combine ze_kernel_hc_combine_norm)
add_test(NAME qwen4_ze_hc_batch COMMAND qwen4_ze_hc_batch_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_hc_batch PROPERTIES RUN_SERIAL TRUE)

# DFlash 2 taps: a window's mixed rows into the drafter's per-position ring.
zero_ze_kernel(tap_copy)
add_executable(qwen4_ze_tap_test src/qwen4_ze_tap_test.cpp)
target_link_libraries(qwen4_ze_tap_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_tap_test ze_kernel_tap_copy)
add_test(NAME qwen4_ze_tap COMMAND qwen4_ze_tap_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_tap PROPERTIES RUN_SERIAL TRUE)
# Qwen4 gated delta-net layer on Level Zero.
zero_ze_kernel(gdn_out_sigmoid)
add_executable(qwen4_ze_gdn_test src/qwen4_ze_gdn_test.cpp src/qwen4_ze_gdn.cpp src/qwen4_ze_dense.cpp)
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
add_executable(qwen4_ze_qsa_test src/qwen4_ze_qsa_test.cpp)
target_link_libraries(qwen4_ze_qsa_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_test ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa
  ze_kernel_attn_g8)
add_test(NAME qwen4_ze_qsa COMMAND qwen4_ze_qsa_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_qsa_fp8_test src/qwen4_ze_qsa_fp8_test.cpp)
target_link_libraries(qwen4_ze_qsa_fp8_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_qsa_fp8_test ze_kernel_qsa_keys_nvfp4 ze_kernel_qsa_score_nvfp4)
add_test(NAME qwen4_ze_qsa_fp8 COMMAND qwen4_ze_qsa_fp8_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_qsa_fp8 PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_test src/qwen4_ze_kv_test.cpp)
target_link_libraries(qwen4_ze_kv_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_test ze_kernel_attn_prep ze_kernel_attn_prep_nvfp4)
add_test(NAME qwen4_ze_kv COMMAND qwen4_ze_kv_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_kv_attn_test src/qwen4_ze_kv_attn_test.cpp)
target_link_libraries(qwen4_ze_kv_attn_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_kv_attn_test ze_kernel_attn_g8_nvfp4 ze_kernel_attn_qsa_nvfp4)
add_test(NAME qwen4_ze_kv_attn COMMAND qwen4_ze_kv_attn_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_kv_attn PROPERTIES RUN_SERIAL TRUE)
# attn_g8_nvfp4.cl and attn_qsa_nvfp4.cl must be what the generator makes of their shared body.
add_test(NAME attn_nvfp4_generated COMMAND sh ${CMAKE_SOURCE_DIR}/scripts/gen_attn_nvfp4.sh --check)
add_executable(qwen4_ze_attn_test src/qwen4_ze_attn_test.cpp src/qwen4_ze_attn.cpp src/qwen4_ze_dense.cpp)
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
add_executable(qwen4_ze_moe_test src/qwen4_ze_moe_test.cpp src/qwen4_ze_moe.cpp src/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_moe_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_moe_test ze_kernel_moe_iq4xs ze_kernel_moe_q4k ze_kernel_moe_router_block ze_kernel_moe_top
  ze_kernel_moe_sum ze_kernel_dense_proj_q8 ze_kernel_swiglu ze_kernel_dense_q5k ze_kernel_moe_q5k)
add_test(NAME qwen4_ze_moe COMMAND qwen4_ze_moe_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_moe PROPERTIES RUN_SERIAL TRUE)
# The MTP block on Level Zero.
add_executable(qwen4_ze_draft_test src/qwen4_ze_draft_test.cpp)
target_link_libraries(qwen4_ze_draft_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_draft_test ze_kernel_mtp_join)
add_test(NAME qwen4_ze_draft COMMAND qwen4_ze_draft_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_draft_gate_test src/qwen4_ze_draft_gate_test.cpp src/qwen4_ze_draft_gate.cpp src/qwen4_draft_rule.cpp)
target_link_libraries(qwen4_ze_draft_gate_test PRIVATE zero_ze)
add_dependencies(qwen4_ze_draft_gate_test ze_kernel_mtp_gate ze_kernel_add)
add_test(NAME qwen4_ze_draft_gate COMMAND qwen4_ze_draft_gate_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_draft_gate PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_test src/qwen4_ze_group_test.cpp)
target_link_libraries(qwen4_ze_group_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_test ze_kernel_moe_group)
add_test(NAME qwen4_ze_group COMMAND qwen4_ze_group_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group PROPERTIES RUN_SERIAL TRUE)
add_executable(qwen4_ze_group_experts_test src/qwen4_ze_group_experts_test.cpp src/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_group_experts_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_group_experts_test ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16
  ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch)
add_test(NAME qwen4_ze_group_experts COMMAND qwen4_ze_group_experts_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(qwen4_ze_group_experts PROPERTIES RUN_SERIAL TRUE)

# Qwen4 engram input, token embedding and output head on Level Zero.
foreach(name embed_q5k ple_decode ple_bf16 ple_gate ple_conv)
  zero_ze_kernel(${name})
endforeach()
add_executable(qwen4_ze_ple_test src/qwen4_ze_ple_test.cpp src/qwen4_ze_ple.cpp)
target_link_libraries(qwen4_ze_ple_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_ple_test ze_kernel_ple_decode ze_kernel_ple_bf16 ze_kernel_ple_gate ze_kernel_ple_conv
  ze_kernel_hc_norm)
add_executable(qwen4_ze_head_test src/qwen4_ze_head_test.cpp src/qwen4_ze_head.cpp src/qwen4_ze_hc.cpp
  src/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_head_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_head_test ze_kernel_embed_q5k ze_kernel_dense_q6k ze_kernel_greedy ze_kernel_hc_norm
  ze_kernel_dense_proj_q8 ze_kernel_hc_down_q8 ze_kernel_hc_mix ze_kernel_hc_combine ze_kernel_hc_up_q6k)
add_executable(qwen4_ze_screen_test src/qwen4_ze_screen_test.cpp src/qwen4_ze_screen.cpp src/qwen4_ze_dense.cpp)
target_link_libraries(qwen4_ze_screen_test PRIVATE qwen4_reference zero_ze)
add_dependencies(qwen4_ze_screen_test ze_kernel_q8_pack ze_kernel_screen ze_kernel_greedy ze_kernel_dense_q6k
  ze_kernel_dense_q6k_screened)
foreach(name ple head screen)
  add_test(NAME qwen4_ze_${name} COMMAND qwen4_ze_${name}_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
  set_tests_properties(qwen4_ze_${name} PROPERTIES RUN_SERIAL TRUE)
endforeach()

# The whole Qwen4 trunk on Level Zero.
add_library(qwen4_ze STATIC src/qwen4_ze.cpp src/qwen4_ze_state.cpp src/qwen4_state_file.cpp src/qwen4_ze_record.cpp src/qwen4_ze_weights.cpp src/qwen4_ze_dense.cpp
  src/qwen4_ze_hc.cpp src/qwen4_ze_gdn.cpp src/qwen4_ze_attn.cpp src/qwen4_ze_moe.cpp src/qwen4_ze_ple.cpp
  src/qwen4_ze_head.cpp src/qwen4_ze_prefill.cpp src/qwen4_ze_prefill_record.cpp src/qwen4_ze_draft.cpp
  src/qwen4_ze_taps.cpp src/qwen4_ze_verify.cpp src/qwen4_ze_verify_record.cpp src/qwen4_ze_speculate.cpp src/qwen4_ze_screen.cpp
  src/qwen4_draft_rule.cpp src/qwen4_ze_draft_gate.cpp src/dflash2_ze_draft.cpp src/qwen4_ze_dflash.cpp src/qwen4_ze_ngram.cpp)
target_link_libraries(qwen4_ze PUBLIC qwen4_reference zero_ze dflash2_ze)
add_dependencies(qwen4_ze ze_kernel_dense_q6k_m8 ze_kernel_dflash2_conv_ze ze_kernel_dflash2_heads_ze ze_kernel_dflash2_attn_ze ze_kernel_dflash2_select_ze
  ze_kernel_dflash2_topk_ze ze_kernel_dflash2_topk_merge_ze ze_kernel_sample ze_kernel_greedy ze_kernel_swiglu ze_kernel_conv ze_kernel_gdn
  ze_kernel_attn_prep ze_kernel_attn_merge ze_kernel_dense_proj_q8 ze_kernel_q8_pack ze_kernel_q8_xmx
  ze_kernel_dense_exact8 ze_kernel_moe_group ze_kernel_moe_tile_f16 ze_kernel_moe_iq4xs_f16 ze_kernel_moe_q4k_f16 ze_kernel_f16_pack ze_kernel_dense_q5k_f16 ze_kernel_dense_q8_f16 ze_kernel_moe_router_batch ze_kernel_moe_router_block ze_kernel_moe_top ze_kernel_hc_up_q6k ze_kernel_ple_bf16 ze_kernel_ple_bf16_batch
  ze_kernel_dense_q5k ze_kernel_moe_q5k ze_kernel_hc_low ze_kernel_mtp_join ze_kernel_dense_q5k_m ze_kernel_dense_q6k_m
  ze_kernel_hc_down_q8_m ze_kernel_hc_up_q6k_m ze_kernel_dense_proj_q8_m ze_kernel_gdn_accept ze_kernel_ple_conv_m
  ze_kernel_ple_accept ze_kernel_conv_commit ze_kernel_moe_router_m ze_kernel_screen ze_kernel_dense_q6k_screened
  ze_kernel_moe_iq4xs_m ze_kernel_moe_q4k_m ze_kernel_hc_norm_f16 ze_kernel_hc_up_mix_batch ze_kernel_hc_combine_norm
  ze_kernel_tap_copy ze_kernel_mtp_gate ze_kernel_qsa_keys ze_kernel_qsa_score ze_kernel_qsa_select ze_kernel_attn_qsa ze_kernel_route_log ze_kernel_ple_bf16_m ze_kernel_ngram_draft)
add_executable(qwen4_ze_check src/qwen4_ze_check.cpp)
target_link_libraries(qwen4_ze_check PRIVATE qwen4_ze)
add_executable(qwen4_ze_taps_check src/qwen4_ze_taps_check.cpp)
target_link_libraries(qwen4_ze_taps_check PRIVATE qwen4_ze)
add_executable(qwen4_ze_dflash_check src/qwen4_ze_dflash_check.cpp)
target_link_libraries(qwen4_ze_dflash_check PRIVATE qwen4_ze zero_dflash2 qwen4_reference)
add_executable(qwen4_ze_dflash_accept src/qwen4_ze_dflash_accept.cpp)
target_link_libraries(qwen4_ze_dflash_accept PRIVATE qwen4_ze)
target_link_libraries(zero PRIVATE qwen4_ze)

add_executable(ngram_ze_test src/ngram_ze_test.cpp)
target_link_libraries(ngram_ze_test PRIVATE zero_ze)
add_dependencies(ngram_ze_test ze_kernel_ngram_draft)
add_test(NAME ngram_ze COMMAND ngram_ze_test ${CMAKE_CURRENT_BINARY_DIR}/ze)
set_tests_properties(ngram_ze PROPERTIES RUN_SERIAL TRUE)

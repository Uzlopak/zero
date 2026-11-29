cmake_minimum_required(VERSION 3.20)
project(zero LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
find_package(Vulkan REQUIRED)
find_program(GLSLC glslc)
if(NOT GLSLC)
  find_program(GLSLC glslangValidator)
endif()
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/src)
add_library(zero_core src/vk_device.cpp src/vk_buffer.cpp src/vk_pipeline.cpp src/q4k_codec.cpp src/nvfp4_codec.cpp src/nvfp4_moe_reference.cpp src/moe_reference.cpp src/gguf.cpp)
target_sources(zero_core PRIVATE src/nvfp4_gpu.cpp src/nvfp4_real.cpp
  src/tokenizer.cpp src/tokenizer_pretokenize.cpp)
target_link_libraries(zero_core PUBLIC Vulkan::Vulkan)
if(GLSLC)
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/moe_megakernel.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/moe_megakernel.comp -o ${CMAKE_CURRENT_BINARY_DIR}/moe_megakernel.spv
    DEPENDS shaders/moe_megakernel.comp shaders/q4k_dequant.glsl shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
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
  add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_test.spv
    COMMAND ${GLSLC} --target-env=vulkan1.3 -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
      ${CMAKE_CURRENT_SOURCE_DIR}/shaders/xmx_int8_test.comp -o ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_test.spv
    DEPENDS shaders/xmx_int8_test.comp shaders/nvfp4_xmx_int8.glsl shaders/nvfp4_dequant.glsl)
  foreach(xmx_format IN ITEMS INT8 FP16)
    if(xmx_format STREQUAL "INT8")
      set(xmx_shader_file moe_xmx_megakernel.spv)
    else()
      set(xmx_shader_file moe_xmx_megakernel_fp16.spv)
    endif()
    add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/${xmx_shader_file}
      COMMAND ${GLSLC} --target-env=vulkan1.3 -DXMX_${xmx_format}
        -I${CMAKE_CURRENT_SOURCE_DIR}/src -I${CMAKE_CURRENT_SOURCE_DIR}/shaders
        ${CMAKE_CURRENT_SOURCE_DIR}/shaders/moe_xmx_megakernel.comp -o ${CMAKE_CURRENT_BINARY_DIR}/${xmx_shader_file}
      DEPENDS shaders/moe_xmx_megakernel.comp shaders/nvfp4_xmx_int8.glsl shaders/nvfp4_dequant.glsl src/specialization_ids.hpp)
  endforeach()
  add_custom_target(xmx_shader DEPENDS
    ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel.spv
    ${CMAKE_CURRENT_BINARY_DIR}/moe_xmx_megakernel_fp16.spv
    ${CMAKE_CURRENT_BINARY_DIR}/xmx_int8_test.spv)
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
endif()
add_executable(engine_tests src/moe_megakernel_test.cpp src/vk_device_test.cpp src/vk_buffer_test.cpp src/vk_pipeline_test.cpp src/q4k_codec_test.cpp src/nvfp4_codec_test.cpp src/xmx_nvfp4_test.cpp src/nvfp4_moe_reference_test.cpp src/moe_reference_test.cpp src/gguf_test.cpp)
target_sources(engine_tests PRIVATE src/nvfp4_gpu_test.cpp src/tokenizer_test.cpp)
add_executable(gguf_inspect src/gguf_inspect_main.cpp)
target_link_libraries(gguf_inspect PRIVATE zero_core)
target_link_libraries(engine_tests PRIVATE zero_core)
add_executable(megakernel_bench src/bench_main.cpp)
target_link_libraries(megakernel_bench PRIVATE zero_core)
if(TARGET shaders)
  add_dependencies(engine_tests shaders)
  add_dependencies(megakernel_bench shaders)
endif()
enable_testing()
add_executable(nvfp4_phase_pack_test src/nvfp4_phase_pack_test.cpp)
target_link_libraries(nvfp4_phase_pack_test PRIVATE zero_core)
add_test(NAME nvfp4_phase_pack_parity COMMAND nvfp4_phase_pack_test)
add_test(NAME engine_tests COMMAND engine_tests)
add_test(NAME tokenizer COMMAND engine_tests tokenizer)
add_test(NAME nvfp4_xmx_megakernel COMMAND engine_tests --xmx)
add_test(NAME xmx_int8_tile COMMAND engine_tests xmx_int8)
add_test(NAME nvfp4_xmx_phases COMMAND engine_tests --xmx-phases)
set_tests_properties(engine_tests nvfp4_xmx_megakernel xmx_int8_tile nvfp4_xmx_phases PROPERTIES
  WORKING_DIRECTORY ${CMAKE_SOURCE_DIR} RUN_SERIAL TRUE)

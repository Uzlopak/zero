# The independent reference uses the ATen CPU API only. No engine target links LibTorch.
find_package(Torch CONFIG REQUIRED)
find_path(ASR_SNDFILE_INCLUDE sndfile.h REQUIRED)
find_library(ASR_SNDFILE_LIBRARY NAMES sndfile REQUIRED)
find_path(ASR_SOXR_INCLUDE soxr.h REQUIRED)
find_library(ASR_SOXR_LIBRARY NAMES soxr REQUIRED)
add_executable(asr_reference reference.cpp reference_audio.cpp reference_transcript.cpp
  encoder_reference.cpp decoder_reference.cpp)
target_include_directories(asr_reference SYSTEM PRIVATE ${ASR_SNDFILE_INCLUDE} ${ASR_SOXR_INCLUDE})
target_link_libraries(asr_reference PRIVATE qwen_asr_validation zero_utf8proc media_tool_support OpenSSL::Crypto
  ${TORCH_LIBRARIES} ${ASR_SNDFILE_LIBRARY} ${ASR_SOXR_LIBRARY})
# LibTorch's headers require exceptions. Their boundary is the standalone reference main.
target_compile_options(asr_reference PRIVATE -fexceptions -O2)
target_compile_definitions(asr_reference PRIVATE SIMDJSON_EXCEPTIONS=0)
add_dependencies(asr_reference qwen_asr_features_test qwen_asr_stem_test qwen_asr_encoder_test
  qwen_asr_encoder_norm_test qwen_asr_encoder_linear_test qwen_asr_encoder_attention_test
  qwen_asr_decoder_test qwen_asr_transcriber_test)
set_target_properties(asr_reference PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")

add_executable(asr_speech_fixture speech_fixture.cpp)
target_include_directories(asr_speech_fixture SYSTEM PRIVATE ${ASR_SNDFILE_INCLUDE})
target_link_libraries(asr_speech_fixture PRIVATE ${ASR_SNDFILE_LIBRARY})
set_target_properties(asr_speech_fixture PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")

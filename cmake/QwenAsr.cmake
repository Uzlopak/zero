# The tokenizer uses NFC normalization. Allow offline builds to supply the pinned sources.
enable_language(C)
set(ZERO_UTF8PROC_DIR "${CMAKE_BINARY_DIR}/third_party/utf8proc-2.10.0" CACHE PATH
    "Directory with the utf8proc 2.10.0 sources")
set(utf8proc_utf8proc.c_sha256 1f36d14e69e4a5f0658635496f5a9b1f76c418dc36841d2c39d61ab61a258c5d)
set(utf8proc_utf8proc.h_sha256 d947b38124a9f218631b537dd7a367f6a2a6a992c72caa46b3f3e7c81e6138ee)
set(utf8proc_utf8proc_data.c_sha256 6aa28d305d65af54260a3521278715c49c4e2445c9c017e8ebf38da3735422e5)
set(utf8proc_LICENSE.md_sha256 3b510150d34f248a221bb88e1d811238d6c6c18b51231822c42974c39bb07256)
foreach(file IN ITEMS utf8proc.c utf8proc.h utf8proc_data.c LICENSE.md)
  set(path "${ZERO_UTF8PROC_DIR}/${file}")
  if(NOT EXISTS "${path}")
    file(DOWNLOAD "https://raw.githubusercontent.com/JuliaStrings/utf8proc/v2.10.0/${file}"
      "${path}.part" EXPECTED_HASH "SHA256=${utf8proc_${file}_sha256}" TLS_VERIFY ON)
    file(RENAME "${path}.part" "${path}")
  endif()
  file(SHA256 "${path}" digest)
  if(NOT digest STREQUAL utf8proc_${file}_sha256)
    message(FATAL_ERROR "Wrong digest for ${path}")
  endif()
endforeach()
add_library(zero_utf8proc STATIC "${ZERO_UTF8PROC_DIR}/utf8proc.c")
target_include_directories(zero_utf8proc PUBLIC "${ZERO_UTF8PROC_DIR}")
target_compile_definitions(zero_utf8proc PUBLIC UTF8PROC_STATIC)

add_library(qwen_asr_validation STATIC src/qwen-asr/config.cpp src/qwen-asr/weights.cpp src/audio/wav.cpp src/audio/wav_file.cpp
  src/qwen-asr/feature_constants.cpp src/qwen-asr/mel_sparse.cpp src/qwen-asr/feature_compare.cpp
  src/qwen-asr/stem_layout.cpp src/qwen-asr/normalize.cpp src/qwen-asr/tokenizer.cpp src/qwen-asr/prompt.cpp
  src/qwen-asr/output.cpp src/qwen-asr/chunks.cpp src/qwen-asr/stream.cpp src/cli/asr.cpp)
target_link_libraries(qwen_asr_validation PUBLIC zero_core PRIVATE simdjson zero_utf8proc)
add_library(qwen_asr_ze STATIC src/qwen-asr/device_weights.cpp src/qwen-asr/pcm.cpp src/qwen-asr/features.cpp
  src/qwen-asr/stream_pcm.cpp src/qwen-asr/stream_features.cpp
  src/qwen-asr/stem.cpp src/qwen-asr/stem_conv1.cpp src/qwen-asr/encoder.cpp src/qwen-asr/encoder_weights.cpp
  src/qwen-asr/encoder_norm.cpp src/qwen-asr/encoder_linear.cpp src/qwen-asr/encoder_attention.cpp
  src/qwen-asr/decoder.cpp src/qwen-asr/decoder_select.cpp src/qwen-asr/decoder_queue.cpp src/qwen-asr/decoder_state.cpp
  src/qwen-asr/decoder_weights.cpp src/qwen-asr/audio_encoder.cpp src/qwen-asr/transcriber.cpp)
target_link_libraries(qwen_asr_ze PUBLIC qwen_asr_validation zero_ze)
target_sources(zero PRIVATE src/cli/asr_run.cpp)
target_link_libraries(zero PRIVATE qwen_asr_ze)
foreach(kernel IN ITEMS asr_pcm16_to_f32 asr_stft_power asr_mel_validate asr_mel_log_sparse
    asr_mel_max_vec4 asr_mel_scale asr_stem_input asr_stem_conv_tile asr_stem_project8 asr_stem_project1
    asr_encoder_norm asr_encoder_attention asr_encoder_mlp asr_encoder_project
    asr_decoder_embed asr_decoder_norm asr_decoder_linear asr_decoder_linear_prefill asr_decoder_attention asr_decoder_silu
    asr_decoder_head asr_decoder_argmax asr_decoder_linear_pair asr_decoder_head_pair)
  zero_ze_kernel(${kernel})
  add_dependencies(qwen_asr_ze ze_kernel_${kernel})
endforeach()

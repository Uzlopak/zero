# The production path uses Wuffs and the decoder's existing Level Zero runtime.
include("${CMAKE_CURRENT_LIST_DIR}/Wuffs.cmake")
add_library(qwen_vl_codecs STATIC src/qwen-vl/image_format.cpp src/qwen-vl/decode.cpp
  src/qwen-vl/grid.cpp src/qwen-vl/count.cpp)
target_link_libraries(qwen_vl_codecs PUBLIC zero_core PRIVATE zero_wuffs)
target_link_libraries(zero_serve PRIVATE qwen_vl_codecs)

add_library(qwen_vl_validation STATIC src/qwen-vl/config.cpp src/qwen-vl/resize.cpp src/qwen-vl/placement.cpp)
target_link_libraries(qwen_vl_validation PUBLIC qwen_vl_codecs)
add_library(qwen_vl_preprocess STATIC src/qwen-vl/resize_gpu.cpp src/qwen-vl/resize_record.cpp
  src/qwen-vl/preprocess.cpp src/qwen-vl/patch_input.cpp src/qwen-vl/patch_bias.cpp
  src/qwen-vl/patch.cpp src/qwen-vl/patch_conv.cpp src/qwen-vl/patch_conv_post.cpp src/qwen-vl/patch_position.cpp)
target_link_libraries(qwen_vl_preprocess PUBLIC qwen_vl_validation zero_ze)
add_library(qwen_vl_weights STATIC src/qwen-vl/weights.cpp)
target_link_libraries(qwen_vl_weights PUBLIC qwen_vl_validation zero_ze)
add_library(qwen_vl_layer_norm STATIC src/qwen-vl/layer_norm.cpp)
target_link_libraries(qwen_vl_layer_norm PUBLIC zero_ze)
add_library(qwen_vl_pipeline STATIC
  src/qwen-vl/projector.cpp src/qwen-vl/pipeline.cpp src/qwen-vl/tower.cpp src/qwen-vl/tower_plan.cpp
  src/qwen-vl/block.cpp src/qwen-vl/layer_norm_pack.cpp src/qwen-vl/qkv_packed.cpp src/qwen-vl/vision_rope.cpp
  src/qwen-vl/attention.cpp src/qwen-vl/attention_interleaved.cpp src/qwen-vl/attn_projection_packed.cpp
  src/qwen-vl/mlp.cpp src/qwen-vl/merger_fused.cpp src/qwen-vl/merger_matmul_packed.cpp src/qwen-vl/merger_pack.cpp
  src/qwen-vl/projection_cache.cpp src/qwen-vl/projection_batch.cpp src/qwen-vl/projection_batch_overlay.cpp)
target_link_libraries(qwen_vl_pipeline PUBLIC qwen_vl_preprocess qwen_vl_weights qwen_vl_layer_norm)
target_link_libraries(qwen4_ze PRIVATE qwen_vl_pipeline)
foreach(kernel IN ITEMS vl_resize vl_resize_patch vl_patch_input vl_patch_position_ir vl_patch_conv_post
    vl_layer_norm_pack vl_qkv_packed64_slm vl_vision_rope_joint vl_attention_interleaved_qslm
    vl_attention_interleave_nr vl_attention_small_slm vl_attn_projection_pack vl_attn_projection_packed
    vl_mlp_up_fused vl_mlp_down vl_layer_norm_simd8 vl_merger_pack
    vl_merger_matmul_slm vl_merger_input_pack_init vl_merger_bias_finite)
  zero_ze_kernel(${kernel})
  add_dependencies(qwen_vl_pipeline ze_kernel_${kernel})
endforeach()

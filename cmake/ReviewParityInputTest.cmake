# CPU-only regression: invoke with -Dparity=/path/to/model_startup_parity.
if(NOT DEFINED parity OR NOT EXISTS "${parity}")
  message(FATAL_ERROR "ReviewParityInputTest requires -Dparity=<existing executable>")
endif()

set(parent "$ENV{TMPDIR}")
if(parent STREQUAL "")
  set(parent "/tmp")
endif()
string(RANDOM LENGTH 20 ALPHABET abcdef0123456789 nonce)
set(directory "${parent}/zero-review-parity-${nonce}")
set(prompt "${directory}/prompt-directory")
set(model "${directory}/nonexistent.gguf")
set(prefix "${directory}/parity-output")
file(MAKE_DIRECTORY "${prompt}")

# Linux opens a directory as an input stream but fails while reading its bytes.
# An absent model and unreachable ICD independently prevent a model/GPU run.
execute_process(COMMAND "${CMAKE_COMMAND}" -E env --unset=VK_ADD_DRIVER_FILES
    "VK_DRIVER_FILES=${directory}/no-icd.json" "VK_ICD_FILENAMES=${directory}/no-icd.json"
    "${parity}" "${model}" "${prompt}" "${prefix}" 8
  OUTPUT_VARIABLE output ERROR_VARIABLE error RESULT_VARIABLE result TIMEOUT 10)

set(failure "")
# A signal/abort result is not the normal Status -> exit 1 error path. Requiring
# prompt context also distinguishes the old code's later missing-GGUF failure.
if(NOT result STREQUAL "1" OR NOT error MATCHES "parity prompt")
  string(APPEND failure "prompt read did not return contextual IO failure: exit=${result}; stderr=${error}\n")
endif()
if(NOT output STREQUAL "")
  string(APPEND failure "prompt read failure unexpectedly reported parity work: ${output}\n")
endif()
if(EXISTS "${prefix}.f32" OR EXISTS "${prefix}.ids" OR EXISTS "${model}")
  string(APPEND failure "prompt read failure created logits, token IDs or the nonexistent model\n")
endif()
file(REMOVE_RECURSE "${directory}")
if(NOT failure STREQUAL "")
  message(FATAL_ERROR "${failure}")
endif()

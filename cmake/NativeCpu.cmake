option(ZERO_NATIVE_CPU "Target this machine's CPU in optimized builds" ON)
if(ZERO_NATIVE_CPU)
  if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(GNU|Clang)$")
    message(FATAL_ERROR "ZERO_NATIVE_CPU requires GCC or Clang")
  endif()
  set(optimized "$<AND:$<COMPILE_LANGUAGE:CXX>,$<CONFIG:Release,RelWithDebInfo,MinSizeRel>>")
  # FMA must not change float results: tests compare CPU values bit for bit.
  add_compile_options("$<${optimized}:-march=native>" "$<${optimized}:-ffp-contract=off>")
endif()

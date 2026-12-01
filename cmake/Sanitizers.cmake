option(ZERO_ENABLE_SANITIZERS "Enable host AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
if(ZERO_ENABLE_SANITIZERS)
  if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(GNU|Clang)$")
    message(FATAL_ERROR "ZERO_ENABLE_SANITIZERS requires GCC or Clang")
  endif()
  # Instrument every local C++ target, including the bundled parser library.
  add_compile_options($<$<COMPILE_LANGUAGE:CXX>:-O1>
                      $<$<COMPILE_LANGUAGE:CXX>:-g>
                      $<$<COMPILE_LANGUAGE:CXX>:-fno-omit-frame-pointer>
                      $<$<COMPILE_LANGUAGE:CXX>:-fsanitize=address,undefined>
                      $<$<COMPILE_LANGUAGE:CXX>:-fno-sanitize-recover=undefined>)
  add_link_options(-fsanitize=address,undefined -fno-sanitize-recover=undefined)
endif()

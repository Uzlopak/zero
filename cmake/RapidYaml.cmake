# rapidyaml's MIT-licensed single-header release includes c4core and fast_float.
# Set ZERO_RAPIDYAML_DIR to a directory with the pinned ryml.hpp to build offline.
set(zero_rapidyaml_version 0.16.0)
set(zero_rapidyaml_sha256 0d0b8076174cf62f034406b03529fda542ebc9a17506d3bd6d949aedc4bfa6ab)
set(ZERO_RAPIDYAML_DIR "${CMAKE_BINARY_DIR}/third_party/rapidyaml-${zero_rapidyaml_version}"
    CACHE PATH "Directory containing the pinned rapidyaml single header ryml.hpp")
set(zero_rapidyaml_header "${ZERO_RAPIDYAML_DIR}/ryml.hpp")
if(NOT EXISTS "${zero_rapidyaml_header}")
  file(DOWNLOAD
    "https://github.com/biojppm/rapidyaml/releases/download/v${zero_rapidyaml_version}/rapidyaml.v${zero_rapidyaml_version}.singlehdr.hpp"
    "${zero_rapidyaml_header}.part" STATUS status TLS_VERIFY ON)
  list(GET status 0 code)
  if(NOT code EQUAL 0)
    message(FATAL_ERROR "Downloading rapidyaml failed: ${status}. Set ZERO_RAPIDYAML_DIR.")
  endif()
  file(RENAME "${zero_rapidyaml_header}.part" "${zero_rapidyaml_header}")
endif()
file(SHA256 "${zero_rapidyaml_header}" actual)
if(NOT actual STREQUAL zero_rapidyaml_sha256)
  message(FATAL_ERROR "${zero_rapidyaml_header} does not match the pinned rapidyaml hash")
endif()
file(CONFIGURE OUTPUT "${CMAKE_BINARY_DIR}/rapidyaml.cpp" CONTENT
  "#define RYML_SINGLE_HDR_DEFINE_NOW\n#include <ryml.hpp>\n" @ONLY)
add_library(rapidyaml STATIC "${CMAKE_BINARY_DIR}/rapidyaml.cpp")
target_include_directories(rapidyaml SYSTEM PUBLIC "${ZERO_RAPIDYAML_DIR}")
# Accept YAML separation by tabs as well as spaces. Exceptions remain disabled. The assertions stay on in every
# build type: without them malformed input writes past the parser's buffers instead of reporting an error.
target_compile_definitions(rapidyaml PUBLIC RYML_WITH_TAB_TOKENS RYML_USE_ASSERT=1)

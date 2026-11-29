file(GLOB_RECURSE engine_sources "${SOURCE_ROOT}/src/*.cpp" "${SOURCE_ROOT}/src/*.hpp")
foreach(source IN LISTS engine_sources)
  file(READ "${source}" content)
  if(content MATCHES "#[ \t]*include[ \t]*[<\"]stdexcept[>\"]" OR
     content MATCHES "(^|[^A-Za-z0-9_])(throw|try|catch)([^A-Za-z0-9_]|$)")
    message(FATAL_ERROR "No-exceptions policy violation: ${source}")
  endif()
endforeach()

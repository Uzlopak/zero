find_program(ZERO_CARGO cargo HINTS "$ENV{CARGO_HOME}/bin" "$ENV{HOME}/.cargo/bin" REQUIRED)
set(jinja_crate "${CMAKE_CURRENT_SOURCE_DIR}/jinja")
set(jinja_target_dir "${CMAKE_CURRENT_BINARY_DIR}/cargo")
set(ZERO_RUST_TARGET "" CACHE STRING "Rust target triple for the engine toolchain")
if(CMAKE_CROSSCOMPILING AND NOT ZERO_RUST_TARGET AND NOT DEFINED ENV{CARGO_BUILD_TARGET})
  message(FATAL_ERROR "Set ZERO_RUST_TARGET to the Rust target triple for the C++ cross toolchain")
endif()
set(jinja_archive "${CMAKE_CURRENT_BINARY_DIR}/${CMAKE_STATIC_LIBRARY_PREFIX}zero_jinja${CMAKE_STATIC_LIBRARY_SUFFIX}")
set(jinja_cargo_command "${CMAKE_COMMAND}" "-Dcargo=${ZERO_CARGO}" "-Dmanifest=${jinja_crate}/Cargo.toml"
  "-Dtarget_dir=${jinja_target_dir}" "-Dtarget_triple=${ZERO_RUST_TARGET}")
add_custom_command(OUTPUT "${jinja_archive}"
  COMMAND ${jinja_cargo_command} -Dtarget=jinja -Dkind=archive "-Dout=${jinja_archive}"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/BuildJinja.cmake"
  DEPENDS cmake/BuildJinja.cmake cmake/CargoArtifact.cmake "${jinja_crate}/Cargo.toml" "${jinja_crate}/Cargo.lock"
    "${jinja_crate}/src/lib.rs" "${jinja_crate}/src/template.rs" "${jinja_crate}/src/tojson.rs"
    "${jinja_crate}/src/request.rs" "${jinja_crate}/src/generation.rs" "${jinja_crate}/src/pycompat.rs"
    "${jinja_crate}/src/branch_expr.rs" "${jinja_crate}/src/branches.rs"
  COMMENT "Building the static MiniJinja chat renderer" VERBATIM)
add_custom_target(jinja_template_archive DEPENDS "${jinja_archive}")
add_library(zero_jinja STATIC IMPORTED)
set_target_properties(zero_jinja PROPERTIES IMPORTED_LOCATION "${jinja_archive}")
add_dependencies(zero_jinja jinja_template_archive)
add_library(jinja_template_json_writer STATIC src/text/jinja_template_json_writer.cpp)
target_link_libraries(jinja_template_json_writer PRIVATE simdjson)
target_link_libraries(zero_jinja INTERFACE jinja_template_json_writer)

# serde_json is a Cargo dev-dependency used only by this opt-in comparison.
set(jinja_bench_link "-Clink-arg=$<TARGET_FILE:jinja_template_json_writer>"
  "-Clink-arg=$<TARGET_FILE:simdjson>" "-Clink-arg=-lstdc++")
if(ZERO_ENABLE_SANITIZERS)
  list(APPEND jinja_bench_link "-Clink-arg=-fsanitize=address,undefined")
endif()
add_custom_target(jinja_template_json_bench
  COMMAND ${jinja_cargo_command} -Dtarget=jinja_template_json_bench -Dkind=executable
    "-Dout=${CMAKE_CURRENT_BINARY_DIR}/jinja_json_bench" "-Dlink=${jinja_bench_link}"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/BuildJinja.cmake"
  DEPENDS jinja_template_json_writer simdjson USES_TERMINAL VERBATIM)

find_program(ZERO_CARGO cargo HINTS "$ENV{CARGO_HOME}/bin" "$ENV{HOME}/.cargo/bin" REQUIRED)
set(jinja_crate "${CMAKE_CURRENT_SOURCE_DIR}/jinja")
set(jinja_target_dir "${CMAKE_CURRENT_BINARY_DIR}/cargo")
set(jinja_archive "${jinja_target_dir}/release/libjinja.a")
add_custom_command(OUTPUT "${jinja_archive}"
  COMMAND "${ZERO_CARGO}" build --manifest-path "${jinja_crate}/Cargo.toml"
    --target-dir "${jinja_target_dir}" --release --locked
  DEPENDS "${jinja_crate}/Cargo.toml" "${jinja_crate}/Cargo.lock"
    "${jinja_crate}/src/lib.rs" "${jinja_crate}/src/template.rs" "${jinja_crate}/src/tojson.rs"
    "${jinja_crate}/src/request.rs" "${jinja_crate}/src/generation.rs"
  COMMENT "Building the static MiniJinja chat renderer" VERBATIM)
add_custom_target(jinja_template_archive DEPENDS "${jinja_archive}")
add_library(zero_jinja STATIC IMPORTED)
set_target_properties(zero_jinja PROPERTIES IMPORTED_LOCATION "${jinja_archive}")
add_dependencies(zero_jinja jinja_template_archive)
add_library(jinja_template_json_writer STATIC src/jinja_template_json_writer.cpp)
target_link_libraries(jinja_template_json_writer PRIVATE simdjson)
target_link_libraries(zero_jinja INTERFACE jinja_template_json_writer)

# serde_json is a Cargo dev-dependency used only by this opt-in comparison.
set(jinja_bench_link "-Clink-arg=$<TARGET_FILE:jinja_template_json_writer>"
  "-Clink-arg=$<TARGET_FILE:simdjson>" "-Clink-arg=-lstdc++")
if(ZERO_ENABLE_SANITIZERS)
  list(APPEND jinja_bench_link "-Clink-arg=-fsanitize=address,undefined")
endif()
add_custom_target(jinja_template_json_bench
  COMMAND "${ZERO_CARGO}" rustc --manifest-path "${jinja_crate}/Cargo.toml"
    --target-dir "${jinja_target_dir}" --release --locked --example jinja_template_json_bench -- ${jinja_bench_link}
  COMMAND "${jinja_target_dir}/release/examples/jinja_template_json_bench"
  DEPENDS jinja_template_json_writer simdjson USES_TERMINAL VERBATIM)

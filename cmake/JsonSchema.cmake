set(schema_crate "${CMAKE_CURRENT_SOURCE_DIR}/schema")
set(schema_archive "${CMAKE_CURRENT_BINARY_DIR}/${CMAKE_STATIC_LIBRARY_PREFIX}zero_schema${CMAKE_STATIC_LIBRARY_SUFFIX}")
# The Cargo artifact builder also handles target triples for the Jinja archive.
add_custom_command(OUTPUT "${schema_archive}"
  COMMAND "${CMAKE_COMMAND}" "-Dcargo=${ZERO_CARGO}" "-Dmanifest=${schema_crate}/Cargo.toml"
    "-Dtarget_dir=${CMAKE_CURRENT_BINARY_DIR}/cargo" "-Dtarget_triple=${ZERO_RUST_TARGET}"
    -Dtarget=zero_schema -Dkind=archive "-Dout=${schema_archive}"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/BuildJinja.cmake"
  DEPENDS cmake/BuildJinja.cmake cmake/CargoArtifact.cmake "${schema_crate}/Cargo.toml" "${schema_crate}/Cargo.lock"
    "${schema_crate}/src/lib.rs" "${schema_crate}/src/value.rs"
    "${schema_crate}/src/dfa.rs" "${schema_crate}/src/nfa.rs"
    "${schema_crate}/src/grammar.rs" "${schema_crate}/src/grammar_shape.rs"
    "${schema_crate}/src/gbnf.rs" "${schema_crate}/src/gbnf_graph.rs" "${schema_crate}/src/gbnf_stack.rs"
    "${schema_crate}/src/grammar_string.rs" "${schema_crate}/src/grammar_number.rs"
    "${schema_crate}/src/grammar_object.rs" "${schema_crate}/src/grammar_array.rs"
    "${schema_crate}/src/json_document.rs" "${schema_crate}/src/dialect.rs"
    "${schema_crate}/src/grammar_leaves.rs" "${schema_crate}/src/grammar_map.rs"
  COMMENT "Building the static JSON Schema validator" VERBATIM)
add_custom_target(json_schema_archive DEPENDS "${schema_archive}")
add_library(zero_schema STATIC IMPORTED)
set_target_properties(zero_schema PROPERTIES IMPORTED_LOCATION "${schema_archive}")
add_dependencies(zero_schema json_schema_archive)

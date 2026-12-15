# Only the opt-in source build reaches this file. Keep upstream's npm workspace
# beside its sibling libraries and write the production assets into the build tree.
find_program(ZERO_NPM npm REQUIRED)
set(ui_root "${CMAKE_CURRENT_SOURCE_DIR}/web-ui")
set(app "${ui_root}/apps/chat")
set(dist "${CMAKE_CURRENT_BINARY_DIR}/web-ui/dist")
set(installed "${app}/node_modules/.zero-installed")
add_custom_command(OUTPUT "${installed}"
  COMMAND "${ZERO_NPM}" ci --no-fund --no-audit
  COMMAND "${CMAKE_COMMAND}" -E touch "${installed}"
  WORKING_DIRECTORY "${app}"
  DEPENDS "${app}/package.json" "${app}/package-lock.json" "${app}/.npmrc" "${ui_root}/lib/demo/package.json"
  VERBATIM)
file(GLOB_RECURSE ui_sources CONFIGURE_DEPENDS LIST_DIRECTORIES false
  "${app}/src/*" "${app}/scripts/*" "${app}/static/recommended-mcp/*"
  "${ui_root}/lib/*/src/*" "${ui_root}/lib/*/static/*")
file(GLOB ui_config CONFIGURE_DEPENDS
  "${app}/vite.config.ts" "${app}/pwa-assets*.config.ts" "${app}/tsconfig.json"
  "${app}/static/*.json" "${app}/static/sw.js" "${ui_root}/lib/*/package.json")
set(manifest "${CMAKE_CURRENT_BINARY_DIR}/web-ui.inputs")
file(GENERATE OUTPUT "${manifest}" CONTENT "${ui_sources};${ui_config}")
add_custom_command(OUTPUT "${dist}/index.html"
  COMMAND "${CMAKE_COMMAND}" -E env "LLAMA_UI_OUT_DIR=${dist}" VITE_PUBLIC_APP_NAME=Zero
    VITE_PUBLIC_ZERO=true VITE_PUBLIC_AGENTIC=false VITE_PUBLIC_HUGGING_FACE=false "${ZERO_NPM}" run build
  WORKING_DIRECTORY "${app}"
  DEPENDS "${installed}" "${manifest}" ${ui_sources} ${ui_config} "${CMAKE_CURRENT_LIST_FILE}"
  VERBATIM)
add_custom_target(web-ui DEPENDS "${dist}/index.html")
zero_embed_ui(zero "${dist}" GENERATED)

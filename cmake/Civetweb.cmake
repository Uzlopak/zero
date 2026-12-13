# Pinned civetweb source (MIT). This commit carries fixes that the last
# release, v1.16 from 2023, lacks; the commit after it (588860e) does not
# compile. Set ZERO_CIVETWEB_DIR to an unpacked copy to
# build offline.
set(zero_civetweb_commit 3309a6cac05335aa4371a0c3750b42fbe05d3cb4)
set(zero_civetweb_sha256 b99ad9a02783ae92f6cd17a335fbd07547ac80d195876d348fe1c14d4e12533e)
set(ZERO_CIVETWEB_DIR "${CMAKE_BINARY_DIR}/third_party/civetweb-${zero_civetweb_commit}" CACHE PATH
    "Unpacked civetweb source")
if(NOT EXISTS "${ZERO_CIVETWEB_DIR}/src/civetweb.c")
  set(zero_civetweb_archive "${CMAKE_BINARY_DIR}/third_party/civetweb.tar.gz")
  file(DOWNLOAD https://github.com/civetweb/civetweb/archive/${zero_civetweb_commit}.tar.gz
    "${zero_civetweb_archive}" EXPECTED_HASH SHA256=${zero_civetweb_sha256} TLS_VERIFY ON)
  file(ARCHIVE_EXTRACT INPUT "${zero_civetweb_archive}" DESTINATION "${CMAKE_BINARY_DIR}/third_party")
endif()
enable_language(C)
# src/serve/civetweb_peer.c includes civetweb.c and adds a disconnect check.
add_library(civetweb STATIC "${CMAKE_CURRENT_SOURCE_DIR}/src/serve/civetweb_peer.c")
target_include_directories(civetweb PRIVATE "${ZERO_CIVETWEB_DIR}/src")
target_include_directories(civetweb SYSTEM PUBLIC "${ZERO_CIVETWEB_DIR}/include")
# A plain HTTP API server: no TLS, CGI, file serving or form uploads.
# USE_IPV6: --host takes an IPv6 address too.
target_compile_definitions(civetweb PRIVATE NO_SSL NO_CGI NO_FILES USE_IPV6)
target_link_libraries(civetweb PUBLIC Threads::Threads ${CMAKE_DL_LIBS})
if(WIN32)
  target_link_libraries(civetweb PUBLIC ws2_32)
endif()

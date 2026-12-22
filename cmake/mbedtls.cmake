# mbedtls.cmake — Mbed TLS for the DESKTOP build (on ESP-IDF the library comes
# with the SDK: the component just REQUIRES mbedtls).
#
# What the recorder takes from it: SHA-256, elliptic curves (P-256), X.509
# certificates and signing requests, and the TLS handshake for its uploads.
#
# Version: the SAME release ESP-IDF 6.x ships (4.1.1), so the desktop and the
# chip run the same crypto code. Mbed TLS 4 has two parts:
#
#   tfpsacrypto   the algorithms, behind the PSA Crypto API (psa_generate_key,
#                 psa_hash_compute, psa_sign_hash ...). The old per-algorithm
#                 API (mbedtls_sha256(), mbedtls_ecdsa_...) is gone in 4.x.
#   mbedx509      certificates
#   mbedtls       TLS
#
# The recorder needs nothing beyond the library's default configuration
# (ALPN for HTTP/2 over TLS, TLS 1.2 and 1.3, certificate dates checked, CSR
# writing are all on by default), so there is no user configuration file.
#
# The first configure downloads the release archive (7 MB) into the build
# folder and checks its SHA-256 against the value published on the release
# page. To build without network access, point CMake at an unpacked copy:
#
#   cmake -B build -DFETCHCONTENT_SOURCE_DIR_MBEDTLS=/path/to/mbedtls-4.1.1
#
# This file is included BEFORE the project's own warning and C++ flags are
# set, so those do not apply to the library's C code.

# Already there (a parent project built it, perhaps with its own configuration
# file): link that one, do not fetch a second copy.
set(CMAF_MBEDTLS_LIBS mbedtls mbedx509 tfpsacrypto)
if(TARGET mbedtls AND TARGET mbedx509 AND TARGET tfpsacrypto)
  return()
endif()

include(FetchContent)

set(CMAF_MBEDTLS_VERSION 4.1.1)
FetchContent_Declare(mbedtls
  URL https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-${CMAF_MBEDTLS_VERSION}/mbedtls-${CMAF_MBEDTLS_VERSION}.tar.bz2
  URL_HASH SHA256=3359a349e23db3d5536fcee032ae7b2ecbfc08972fab643089b5cbf2a375c98c
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)

# Only the three static libraries: no sample programs, no tests of theirs.
set(ENABLE_PROGRAMS OFF CACHE BOOL "" FORCE)
set(ENABLE_TESTING OFF CACHE BOOL "" FORCE)
set(MBEDTLS_FATAL_WARNINGS OFF CACHE BOOL "" FORCE)   # a newer compiler must not break our build
set(DISABLE_PACKAGE_CONFIG_AND_INSTALL ON CACHE BOOL "" FORCE)

FetchContent_GetProperties(mbedtls)
if(NOT mbedtls_POPULATED)
  FetchContent_Populate(mbedtls)
  # EXCLUDE_FROM_ALL: build only what our targets link.
  add_subdirectory(${mbedtls_SOURCE_DIR} ${mbedtls_BINARY_DIR} EXCLUDE_FROM_ALL)
endif()

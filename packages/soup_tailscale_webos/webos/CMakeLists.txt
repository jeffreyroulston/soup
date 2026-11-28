cmake_minimum_required(VERSION 3.10)
project(soup_tailscale_webos LANGUAGES NONE)

# Built by `task v2:webos:tailscale` (tool/build_libtailscale.sh) before
# flutter-webos builds the app; installed into the IPK's lib/.
set(SOUP_LIBTAILSCALE "${CMAKE_CURRENT_SOURCE_DIR}/prebuilt/libtailscale.so")
if(NOT EXISTS "${SOUP_LIBTAILSCALE}")
  message(FATAL_ERROR
    "${SOUP_LIBTAILSCALE} is missing. Build it with `task v2:webos:tailscale` "
    "(task v2:webos:build runs it).")
endif()

# This value is used when generating builds using this plugin, so it must
# not be changed.
set(soup_tailscale_webos_bundled_libraries
  "${SOUP_LIBTAILSCALE}"
  PARENT_SCOPE
)

# CI experiment (fork only, not for upstream): check that the PDB carries debug info,
# as upload_debug_files.cmake does before uploading to Sentry, without uploading.
set(LOCAL_ROOT_PATH "${CMAKE_CURRENT_LIST_DIR}/_deps")
set(EXTDEPS_DIR "${CMAKE_SOURCE_DIR}/muse_deps" CACHE PATH "muse_deps checkout")
include("${EXTDEPS_DIR}/buildtools/manifest.cmake")
require_tool(sentry-cli)
get_property(_bin_dir GLOBAL PROPERTY sentry-cli_BIN_DIR)
set(SENTRY_CLI "${_bin_dir}/sentry-cli.exe")
foreach(FILE build.release/Audacity4.pdb build.install/bin/Audacity4.exe)
    file(SIZE ${FILE} _size)
    message(STATUS "----- ${FILE}: ${_size} bytes")
    execute_process(COMMAND ${SENTRY_CLI} debug-files check ${FILE})
endforeach()

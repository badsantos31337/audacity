# Common settings of the build scripts.
#
# Options:
# - BUILD_MODE:     devel, nightly, testing or stable (required)
# - BUILD_NUMBER:   (required)
# - BUILD_REVISION: defaults to the revision that is checked out
# - FLAVOUR:        release (default) or checks: for pull requests and merges, with sanitizers
#
# Also sets:
# - APP_BUILD_MODE: the value of AU4_BUILD_MODE for this build mode
# - APP_SUFFIX:     distinguishes the build modes in the names of installed files
# - UNIT_TESTS_ARGS: CMake arguments to leave out the unit tests, if BUILD_UNIT_TESTS is OFF
# - DEBUG_INFO_ARGS: CMake arguments for release builds, to omit unneeded debug information
# - PRESET_SUFFIX:  "-checks" for the checks flavour, see CMakePresets.json

set(BUILD_MODE "" CACHE STRING "Build mode")
set(BUILD_NUMBER "" CACHE STRING "Build number")
set(BUILD_REVISION "" CACHE STRING "Build revision")
set(FLAVOUR "release" CACHE STRING "Flavour: release, checks")
option(BUILD_UNIT_TESTS "Build the unit tests together with the app" ON)

if (NOT BUILD_NUMBER)
    message(FATAL_ERROR "not set BUILD_NUMBER")
endif()

if (NOT BUILD_REVISION)
    execute_process(
        COMMAND git rev-parse --short=7 HEAD
        WORKING_DIRECTORY ${CMAKE_CURRENT_LIST_DIR}
        OUTPUT_VARIABLE BUILD_REVISION
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if (NOT BUILD_REVISION)
        message(FATAL_ERROR "not set BUILD_REVISION, and unable to get it from git")
    endif()
endif()

if (BUILD_MODE STREQUAL "devel")
    set(APP_BUILD_MODE "dev")
    set(APP_SUFFIX "dev")
elseif(BUILD_MODE STREQUAL "nightly")
    set(APP_BUILD_MODE "dev")
    set(APP_SUFFIX "nightly")
elseif(BUILD_MODE STREQUAL "testing")
    set(APP_BUILD_MODE "testing")
    set(APP_SUFFIX "testing")
elseif(BUILD_MODE STREQUAL "stable")
    set(APP_BUILD_MODE "release")
    set(APP_SUFFIX "")
else()
    message(FATAL_ERROR "BUILD_MODE not set or not valid: '${BUILD_MODE}'")
endif()

set(UNIT_TESTS_ARGS)
if (NOT BUILD_UNIT_TESTS)
    set(UNIT_TESTS_ARGS -DMUSE_ENABLE_UNIT_TESTS=OFF)
endif()

set(DEBUG_INFO_ARGS)
set(PRESET_SUFFIX "")
if (FLAVOUR STREQUAL "checks")
    set(PRESET_SUFFIX "-checks")
elseif ("$ENV{DO_UPLOAD_SYMBOLS}" STREQUAL "false")
    # Omit debug information to reduce the size of the compiler cache.
    set(DEBUG_INFO_ARGS
        -DCMAKE_MSVC_DEBUG_INFORMATION_FORMAT=
        "-DCMAKE_C_FLAGS_RELWITHDEBINFO=-O2 -DNDEBUG"
        "-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O2 -DNDEBUG"
    )
endif()

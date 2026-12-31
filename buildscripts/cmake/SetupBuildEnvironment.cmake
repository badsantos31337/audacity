
include(GetCompilerInfo)
include(GetBuildType)
include(GetPlatformInfo)

set(BUILD_SHARED_LIBS OFF)
set(SHARED_LIBS_INSTALL_DESTINATION ${CMAKE_INSTALL_PREFIX}/bin)

set(CMAKE_UNITY_BUILD_BATCH_SIZE 12)

if (CC_IS_GCC)
    message(STATUS "Using Compiler GCC ${CMAKE_CXX_COMPILER_VERSION}")

    set(CMAKE_CXX_FLAGS_DEBUG   "-g")
    set(CMAKE_CXX_FLAGS_RELEASE "-O2")

    if (MUE_COMPILE_USE_SHARED_LIBS_IN_DEBUG AND BUILD_IS_DEBUG)
        set(BUILD_SHARED_LIBS ON)
    endif()

    if (MUSE_COMPILE_ASAN)
        add_compile_options("-fsanitize=address")
        add_compile_options("-fno-omit-frame-pointer")
        link_libraries("-fsanitize=address")
        if (CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64")
            # The check for using stack variables after the function has returned makes programs
            # up to 80 times slower with GCC on arm64
            add_compile_options("SHELL:--param asan-use-after-return=0")
        endif()
    endif()

    if (MUSE_COMPILE_UBSAN)
        # The same set of checks as in the framework, see its SetupBuildEnvironment.cmake
        add_compile_options(-fsanitize=undefined -fno-omit-frame-pointer -fno-sanitize=alignment)
        if (NOT MUSE_COMPILE_UBSAN_RECOVER)
            add_compile_options(-fno-sanitize-recover=undefined)
        endif()
        add_compile_options($<$<COMPILE_LANGUAGE:CXX,OBJCXX>:-fno-sanitize=vptr>)
        if (MUSE_COMPILE_ASAN)
            add_compile_options(-fno-sanitize=null,object-size,pointer-overflow)
        endif()
        link_libraries("-fsanitize=undefined")
    endif()

elseif(CC_IS_MSVC)
    message(STATUS "Using Compiler MSVC ${CMAKE_CXX_COMPILER_VERSION}")

    set(CMAKE_CXX_FLAGS                 "/MP /EHsc /utf-8 /bigobj")
    set(CMAKE_C_FLAGS                   "/MP /utf-8")
    # Debug info format comes from CMAKE_MSVC_DEBUG_INFORMATION_FORMAT (policy CMP0141):
    # /Zi by default, /Z7 when a compiler cache is used (see SetupCompilerCache).
    set(CMAKE_CXX_FLAGS_DEBUG           "/MDd /Ob0 /Od /RTC1")
    set(CMAKE_CXX_FLAGS_RELEASE         "/MD /O2 /Ob2")
    set(CMAKE_CXX_FLAGS_RELWITHDEBINFO  "/MD /O2 /Ob1")
    set(CMAKE_C_FLAGS_DEBUG             "/MDd /Ob0 /Od /RTC1")
    set(CMAKE_C_FLAGS_RELEASE           "/MD /O2 /Ob2")
    set(CMAKE_C_FLAGS_RELWITHDEBINFO    "/MD /O2 /Ob1")

    if (MUSE_COMPILE_ASAN)
        # Incompatible with /RTC1. C5072 asks for debug info, which would make the ccache several times larger
        set(CMAKE_CXX_FLAGS_DEBUG           "/MDd /Ob0 /Od")
        set(CMAKE_C_FLAGS_DEBUG             "/MDd /Ob0 /Od")
        set(CMAKE_CXX_FLAGS_RELWITHDEBINFO  "/MD /O1")
        set(CMAKE_C_FLAGS_RELWITHDEBINFO    "/MD /O1")
        add_compile_options(/fsanitize=address /wd5072)
        # Prebuilt dependencies are built without ASan, and MSVC refuses to link them with annotated containers
        add_definitions(-D_DISABLE_STL_ANNOTATION -D_DISABLE_VECTOR_ANNOTATION -D_DISABLE_STRING_ANNOTATION -D_DISABLE_OPTIONAL_ANNOTATION)
    endif()

    # https://learn.microsoft.com/en-us/cpp/build/reference/dynamicbase?view=msvc-170
    # can't be disabled on arm, DM: why is this needed anyway?
    if (NOT CMAKE_CXX_COMPILER_ARCHITECTURE_ID MATCHES "[Aa][Rr][Mm]64")
        set(CMAKE_EXE_LINKER_FLAGS      "/DYNAMICBASE:NO")
    endif()

    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)

    add_definitions(-DWIN32)
    add_definitions(-D_WIN32)
    add_definitions(-D_WINDOWS)
    add_definitions(-D_UNICODE)
    add_definitions(-DUNICODE)
    add_definitions(-D_USE_MATH_DEFINES)
    add_definitions(-DNOMINMAX)

    # Modern MSVC (incl. ARM64) provides lrint/lrintf in math.h. AU3 sets these
    # (via check_symbol_exists) so au3's float_cast.h uses the math.h path; the
    # AU4 build compiles au3 sources without that, so on ARM64 float_cast.h fell
    # to an `#else` that #defines lrint/lrintf as `(int)`-cast macros, clobbering
    # <cmath>. Define them here; no-op on x86/x64, which hit earlier branches.
    add_definitions(-DHAVE_LRINT=1)
    add_definitions(-DHAVE_LRINTF=1)

elseif(CC_IS_MINGW)
    message(STATUS "Using Compiler MINGW ${CMAKE_CXX_COMPILER_VERSION}")

    set(CMAKE_CXX_FLAGS_DEBUG   "-g")
    set(CMAKE_CXX_FLAGS_RELEASE "-O2")

    if (MUE_COMPILE_USE_SHARED_LIBS_IN_DEBUG AND BUILD_IS_DEBUG)
        set(BUILD_SHARED_LIBS ON)
    endif()

    # -mno-ms-bitfields see #22048
    set(CMAKE_CXX_FLAGS         "${CMAKE_CXX_FLAGS} -mno-ms-bitfields")
    if (NOT MUSE_COMPILE_BUILD_64)
        set(CMAKE_EXE_LINKER_FLAGS "-Wl,--large-address-aware")
    endif()

    add_definitions(-D_UNICODE)
    add_definitions(-DUNICODE)

elseif(CC_IS_CLANG)
    message(STATUS "Using Compiler CLANG ${CMAKE_CXX_COMPILER_VERSION}")

    set(CMAKE_CXX_FLAGS_DEBUG   "-g")
    set(CMAKE_CXX_FLAGS_RELEASE "-O2")

    if (OS_IS_LIN)
        add_link_options("-latomic")
    endif()

    if (MUSE_COMPILE_ASAN)
        add_compile_options("-fsanitize=address")
        add_compile_options("-fno-omit-frame-pointer")
        link_libraries("-fsanitize=address")
        if (OS_IS_MAC)
            # Off at run time on macOS anyway, without it the files compile faster
            add_compile_options("-fsanitize-address-use-after-return=never")
        endif()
    endif()

    if (MUSE_COMPILE_UBSAN)
        # The same set of checks as in the framework, see its SetupBuildEnvironment.cmake
        add_compile_options(-fsanitize=undefined -fno-omit-frame-pointer -fno-sanitize=alignment)
        if (NOT MUSE_COMPILE_UBSAN_RECOVER)
            add_compile_options(-fno-sanitize-recover=undefined)
        endif()
        add_compile_options($<$<COMPILE_LANGUAGE:CXX,OBJCXX>:-fno-sanitize=vptr>)
        if (MUSE_COMPILE_ASAN)
            add_compile_options(-fno-sanitize=null,object-size,pointer-overflow)
        endif()
        link_libraries("-fsanitize=undefined")
    endif()

    # On MacOS with clang there are problems with debugging
    # - the value of the std::u16string is not visible.
    if (BUILD_IS_DEBUG AND MUSE_COMPILE_STRING_DEBUG_HACK)
        add_definitions(-DMUSE_STRING_DEBUG_HACK)
    endif()

elseif(CC_IS_EMSCRIPTEN)
    message(STATUS "Using Compiler Emscripten ${CMAKE_CXX_COMPILER_VERSION}")

    set(EMCC_CMAKE_TOOLCHAIN "" CACHE FILEPATH "Path to EMCC CMake Emscripten.cmake")
    set(EMCC_INCLUDE_PATH "." CACHE PATH "Path to EMCC include dir")
    set(EMCC_COMPILE_FLAGS "--bind -o .html --preload-file ../../files")

    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/public_html)
    set(CMAKE_EXECUTABLE_SUFFIX ".html")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${EMCC_COMPILE_FLAGS}")
    set(CMAKE_TOOLCHAIN_FILE ${EMCC_CMAKE_TOOLCHAIN})
    set(CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE)

    #for QtCreator
    include_directories(AFTER
        ${EMCC_INCLUDE_PATH}
        ${EMCC_INCLUDE_PATH}/libcxx
        ${EMCC_INCLUDE_PATH}/libc
    )

else()
    message(FATAL_ERROR "Unsupported Compiler CMAKE_CXX_COMPILER_ID: ${CMAKE_CXX_COMPILER_ID}")
endif()

##
# Setup compile warnings
##
include(SetupCompileWarnings)

# Common
string(TOUPPER ${CMAKE_BUILD_TYPE} _BUILD_TYPE)
if(_BUILD_TYPE MATCHES "DEBUG") #Debug

    add_definitions(-DQT_QML_DEBUG)

else() #Release

    # QT_NO_DEBUG is needed with the asserts too, because the Qt libraries are release ones
    add_definitions(-DQT_NO_DEBUG)
    if (MUSE_COMPILE_ASSERTS)
        add_definitions(-DQT_FORCE_ASSERTS)
        # CMake puts NDEBUG into the default flags of the optimized configurations
        foreach(_lang C CXX)
            foreach(_config RELEASE RELWITHDEBINFO MINSIZEREL)
                string(REGEX REPLACE "[/-]DNDEBUG" "" CMAKE_${_lang}_FLAGS_${_config} "${CMAKE_${_lang}_FLAGS_${_config}}")
            endforeach()
        endforeach()
    else()
        add_definitions(-DNDEBUG)
    endif()

endif()


# APPLE specific
if (OS_IS_MAC)
    if (MUE_COMPILE_QT5_COMPAT)
        if (MUSE_COMPILE_MACOS_APPLE_SILICON)
            set(CMAKE_OSX_ARCHITECTURES ) # leave empty, use default
        else()
            set(CMAKE_OSX_ARCHITECTURES x86_64)
        endif()

        if (CMAKE_OSX_ARCHITECTURES)
            message(STATUS "Building for architecture(s) ${CMAKE_OSX_ARCHITECTURES}")
        else()
            message(STATUS "Building for default architecture(s)")
        endif()
    endif() #MUE_COMPILE_QT5_COMPAT

    set(MACOSX_DEPLOYMENT_TARGET 13.0)
    set(CMAKE_OSX_DEPLOYMENT_TARGET 13.0)
endif(OS_IS_MAC)


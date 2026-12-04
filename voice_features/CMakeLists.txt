cmake_minimum_required(VERSION 3.18)
project(ekstraktor_glosu C CXX)

# Praat 6.1.38 sources with Parselmouth's CMake files (git submodule, tag v0.4.7). GPL-3.0.
set(PARSELMOUTH_DIR ${CMAKE_CURRENT_SOURCE_DIR}/third_party/parselmouth CACHE PATH "Parselmouth source tree")
if (ANDROID OR IOS)
    set(_EKSTRAKTOR_FFI_DEFAULT ON)
else ()
    set(_EKSTRAKTOR_FFI_DEFAULT OFF)
endif ()
option(EKSTRAKTOR_FFI "Build the libglos shared library (C API for dart:ffi)" ${_EKSTRAKTOR_FFI_DEFAULT})

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if (NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif ()
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

if (MSVC)
    add_compile_options(/permissive- /Zc:inline /utf-8 /MP)
    add_compile_definitions(_CRT_SECURE_NO_WARNINGS UNICODE NOMINMAX _USE_MATH_DEFINES)
endif ()

set(GLOS_SOURCES
    src/ekstraktor.cpp src/dsp.cpp src/audio_io.cpp src/segmentacja.cpp
    src/samogloski.cpp)

if (NOT EXISTS ${PARSELMOUTH_DIR}/praat/CMakeLists.txt)
    message(FATAL_ERROR "Praat sources not found in ${PARSELMOUTH_DIR}. Run: git submodule update --init --recursive")
endif ()
add_subdirectory(${PARSELMOUTH_DIR}/extern ${CMAKE_BINARY_DIR}/fmt EXCLUDE_FROM_ALL)
add_subdirectory(${PARSELMOUTH_DIR}/praat ${CMAKE_BINARY_DIR}/praat EXCLUDE_FROM_ALL)
if (IOS)
    target_compile_options(praat PRIVATE -include "${CMAKE_CURRENT_SOURCE_DIR}/src/ios_compat.h")
endif ()
add_library(glos_core STATIC ${GLOS_SOURCES} src/praat_native.cpp)
target_link_libraries(glos_core PUBLIC praat)
target_include_directories(glos_core PUBLIC src)

if (EKSTRAKTOR_FFI)
    add_library(glos SHARED src/glos_ffi.cpp)
    target_link_libraries(glos PRIVATE glos_core)
    if (ANDROID)
        target_link_options(glos PRIVATE -Wl,--gc-sections)
    elseif (IOS)
        if (NOT CMAKE_OSX_DEPLOYMENT_TARGET)
            set(CMAKE_OSX_DEPLOYMENT_TARGET "16.0")
        endif ()
        target_link_options(glos PRIVATE -Wl,-dead_strip)
        set_target_properties(glos PROPERTIES
            FRAMEWORK TRUE
            MACOSX_RPATH TRUE
            INSTALL_NAME_DIR "@rpath"
            BUILD_WITH_INSTALL_RPATH TRUE
            MACOSX_FRAMEWORK_IDENTIFIER "com.phoniatrics.glos"
            MACOSX_FRAMEWORK_SHORT_VERSION_STRING "1.0.0"
            MACOSX_FRAMEWORK_BUNDLE_VERSION "1"
            MACOSX_FRAMEWORK_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/ios/FrameworkInfo.plist.in"
        )
    endif ()
endif ()

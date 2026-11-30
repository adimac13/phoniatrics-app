cmake_minimum_required(VERSION 3.18)
project(ekstraktor_glosu C CXX)

# Praat 6.1.38 sources with Parselmouth's CMake files (git submodule, tag v0.4.7). GPL-3.0.
set(PARSELMOUTH_DIR ${CMAKE_CURRENT_SOURCE_DIR}/third_party/parselmouth CACHE PATH "Parselmouth source tree")
option(EKSTRAKTOR_PYTHON_BACKEND "Use parselmouth through embedded Python instead of native Praat (desktop only)" OFF)
option(EKSTRAKTOR_CLI "Build the ekstraktor_glosu command-line tool" ON)
option(EKSTRAKTOR_FFI "Build the libglos shared library (C API for dart:ffi)" ${ANDROID})
option(EKSTRAKTOR_JNI "Build libglos_jni for the sample Kotlin app" OFF)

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
    src/samogloski.cpp src/perturbacja.cpp)

if (EKSTRAKTOR_PYTHON_BACKEND)
    find_package(Python3 REQUIRED COMPONENTS Interpreter Development.Embed)
    execute_process(COMMAND ${Python3_EXECUTABLE} -c "import sys; print(sys.base_prefix)"
                    OUTPUT_VARIABLE PY_HOME OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND ${Python3_EXECUTABLE} -c "import parselmouth, os; print(os.path.dirname(os.path.dirname(parselmouth.__file__)))"
                    OUTPUT_VARIABLE PY_SITE OUTPUT_STRIP_TRAILING_WHITESPACE)
    file(TO_CMAKE_PATH "${PY_HOME}" PY_HOME)
    file(TO_CMAKE_PATH "${PY_SITE}" PY_SITE)
    add_library(glos_core STATIC ${GLOS_SOURCES} src/praat_bridge_python.cpp)
    target_link_libraries(glos_core PUBLIC Python3::Python)
    target_compile_definitions(glos_core PRIVATE DEFAULT_PYTHONHOME="${PY_HOME}" DEFAULT_SITE_PACKAGES="${PY_SITE}")
else ()
    if (NOT EXISTS ${PARSELMOUTH_DIR}/praat/CMakeLists.txt)
        message(FATAL_ERROR "Praat sources not found in ${PARSELMOUTH_DIR}. Run: git submodule update --init --recursive")
    endif ()
    add_subdirectory(${PARSELMOUTH_DIR}/extern ${CMAKE_BINARY_DIR}/fmt EXCLUDE_FROM_ALL)
    add_subdirectory(${PARSELMOUTH_DIR}/praat ${CMAKE_BINARY_DIR}/praat EXCLUDE_FROM_ALL)
    add_library(glos_core STATIC ${GLOS_SOURCES} src/praat_native.cpp)
    target_link_libraries(glos_core PUBLIC praat)
endif ()
target_include_directories(glos_core PUBLIC src)

if (EKSTRAKTOR_FFI)
    add_library(glos SHARED src/glos_ffi.cpp)
    target_link_libraries(glos PRIVATE glos_core)
    if (ANDROID)
        target_link_options(glos PRIVATE -Wl,--gc-sections)
    endif ()
endif ()

if (ANDROID AND EKSTRAKTOR_JNI)
    add_library(glos_jni SHARED android/app/src/main/cpp/glos_jni.cpp)
    target_link_libraries(glos_jni PRIVATE glos_core log)
endif ()

if (NOT ANDROID AND EKSTRAKTOR_CLI)
    add_executable(ekstraktor_glosu src/main.cpp)
    target_link_libraries(ekstraktor_glosu PRIVATE glos_core)
endif ()

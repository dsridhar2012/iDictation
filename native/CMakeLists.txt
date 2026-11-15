cmake_minimum_required(VERSION 3.18)
project(idictation_whisper LANGUAGES C CXX)

if(NOT DEFINED WHISPER_CPP_DIR OR NOT EXISTS "${WHISPER_CPP_DIR}/include/whisper.h")
  message(FATAL_ERROR "Set WHISPER_CPP_DIR to a built whisper.cpp checkout.")
endif()

add_library(idictation_whisper SHARED whisper_bridge.cpp)
target_include_directories(idictation_whisper PRIVATE "${WHISPER_CPP_DIR}/include")
target_link_libraries(idictation_whisper PRIVATE whisper)
target_compile_features(idictation_whisper PRIVATE cxx_std_17)

cmake_minimum_required(VERSION 3.22.1)
project(analog_lab_native)

add_library(analog_lab_native SHARED native_tile_encoder.cpp)

target_link_libraries(
    analog_lab_native
    android
    dl
    log
)

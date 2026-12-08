cmake_minimum_required(VERSION 3.22)
project(Ceraph LANGUAGES C CXX)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(CMAKE_C_FLAGS_DEBUG     "-g -O0")
set(CMAKE_CXX_FLAGS_DEBUG   "-g -O0")
set(CMAKE_C_FLAGS_RELEASE   "-O2 -DNDEBUG")
set(CMAKE_CXX_FLAGS_RELEASE "-O2 -DNDEBUG")

set(TP     ${CMAKE_SOURCE_DIR}/third_party)
set(CIMGUI ${TP}/cimgui)
set(IMGUI  ${CIMGUI}/imgui)

set(SDL_SHARED       OFF CACHE BOOL "" FORCE)
set(SDL_STATIC       ON  CACHE BOOL "" FORCE)
set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
set(SDL_EXAMPLES     OFF CACHE BOOL "" FORCE)
add_subdirectory(${TP}/SDL EXCLUDE_FROM_ALL)

set(FT_DISABLE_ZLIB     ON CACHE BOOL "" FORCE)
set(FT_DISABLE_BZIP2    ON CACHE BOOL "" FORCE)
set(FT_DISABLE_PNG      ON CACHE BOOL "" FORCE)
set(FT_DISABLE_HARFBUZZ ON CACHE BOOL "" FORCE)
set(FT_DISABLE_BROTLI   ON CACHE BOOL "" FORCE)
add_subdirectory(${TP}/freetype EXCLUDE_FROM_ALL)

add_library(glad INTERFACE)
target_include_directories(glad SYSTEM INTERFACE ${TP}/glad/include)

add_library(stb INTERFACE)
target_include_directories(stb SYSTEM INTERFACE ${TP}/stb)

add_library(cimgui STATIC
  ${CIMGUI}/cimgui.cpp
  ${CIMGUI}/cimgui_impl.cpp
  ${IMGUI}/imgui.cpp
  ${IMGUI}/imgui_draw.cpp
  ${IMGUI}/imgui_tables.cpp
  ${IMGUI}/imgui_widgets.cpp
  ${IMGUI}/imgui_demo.cpp
  ${IMGUI}/backends/imgui_impl_sdl3.cpp
  ${IMGUI}/backends/imgui_impl_opengl3.cpp
  ${IMGUI}/misc/freetype/imgui_freetype.cpp)
target_include_directories(cimgui SYSTEM PUBLIC ${CIMGUI})
target_include_directories(cimgui PRIVATE ${IMGUI} ${IMGUI}/backends)
target_compile_definitions(cimgui
  PUBLIC
    "IMGUI_USER_CONFIG=\"../cimconfig.h\""
    "IMGUI_IMPL_API=extern \"C\""
    IMGUI_DISABLE_OBSOLETE_FUNCTIONS=1
    IMGUI_ENABLE_FREETYPE
    IMGUI_ENABLE_STB_TRUETYPE
  INTERFACE
    CIMGUI_DEFINE_ENUMS_AND_STRUCTS=1
    CIMGUI_USE_SDL3=1
    CIMGUI_USE_OPENGL3=1)
target_link_libraries(cimgui PUBLIC SDL3::SDL3 freetype)

file(GLOB_RECURSE CERAPH_SRC CONFIGURE_DEPENDS ${CMAKE_SOURCE_DIR}/src/*.c)

add_executable(ceraph ${CERAPH_SRC})
target_include_directories(ceraph PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_compile_options(ceraph PRIVATE -Wall -Wextra)
target_link_libraries(ceraph PRIVATE cimgui glad stb SDL3::SDL3)

if(WIN32)
  set_target_properties(ceraph PROPERTIES OUTPUT_NAME Ceraph)
  target_link_options(ceraph PRIVATE -static)
  if(CMAKE_BUILD_TYPE STREQUAL "Release")
    set_target_properties(ceraph PROPERTIES WIN32_EXECUTABLE ON)
  endif()
else()
  target_link_libraries(ceraph PRIVATE m)
endif()

add_custom_target(assets ALL
  COMMAND ${CMAKE_COMMAND} -E rm -rf $<TARGET_FILE_DIR:ceraph>/assets
  COMMAND ${CMAKE_COMMAND} -E copy_directory
          ${CMAKE_SOURCE_DIR}/assets $<TARGET_FILE_DIR:ceraph>/assets
  VERBATIM)

# Set minimum version for compatibility reasons
cmake_minimum_required(VERSION 3.16)

# Detail the project we are going to build and the lang
project(SatelliteTracker LANGUAGES CXX)

# Defines the std version of the language
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(OpenSSL REQUIRED)

# These are files called by the executable with this name. More executables can be created with different names and called.
add_executable(SatelliteTracker 
    #src/main.cpp # - removing this for now as everything is in server.cpp
    src/server.cpp
    src/domain/TimeUtils.cpp
    src/domain/Tle.cpp
    src/frames/FrameTransforms.cpp
    src/domain/sgp4Propagator.cpp
    src/domain/PassPrediction.cpp
)

# SGP4 and hhtpLib
add_library(sgp4
    external/sgp4/sgp4.cpp
)
set_source_files_properties(
    external/sgp4/SGP4.cpp
    PROPERTIES COMPILE_FLAGS "-fno-sanitize=address"
)

# The app is linked to it
target_include_directories(sgp4 PUBLIC external/sgp4)
target_include_directories(SatelliteTracker PRIVATE external/httpLib)
target_link_libraries(SatelliteTracker PRIVATE sgp4)
 
set(OPENSSL_ROOT_DIR /opt/homebrew/opt/openssl@3)
find_package(OpenSSL 3.0 REQUIRED)

# Enables HTTPS in cpp-httplib
target_compile_definitions(SatelliteTracker PRIVATE CPPHTTPLIB_OPENSSL_SUPPORT)

target_link_libraries(SatelliteTracker PRIVATE
    OpenSSL::SSL
    OpenSSL::Crypto
    "-framework CoreFoundation"
    "-framework Security"
)

# For ROOT library (developed by CERN)
target_include_directories(SatelliteTracker PRIVATE src)
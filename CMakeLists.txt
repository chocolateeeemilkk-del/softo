cmake_minimum_required(VERSION 3.21)
project(SoftwareHubClient VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Widgets Network)

qt_add_executable(SoftwareHub
    src/main.cpp
)

target_link_libraries(SoftwareHub PRIVATE Qt6::Widgets Qt6::Network)

if(WIN32)
    set_target_properties(SoftwareHub PROPERTIES WIN32_EXECUTABLE TRUE)
endif()

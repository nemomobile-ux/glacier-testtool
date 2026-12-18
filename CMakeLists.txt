cmake_minimum_required(VERSION 3.6.0)

project(glacier-testtool
	VERSION 0.1.2
	DESCRIPTION "The hardware test wrapped into glacier ui")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INSTALL_PREFIX /usr)

include(FeatureSummary)
include(GNUInstallDirs)

set(QT_MIN_VERSION "6.0.0")

find_package(Qt6 COMPONENTS Gui Qml Quick Sensors Charts LinguistTools REQUIRED)
find_package(Glacier 1.0 COMPONENTS App REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(PULSE REQUIRED IMPORTED_TARGET libpulse libpulse-mainloop-glib)

add_subdirectory(src)

option(BUILD_TESTS "Build the tests" OFF)
if(BUILD_TESTS)
	enable_testing()
	add_subdirectory(tests)
endif()

# Translations
file(GLOB TS_FILES translations/*.ts)
qt_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-testtool translations)

install(FILES ${QM_FILES}
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-testtool/translations)

install(FILES glacier-testtool.desktop
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)
install(DIRECTORY icons
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-testtool)

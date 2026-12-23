find_package(Qt6 COMPONENTS QuickTest Test Widgets REQUIRED)

add_executable(ut_volumekeys ut_volumekeys.cpp ../src/volumekeys.cpp)
target_include_directories(ut_volumekeys PRIVATE ../src)
target_link_libraries(ut_volumekeys Qt6::Core Qt6::Test)
add_test(NAME ut_volumekeys COMMAND ut_volumekeys)

# Runs the tst_*.qml files of this directory. The modules in imports replace the hardware and the services.
add_executable(tst_qml tst_qml.cpp)
target_compile_definitions(tst_qml PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_qml Qt6::QuickTest Qt6::Widgets)
add_test(NAME tst_qml COMMAND tst_qml)
set_tests_properties(ut_volumekeys tst_qml PROPERTIES
	ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports")

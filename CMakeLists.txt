cmake_minimum_required(VERSION 3.21)

project(computer-manager VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Network)
find_package(Dtk6 REQUIRED COMPONENTS Core Gui Declarative)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(computer-manager
    src/main.cpp
    src/systembackend.cpp
    src/systembackend.h
)

qt_add_resources(computer-manager qml_resources
    PREFIX /qml
    BASE qml
    FILES
        qml/qmldir
        qml/Main.qml
        qml/Theme.qml
        qml/AppStore.qml
        qml/components/AppSidebar.qml
        qml/components/AppLogo.qml
        qml/components/AppItemIcon.qml
        qml/components/ContentPage.qml
        qml/components/CircularScore.qml
        qml/components/MetricCard.qml
        qml/components/MetricValueLabel.qml
        qml/components/PageHeader.qml
        qml/components/PerformanceChart.qml
        qml/components/SectionCard.qml
        qml/components/SettingRow.qml
        qml/components/SidebarMessageCard.qml
        qml/components/SettingsOptionRow.qml
        qml/components/SvgIcon.qml
        qml/components/StatusBadge.qml
        qml/dialogs/AppSettingsDialog.qml
        qml/pages/DashboardPage.qml
        qml/pages/HardwarePage.qml
        qml/pages/JunkCleanerPage.qml
        qml/pages/NetworkToolsPage.qml
        qml/pages/SecurityPage.qml
        qml/pages/SoftwarePage.qml
        qml/pages/SpeedupPage.qml
        qml/assets/icons/activity.svg
        qml/assets/icons/apps.svg
        qml/assets/icons/bolt.svg
        qml/assets/icons/broom.svg
        qml/assets/icons/chevron-left.svg
        qml/assets/icons/cpu.svg
        qml/assets/icons/hard-drive.svg
        qml/assets/icons/layout-sidebar-left.svg
        qml/assets/icons/menu-2.svg
        qml/assets/icons/minus.svg
        qml/assets/icons/network.svg
        qml/assets/icons/package.svg
        qml/assets/icons/rocket.svg
        qml/assets/icons/search.svg
        qml/assets/icons/settings.svg
        qml/assets/icons/shield-check.svg
        qml/assets/icons/square.svg
        qml/assets/icons/trash.svg
        qml/assets/icons/x.svg
)

target_link_libraries(computer-manager
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Network
        Dtk6::Core
        Dtk6::Gui
        Dtk6::Declarative
)

install(TARGETS computer-manager
    BUNDLE DESTINATION .
    RUNTIME DESTINATION bin
)

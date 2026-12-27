function(mad_set_build_day)
    string(TIMESTAMP day "%Y%m%d")
    set_property(SOURCE "${CMAKE_SOURCE_DIR}/Telegram/SourceFiles/window/window_main_menu_helpers.cpp"
        TARGET_DIRECTORY Telegram
        APPEND PROPERTY COMPILE_DEFINITIONS "MAD_CCACHE_DAY=${day}")
endfunction()

cmake_language(DEFER CALL mad_set_build_day)

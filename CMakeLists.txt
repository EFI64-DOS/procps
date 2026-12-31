prepare_source(procps procps-ng/procps 9196b59143f6a4d7d54c8a128d753269e496f458 src/ps/display.c)
set(port "${CMAKE_CURRENT_SOURCE_DIR}")
set(out "${CMAKE_CURRENT_BINARY_DIR}")
set(tools ps free uptime pgrep pkill pidof vmstat kill tload top watch pwdx pmap)
set(files "${out}/bin/PROCPS-LICENSE.txt")
foreach(name IN LISTS tools)
    list(APPEND files "${out}/bin/${name}.exe")
endforeach()
add_custom_command(OUTPUT curses/lib/libncurses.a
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${port}/cc" .
    COMMAND sh "${port}/curses.sh" "${EFI64DOS_WORKSPACE}/ncurses/upstream" ${PROCPS_CURSES_ARGS}
    DEPENDS linux-runtime "${linux_loader}" cc curses.sh VERBATIM)
add_custom_command(OUTPUT ${files}
    COMMAND bash "${port}/build.sh" "${port}"
    DEPENDS curses/lib/libncurses.a build.sh config.h cc VERBATIM)
add_custom_target(procps-tools DEPENDS ${files})
foreach(name IN LISTS tools)
    add_executable(gnu_${name} IMPORTED GLOBAL)
    set_target_properties(gnu_${name} PROPERTIES IMPORTED_LOCATION "${out}/bin/${name}.exe")
    add_dependencies(gnu_${name} procps-tools)
endforeach()
set(procps_files "${files}" PARENT_SCOPE)

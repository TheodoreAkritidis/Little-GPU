# Creates a Vivado project that links (not copies) the RTL in ../src, so edits made in
# Vivado change the files in this repo. Re-running it recreates the project from scratch;
# the sources are never touched.
#
# From Vivado's Tcl console:
#   source <repo>/vivado/create_project.tcl
#
# The project goes to <repo>/vivado/project unless LITTLE_GPU_PROJ_DIR is set. On WSL, point
# LITTLE_GPU_PROJ_DIR at a Windows drive: Vivado is unreliable with a project on \\wsl.localhost.

set src_dir [file normalize [file join [file dirname [info script]] .. src]]
if {[info exists ::env(LITTLE_GPU_PROJ_DIR)]} {
    set proj_dir $::env(LITTLE_GPU_PROJ_DIR)
} else {
    set proj_dir [file normalize [file join [file dirname [info script]] project]]
}

create_project little-gpu $proj_dir -part xc7z020clg400-1 -force
add_files -norecurse [glob $src_dir/*.sv]
set_property file_type SystemVerilog [get_files *.sv]
set_property top gpu [current_fileset]
update_compile_order -fileset sources_1

# Elaborate so the hierarchy and RTL schematic are available immediately.
# Set ELAB_ONLY_CHECK=1 to skip (used for batch testing).
if {![info exists ::env(ELAB_ONLY_CHECK)]} {
    start_gui
    synth_design -rtl -rtl_skip_mlo -name rtl_1
}

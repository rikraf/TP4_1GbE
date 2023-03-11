# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: C:\XilinxProjects\TP4_1GbFifo_Full\software\TP4_service_loop_system\_ide\scripts\debugger_tp4_service_loop-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source C:\XilinxProjects\TP4_1GbFifo_Full\software\TP4_service_loop_system\_ide\scripts\debugger_tp4_service_loop-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw C:/XilinxProjects/TP4_1GbFifo_Full/software/platform2/export/platform2/hw/TP4_1GbFifo_Full_20.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow C:/XilinxProjects/TP4_1GbFifo_Full/software/TP4_service_loop/Debug/TP4_service_loop.elf
bpadd -addr &main

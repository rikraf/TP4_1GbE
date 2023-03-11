# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct C:\XilinxProjects\TP4_1GbFifo_Full\software\platform2\platform.tcl
# 
# OR launch xsct and run below command.
# source C:\XilinxProjects\TP4_1GbFifo_Full\software\platform2\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {platform2}\
-hw {C:\XilinxProjects\TP4_1GbFifo_Full\hw_export\TP4_1GbFifo_Full_03.xsa}\
-proc {microblaze_0} -os {standalone} -out {C:/XilinxProjects/TP4_1GbFifo_Full/software}

platform write
platform generate -domains 
platform active {platform2}
bsp reload
bsp setlib -name lwip211 -ver 1.7
bsp write
bsp reload
catch {bsp regenerate}
platform generate
bsp config mem_size "16384"
bsp config lwip_tcp "false"
bsp config tcp_queue_ooseq "0"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
catch {platform remove platform1}
platform clean
platform generate
bsp config pbuf_pool_size "32"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_04.xsa}
platform clean
platform generate
platform clean
platform generate
platform clean
platform generate
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_05.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_06.xsa}
platform clean
platform generate
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_07.xsa}
platform clean
platform generate
bsp reload
bsp reload
platform generate -domains 
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_08.xsa}
platform clean
platform generate
platform active {platform2}
bsp reload
platform generate -domains 
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_09.xsa}
platform clean
platform generate
bsp reload
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_08.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_10.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_09.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_11.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_12.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_13.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_14.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_15.xsa}
platform clean
platform generate
bsp reload
bsp config mem_size "32768"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
bsp config mem_size "65536"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
bsp write
platform clean
platform generate
platform generate -domains standalone_domain 
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_16.xsa}
platform clean
platform generate
platform clean
platform generate
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_15.xsa}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_16.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_15.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_16.xsa}
platform clean
platform generate
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_17.xsa}
platform clean
platform generate
platform generate -domains standalone_domain 
platform active {platform2}
bsp reload
bsp config mem_size "32768"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
bsp config pbuf_pool_size "64"
bsp config pbuf_pool_bufsize "1700"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
bsp config pbuf_pool_size "32"
bsp config udp_tx_blocking "true"
bsp write
bsp reload
catch {bsp regenerate}
platform generate -domains standalone_domain 
bsp config udp_tx_blocking "false"
bsp config api_mode "RAW_API"
bsp config lwip_debug "true"
bsp write
bsp reload
catch {bsp regenerate}
platform generate -domains standalone_domain 
bsp reload
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_16.xsa}
platform clean
platform generate
platform clean
platform generate
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_18.xsa}
platform clean
platform generate
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_19.xsa}
platform clean
platform generate
bsp reload
bsp config phy_link_speed "CONFIG_LINKSPEED100"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
bsp reload
platform config -updatehw {C:/XilinxProjects/TP4_1GbFifo_Full/hw_export/TP4_1GbFifo_Full_20.xsa}
platform clean
platform generate
bsp reload
bsp config phy_link_speed "CONFIG_LINKSPEED_AUTODETECT"
bsp write
bsp reload
catch {bsp regenerate}
platform clean
platform generate
platform active {platform2}
platform generate -domains 
platform active {platform2}
bsp reload
bsp reload
platform generate
platform active {platform2}
platform config -updatehw {C:/XilinxProjects/TP4_build/firmware/TP4_1GbE_master/software/design_1_wrapper.xsa}
platform clean
platform generate

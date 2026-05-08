verdiSetActWin -dock widgetDock_<Decl._Tree>
simSetSimulator "-vcssv" -exec "sim/uart_parse_tb.tb" -args
debImport "-dbdir" "sim/uart_parse_tb.tb.daidir"
debLoadSimResult \
           /home/tmp/eecs151-afn/fpga-project-sp26-winning_team_xander_andrea/hardware/sim/uart_parse_tb.fsdb
wvCreateWindow
verdiWindowResize -win $_Verdi_1 "820" "360" "900" "700"
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
verdiWindowResize -win $_Verdi_1 "820" "360" "900" "954"
verdiWindowResize -win $_Verdi_1 "226" "17" "1494" "1297"
srcHBSelect "uart_parse_tb" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "uart_parse_tb" -win $_nTrace1
srcSetScope "uart_parse_tb" -delim "." -win $_nTrace1
srcHBSelect "uart_parse_tb" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "clk" -line 13 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcAddSelectedToWave -clipboard -win $_nTrace1
wvDrop -win $_nWave2
srcDeselectAll -win $_nTrace1
srcSelect -signal "bp_enable" -line 15 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {15 16 4 1 6 1}
srcDeselectAll -win $_nTrace1
srcSelect -signal "bp_enable" -line 15 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G2" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/bp_enable"
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G2" 1)}
wvSetPosition -win $_nWave2 {("G2" 1)}
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 17 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {17 18 4 5 6 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 17 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {17 17 4 4 2 4} -backward
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 17 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {17 17 1 4 1 6} -backward
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 17 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {17 20 4 1 6 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 17 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 1)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G3" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/serial_in"
wvSetPosition -win $_nWave2 {("G3" 0)}
wvSetPosition -win $_nWave2 {("G3" 1)}
wvSetPosition -win $_nWave2 {("G3" 1)}
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_out" -line 18 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G4" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/serial_out"
wvSetPosition -win $_nWave2 {("G4" 0)}
wvSetPosition -win $_nWave2 {("G4" 1)}
wvSetPosition -win $_nWave2 {("G4" 1)}
verdiSetActWin -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
srcSelect -signal "char_in" -line 44 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {44 47 10 1 5 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "char_in" -line 44 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 1)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G2" 1)}
wvSetPosition -win $_nWave2 {("G3" 0)}
wvSetPosition -win $_nWave2 {("G3" 1)}
wvSetPosition -win $_nWave2 {("G4" 0)}
wvSetPosition -win $_nWave2 {("G4" 1)}
wvSetPosition -win $_nWave2 {("G5" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/host_to_fpga/char_in\[7:0\]"
wvSetPosition -win $_nWave2 {("G5" 0)}
wvSetPosition -win $_nWave2 {("G5" 1)}
wvSetPosition -win $_nWave2 {("G5" 1)}
verdiSetActWin -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
wvSelectSignal -win $_nWave2 {( "G3" 1 )} 
verdiSetActWin -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
srcSelect -signal "char_out" -line 63 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G2" 1)}
wvSetPosition -win $_nWave2 {("G3" 0)}
wvSetPosition -win $_nWave2 {("G6" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/char_out\[9:0\]"
wvSetPosition -win $_nWave2 {("G6" 0)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G6" 1)}
srcDeselectAll -win $_nTrace1
srcSelect -signal "cycle" -line 33 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {33 33 10 10 4 5} -backward
srcDeselectAll -win $_nTrace1
srcSelect -signal "cycle" -line 33 -pos 1 -win $_nTrace1
srcSelect -win $_nTrace1 -range {33 46 10 1 3 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "cycle" -line 33 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G2" 1)}
wvSetPosition -win $_nWave2 {("G3" 1)}
wvSetPosition -win $_nWave2 {("G4" 0)}
wvSetPosition -win $_nWave2 {("G4" 1)}
wvSetPosition -win $_nWave2 {("G5" 1)}
wvSetPosition -win $_nWave2 {("G6" 0)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G7" 0)}
wvAddSignal -win $_nWave2 "/uart_parse_tb/cycle\[31:0\]"
wvSetPosition -win $_nWave2 {("G7" 0)}
wvSetPosition -win $_nWave2 {("G7" 1)}
wvSetPosition -win $_nWave2 {("G7" 1)}
srcDeselectAll -win $_nTrace1
verdiSetActWin -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcHBSelect "uart_parse_tb.fpga_to_host" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "uart_parse_tb.host_to_fpga" -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu" -win $_nTrace1
wvSelectSignal -win $_nWave2 {( "G3" 1 )} 
verdiSetActWin -win $_nWave2
wvSelectGroup -win $_nWave2 {G8}
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 28 -pos 2 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_in" -line 28 -pos 2 -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "serial_out" -line 29 -pos 2 -win $_nTrace1
wvZoom -win $_nWave2 0.000000 3525500.407713
verdiSetActWin -win $_nWave2
wvSetCursor -win $_nWave2 1520591.887287 -snap {("G6" 1)}
wvSelectSignal -win $_nWave2 {( "G6" 1 )} 
wvSelectSignal -win $_nWave2 {( "G6" 1 )} 
wvSetRadix -win $_nWave2 -format Ascii
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoom -win $_nWave2 0.000000 2234891.279180
wvSetCursor -win $_nWave2 574588.318131 -snap {("G5" 0)}
wvGoToTime -win $_nWave2 1510000
wvSelectSignal -win $_nWave2 {( "G6" 1 )} 
wvSetRadix -win $_nWave2 -format Hex
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoom -win $_nWave2 0.000000 32555478.050652
wvZoom -win $_nWave2 0.000000 2073756.468307
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "uart_parse_tb.cpu.on_chip_uart" -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart" -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
srcSetScope "uart_parse_tb.cpu.on_chip_uart.uatransmit" -delim "." -win $_nTrace1
debReload
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_in" -line 17 -pos 1 -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_in_valid" -line 18 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcSelect -win $_nTrace1 -range {18 21 6 1 8 1}
srcDeselectAll -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_in" -line 17 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G7" 0)}
wvSetPosition -win $_nWave2 {("G7" 1)}
wvSetPosition -win $_nWave2 {("G8" 0)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uatransmit/data_in\[7:0\]"
wvSetPosition -win $_nWave2 {("G8" 0)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetCursor -win $_nWave2 353318.446634 -snap {("G8" 1)}
verdiSetActWin -win $_nWave2
wvSetCursor -win $_nWave2 545892.915295 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 566582.734242 -snap {("G8" 1)}
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_in_valid" -line 18 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
wvSetPosition -win $_nWave2 {("G8" 0)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uatransmit/data_in_valid"
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G8" 2)}
wvSetCursor -win $_nWave2 547484.439829 -snap {("G8" 1)}
verdiSetActWin -win $_nWave2
wvSetCursor -win $_nWave2 1628129.598678 -snap {("G8" 1)}
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoom -win $_nWave2 0.000000 1782507.478514
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uareceive" -win $_nTrace1
srcSetScope "uart_parse_tb.cpu.on_chip_uart.uareceive" -delim "." -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uareceive" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_out_valid" -line 9 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_out" -line 8 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G2" 1)}
wvSetPosition -win $_nWave2 {("G5" 1)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G7" 0)}
wvSetPosition -win $_nWave2 {("G7" 1)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G9" 0)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uareceive/data_out\[7:0\]"
wvSetPosition -win $_nWave2 {("G9" 0)}
wvSetPosition -win $_nWave2 {("G9" 1)}
wvSetPosition -win $_nWave2 {("G9" 1)}
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_out_valid" -line 9 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G4" 1)}
wvSetPosition -win $_nWave2 {("G5" 0)}
wvSetPosition -win $_nWave2 {("G5" 1)}
wvSetPosition -win $_nWave2 {("G6" 0)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G7" 0)}
wvSetPosition -win $_nWave2 {("G7" 1)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G9" 0)}
wvSetPosition -win $_nWave2 {("G9" 1)}
wvSetPosition -win $_nWave2 {("G10" 0)}
wvSetPosition -win $_nWave2 {("G9" 1)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uareceive/data_out_valid"
wvSetPosition -win $_nWave2 {("G9" 1)}
wvSetPosition -win $_nWave2 {("G9" 2)}
verdiSetActWin -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoomOut -win $_nWave2
wvZoom -win $_nWave2 0.000000 2342020.570388
wvSetSearchMode -win $_nWave2 -value "31" -case off -skipGlitch off -X2Y off
wvSelectSignal -win $_nWave2 {( "G9" 2 )} 
wvSearchPrev -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchNext -win $_nWave2
wvSetSearchMode -win $_nWave2 -value "31" -case off -skipGlitch off -X2Y off
wvSelectSignal -win $_nWave2 {( "G9" 2 )} 
wvSearchPrev -win $_nWave2
wvSearchPrev -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchNext -win $_nWave2
wvSearchNext -win $_nWave2
srcHBSelect "uart_parse_tb.cpu.alu_inst" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "uart_parse_tb" -win $_nTrace1
verdiSetActWin -win $_nWave2
wvSelectGroup -win $_nWave2 {G10}
wvSelectGroup -win $_nWave2 {G10}
wvSelectGroup -win $_nWave2 {G10}
wvSetCursor -win $_nWave2 1549364.337433 -snap {("G8" 0)}
wvZoom -win $_nWave2 61111.818414 1635639.845782
wvSetCursor -win $_nWave2 968610.320757 -snap {("G10" 0)}
wvSetCursor -win $_nWave2 355958.202664 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 362000.136767 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 347499.494919 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 561383.962182 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 555342.028079 -snap {("G8" 1)}
wvSetCursor -win $_nWave2 353541.429022 -snap {("G8" 1)}
wvZoomIn -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
wvSelectSignal -win $_nWave2 {( "G8" 1 )} 
verdiSetActWin -win $_nWave2
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
srcSetScope "uart_parse_tb.cpu.on_chip_uart.uatransmit" -delim "." -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uareceive" -win $_nTrace1
srcSetScope "uart_parse_tb.cpu.on_chip_uart.uareceive" -delim "." -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uareceive" -win $_nTrace1
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_out_ready" -line 10 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_out_ready" -line 10 -pos 1 -win $_nTrace1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G3" 1)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G9" 2)}
wvSetPosition -win $_nWave2 {("G10" 0)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G10" 0)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uareceive/data_out_ready"
wvSetPosition -win $_nWave2 {("G10" 0)}
wvSetPosition -win $_nWave2 {("G10" 1)}
wvSetPosition -win $_nWave2 {("G10" 1)}
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
srcSetScope "uart_parse_tb.cpu.on_chip_uart.uatransmit" -delim "." -win $_nTrace1
srcHBSelect "uart_parse_tb.cpu.on_chip_uart.uatransmit" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcDeselectAll -win $_nTrace1
srcSelect -signal "data_in_ready" -line 19 -pos 1 -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
wvSetPosition -win $_nWave2 {("G1" 0)}
wvSetPosition -win $_nWave2 {("G1" 1)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvSetPosition -win $_nWave2 {("G5" 1)}
wvSetPosition -win $_nWave2 {("G6" 0)}
wvSetPosition -win $_nWave2 {("G6" 1)}
wvSetPosition -win $_nWave2 {("G7" 0)}
wvSetPosition -win $_nWave2 {("G7" 1)}
wvSetPosition -win $_nWave2 {("G8" 0)}
wvSetPosition -win $_nWave2 {("G8" 1)}
wvSetPosition -win $_nWave2 {("G8" 2)}
wvAddSignal -win $_nWave2 \
           "/uart_parse_tb/cpu/on_chip_uart/uatransmit/data_in_ready"
wvSetPosition -win $_nWave2 {("G8" 2)}
wvSetPosition -win $_nWave2 {("G8" 3)}
wvScrollDown -win $_nWave2 1
wvScrollDown -win $_nWave2 1
verdiSetActWin -win $_nWave2
wvScrollDown -win $_nWave2 0
srcHBSelect "uart_parse_tb.cpu.imm_gen_inst" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
verdiSetActWin -win $_nWave2
wvSetCursor -win $_nWave2 457374.411634 -snap {("G4" 1)}
wvSelectGroup -win $_nWave2 {G8}
wvSetCursor -win $_nWave2 115400.941377 -snap {("G10" 1)}
wvSelectGroup -win $_nWave2 {G11}
wvSetCursor -win $_nWave2 89420.624732 -snap {("G11" 0)}
wvSelectSignal -win $_nWave2 {( "G2" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} {( "G9" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} {( "G9" 1 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} {( "G9" 1 2 )} 
wvSelectSignal -win $_nWave2 {( "G2" 1 )} {( "G3" 1 )} {( "G4" 1 )} {( "G5" 1 \
           )} {( "G6" 1 )} {( "G7" 1 )} {( "G8" 1 2 3 )} {( "G9" 1 2 )} {( "G10" \
           1 )} 
wvSaveSignal -win $_nWave2 \
           "/home/tmp/eecs151-afn/fpga-project-sp26-winning_team_xander_andrea/hardware/signal.rc"
wvSelectSignal -win $_nWave2 {( "G4" 1 )} 
verdiSetActWin -dock widgetDock_<Inst._Tree>
wvSelectGroup -win $_nWave2 {G4}
verdiSetActWin -win $_nWave2
wvSetCursor -win $_nWave2 60419.341035 -snap {("G5" 0)}
verdiSetActWin -dock widgetDock_<Inst._Tree>
verdiSetActWin -win $_nWave2
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcDeselectAll -win $_nTrace1
wvSelectGroup -win $_nWave2 {G4}
verdiSetActWin -win $_nWave2
wvSelectGroup -win $_nWave2 {G4}
wvSelectGroup -win $_nWave2 {G11}
wvSetCursor -win $_nWave2 174611.895591 -snap {("G5" 1)}
verdiSetActWin -dock widgetDock_<Inst._Tree>
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
debExit

create_clock -name CLK -period 20.000 [get_ports CLK]
create_clock -name FCI_SCK -period 20.000 [get_ports FCI_SCK]
derive_pll_clocks
set_clock_groups -asynchronous -group [get_clocks FCI_SCK]
derive_clock_uncertainty
set_false_path -from [get_ports {MD_SRSTFn BTN}]
set_false_path -from [get_registers {reset_request}] -to [get_registers {reset_sync[0]}]

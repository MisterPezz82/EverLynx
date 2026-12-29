// Mega Drive video window. The board wrapper supplies a single synchronised
// write pulse. Read address is a BYTE address with the bottom bit omitted.
// Host chooses the view by selecting one of two DMA source ranges.
module video_port(
 input wire [23:1] md_addr,input wire md_write,
 input wire ready,overflow,
 input wire [15:0] tiles,cram,
 output wire [14:0] host_word,output wire [5:0] host_pen,
 output wire double_size,host_done,selected,
 output wire [15:0] read_data);
 wire [23:0] addr={md_addr,1'b0};
 wire native=(addr>=24'h300000 && addr<24'h302080);
 wire large_view=(addr>=24'h310000 && addr<24'h318200);
 wire palette=addr[23:5]==19'h19000 || addr[23:6]==18'h0c802;
 wire control=addr==24'h320020;
 assign host_done=md_write && control;
 assign selected=native || large_view || palette || control;
 assign host_word=md_addr[15:1];
 // 320000, 320080, 3200a0. Leave the register window untouched.
 assign host_pen=addr[7]?{1'b1,md_addr[5:1]}:{2'b00,md_addr[4:1]};
 assign double_size=large_view;
 assign read_data=control?{14'd0,overflow,ready}:palette?cram:tiles;
endmodule

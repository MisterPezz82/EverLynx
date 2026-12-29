// Core-side integration. Host interface must be synchronised to clk64.
module lynx_system(
 input wire ee_enable,ee_do,output wire ee_cs,ee_sk,ee_di,
 input wire clk64,reset,freeze,turbo,portrait,header_write,boot_write,md_write,
 input wire [19:0] file_size,load_address,
 input wire [15:0] md_word,input wire [8:0] pad,
 output wire [15:0] left,right,ram_a,md_read_data,
 input wire [7:0] ram_q,output wire [7:0] ram_d,
 output wire ram_drive,ram_write,ready,overflow,
 input wire [23:1] md_addr,output wire video_selected,
 output reg [18:0] rom_word,output wire rom_ce_n,input wire [15:0] rom_data);
 wire host_done,double_size;
 wire [14:0] host_word;
 wire [5:0] host_pen;
 wire [15:0] host_data,cram;
 video_port port_i(md_addr,md_write,ready,overflow,host_data,cram,host_word,host_pen,
                   double_size,host_done,video_selected,md_read_data);
 wire [19:0] cart_addr;
 wire cart_read,px;
 wire [13:0] offset;
 wire [11:0] rgb;
 reg [2:0] wait_rom;
 reg odd,ack;
 reg [7:0] value;
 assign rom_ce_n=wait_rom==0;
 // Address relative to the start of the game in PSRAM. 7 clocks = 109 ns.
 always @(posedge clk64)begin
  ack<=0;
  if(reset)begin wait_rom<=0;rom_word<=0;odd<=0;value<=0;end
  else if(cart_read)begin rom_word<=cart_addr[19:1];odd<=cart_addr[0];wait_rom<=7;end
  else if(wait_rom!=0)begin
   wait_rom<=wait_rom-1'b1;
   if(wait_rom==1)begin value<=odd?rom_data[7:0]:rom_data[15:8];ack<=1;end
  end
 end
 everlynx core(.ee_enable(ee_enable),.ee_do(ee_do),.ee_cs(ee_cs),.ee_sk(ee_sk),.ee_di(ee_di),
 .clk64(clk64),.reset(reset),.freeze(freeze),.turbo_enable(turbo),.ram_a(ram_a),.ram_d(ram_d),.ram_q(ram_q),
 .ram_drive(ram_drive),.ram_write(ram_write),.cart_addr(cart_addr),.cart_read(cart_read),
 .cart_byte(value),.cart_ack(ack),.file_size(file_size),.load_address(load_address),
 .md_word(md_word),.header_write(header_write),.boot_write(boot_write),.pad(pad),
 .pixel_addr(offset),.rgb(rgb),.pixel_write(px),.left(left),.right(right));
 wire [12:0] src_word; wire [15:0] src_data;
 lynx_readout readout(clk64,double_size,host_word,src_word,src_data,host_data);
 reg prior_portrait;
 always @(posedge clk64)prior_portrait<=portrait;
 lynx_video video(clk64,reset || prior_portrait!=portrait,portrait,px,host_done,offset,rgb,src_word,host_pen,src_data,ready,cram,overflow);
endmodule

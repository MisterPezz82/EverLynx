// Board protocol only. Replace the vendor PLL and the VHDL payload.
module altpll #(parameter operation_mode="",inclk0_input_frequency=0,
 clk0_multiply_by=0,clk0_divide_by=0,compensate_clock="",intended_device_family="",
 width_clock=5,port_inclk0="",port_locked="")(input [1:0] inclk,input areset,
 output [4:0] clk,output locked);
 assign clk={4'b0,inclk[0]};
 assign locked=1;
endmodule
module everlynx(input ee_enable,ee_do,output reg ee_cs=0,ee_sk=0,ee_di=0,input clk64,reset,freeze,turbo_enable,header_write,boot_write,
 input [19:0] file_size,load_address,input [15:0] md_word,input [8:0] pad,
 input [7:0] ram_q,cart_byte,input cart_ack,
 output [15:0] ram_a,left,right,output [7:0] ram_d,output ram_drive,ram_write,
 output reg [19:0] cart_addr,output reg cart_read=0,
 output [13:0] pixel_addr,output [11:0] rgb,output pixel_write);
 assign {ram_a,left,right,ram_d,ram_drive,ram_write,pixel_addr,rgb,pixel_write}=0;
 integer bios=0,headers=0;
 always @(posedge clk64)begin
  if(boot_write)begin
   if(!reset || load_address!==bios || md_word[7:0]!==bios[7:0])$fatal(1,"BIOS");
   bios=bios+1;
  end
  if(header_write)begin
   if(!reset || load_address!==headers*2)$fatal(1,"header");
   headers=headers+1;
  end
 end
endmodule
module board_test;
 reg clk=0,wr=0,rd=0;
 always #8 clk=~clk;
 reg [23:0] a=0;
 reg [15:0] d;
 wire [15:0] bus,ps,brm,source;
 assign source=(!dut.PSR0_CEn && !dut.PSR0_OEn)?16'h2700:16'hzzzz;
 reg [15:0] battery=16'hffff;
 reg [15:0] saves[0:2047];
 wire [17:0] address=dut.BRM_A;
 assign brm=!dut.BRM_OEn?(address==0?battery:saves[address[10:0]]):16'hzzzz;
 always @(posedge clk)if(!dut.BRM_WEn)begin
  if(!dut.BRM_OEn || dut.BRM_LBn || dut.BRM_UBn)$fatal(1,"BRM contention");
  if(address==0)battery<=brm;
  else begin
   if(address<2048 || address>4095 || brm[15:8]!==8'he5)$fatal(1,"EEPROM range");
   saves[address[10:0]]<=brm;
  end
 end
 wire [21:0] pa;
 wire we,oe,ce;
 assign bus=wr?d:16'hzzzz;
 reg [15:0] mem[0:4];
 assign ps=(!oe && !ce)?mem[pa]:16'hzzzz;
 top dut(.PSR0_D(source),.BRM_D(brm),.CLK(clk),.MD_SRSTFn(1'b1),.BTN(1'b0),.MD_A(a[23:1]),.MD_D(bus),
 .MD_ASn(!wr),.MD_WELn(!wr),.MD_WEHn(!wr),.MD_CELn(!(rd||wr)),.MD_OEn(!rd),
 .PSR1_A(pa),.PSR1_D(ps),.PSR1_WEn(we),.PSR1_OEn(oe),.PSR1_CEn(ce));
 integer count=0,i;
 always @(posedge clk)if(!we)begin
  if(ce || !oe || pa>4)$fatal(1,"PSRAM write contention");
  mem[pa]=ps;count=count+1;
 end
 task put(input [7:0] port,input [15:0] value);
 begin
  @(negedge clk);a={16'h3200,port};d=value;wr=1;
  repeat(10)@(negedge clk);wr=0;repeat(8)@(negedge clk);
 end endtask
 task fetch(input [19:0] offset,input [7:0] expected);
 begin
  @(negedge clk);dut.system_i.core.cart_read=1;dut.system_i.core.cart_addr=offset;
  @(negedge clk);dut.system_i.core.cart_read=0;
  repeat(7)@(negedge clk);
  if(!dut.system_i.ack || dut.system_i.value!==expected)$fatal(1,"ROM byte");
 end endtask
 `include "sim/eeprom_tasks.svh"
 initial begin
  dut.hold_reset=2;
  repeat(15)@(negedge clk);
  a=24'h000202;rd=1;#2;
  if(bus!==16'h2700 || dut.PSR0_A!==22'h101 || !dut.MD_DDIR)$fatal(1,"vector fetch");
  a=24'h240000;#2;if(bus!==16'hffff)$fatal(1,"unmapped");
  a=24'h320040;rd=1;#2;if(bus!==16'h4c58)$fatal(1,"ID");rd=0;
  put('h40,0);put('h48,0);
  for(i=0;i<512;i=i+1)put('h4a,i);
  put('h48,0);put('h4c,'h4c59);put('h4c,'h4e58);put('h4c,4);
  put('h48,0);put('h4e,'h1234);put('h4e,'h5678);
  put('h44,64);put('h46,4);put('h40,1);put('h42,'h1ff);
  if(dut.system_i.core.bios!=512 || dut.system_i.core.headers!=3 ||
     count!=10 || dut.size!==20'h40040 || dut.pad!==511 || !dut.operating)$fatal(1,"launch");
  fetch(0,'h12);fetch(1,'h34);fetch(2,'h56);fetch(3,'h78);
  a=24'h320052;rd=1;#2;if(bus!==16'hac05)$fatal(1,"progress");rd=0;
  put('h4e,0);
  if(count!=10 || !dut.BRM_WEn || !dut.BRM_OEn)$fatal(1,"isolation");
  put('h50,'ha53c);if(battery!==16'hffff)$fatal(1,"unpaused write");
  put('h40,15);
  if(!dut.system_i.core.turbo_enable || !dut.portrait)$fatal(1,"options");
  put('h50,'ha53c);rd=1;#2;
  if(bus!==16'ha53c)$fatal(1,"settings readback");
  rd=0;
  test_saves();
  put('h40,0);put('h48,0);put('h44,9);put('h46,0);
  put('h4e,16'h3132);put('h4e,16'h3334);put('h4e,16'h3536);put('h4e,16'h3738);put('h4e,16'h39ff);
  repeat(4)@(negedge clk);
  a=24'h320064;rd=1;#2;if(bus!==16'hcbf4)$fatal(1,"CRC high %h",bus);
  a=24'h320066;#2;if(bus!==16'h3926)$fatal(1,"CRC low");rd=0;
  $display("PASS CRC32 123456789 odd final word");
  $display("PASS save gate, battery readback, turbo and portrait");
  $display("PASS board BIOS, header, PSRAM writes and byte reads, run and pad");$finish;
 end
endmodule

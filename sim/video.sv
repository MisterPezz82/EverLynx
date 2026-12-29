module video_test;
 reg clk=0,reset=1,we=0,done=0;
 reg [13:0] a;
 reg [11:0] rgb;
 reg [5:0] ix=0;
 wire [15:0] data,col;
 wire ready,over;
 lynx_video v(clk,reset,1'b0,we,done,a,rgb,13'd2,ix,data,ready,col,over);
 always #5 clk=!clk;
 integer i;
 task frame(input integer mode);begin
  for(i=0;i<16320;i=i+1)begin
   @(negedge clk);we=1;a=i;
   if(mode==1)rgb=((i%17)/8)*32+((i%17)%8)*2;
   else case(i%4)
    0:rgb=0;1:rgb=12'hf00;2:rgb=12'h0f0;3:rgb=12'h00f;
   endcase
  end
  @(negedge clk);we=0;repeat(4)@(negedge clk);
 end endtask
 initial begin
 repeat(3)@(negedge clk);reset=0;
 frame(0);if(!ready||over||data!==16'h0123)$fatal(1,"packed data %x",data);
 frame(1);if(over||data!==16'h0123)$fatal(1,"host frame changed");
 ix=1;#1;if(col!==16'h000e)$fatal(1,"red");
 ix=2;#1;if(col!==16'h00e0)$fatal(1,"green");
 ix=3;#1;if(col!==16'h0e00)$fatal(1,"blue");
 done=1;@(negedge clk);done=0;frame(1);if(!ready||!over)$fatal(1,"overflow");
 $display("PASS: RGB444, CRAM packing, palette hold and overflow");$finish;
 end
endmodule


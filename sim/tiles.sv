module tile_test;
 reg portrait=0,clk=0,reset=1,we=0,done=0;
 reg [13:0] a;
 reg [3:0] pen;
 reg [12:0] h=0;
 wire [15:0] data;
 wire ready;
 lynx_tiles dut(clk,reset,portrait,we,done,a,pen,h,data,ready);
 always #5 clk=!clk;
 function [3:0] color(input integer i,input integer seed);
  color=((i*13)^(i>>4)^(i>>8)^seed)&15;
 endfunction
 task frame(input integer seed,input integer drop);
 integer i;
 begin
 for(i=0;i<16320;i=i+1)begin
  @(negedge clk);we=i!=drop;a=i;pen=color(i,seed);
 end
 @(negedge clk);we=0;
 end endtask
 task check(input integer seed);
 integer i,j,x,y;
 reg [15:0] want;
 begin
 if(!ready)$fatal(1,"missing frame");
 for(i=0;i<4160;i=i+1)begin
  h=i;x=(i/16%20)*8+(i%2)*4;y=(i/320)*8+(i/2%8)-1;want=0;
  if(y>=0 && y<102)for(j=0;j<4;j=j+1)want={want[11:0],color(y*160+x+j,seed)};
  if(portrait)begin
   x=(i/16%20)*8+(i/2%8);y=(i/320)*8+(i%2)*4-1;want=0;
   for(j=0;j<4;j=j+1)begin
    want=want<<4;
    if(y+j>=0 && y+j<102)want[3:0]=color((y+j)*160+x,seed);
   end
  end
  repeat(2)@(negedge clk);
  if(data!==want)$fatal(1,"word %d got %x expected %x",i,data,want);
 end
 end endtask
 initial begin
 repeat(3)@(negedge clk);reset=0;
 frame(3,40);if(ready)$fatal(1,"published short frame");
 frame(4,-1);check(4);frame(5,-1);check(4);
 done=1;@(negedge clk);done=0;frame(6,-1);check(6);
 reset=1;portrait=1;@(negedge clk);reset=0;
 frame(9,-1);check(9);done=1;@(negedge clk);done=0;frame(10,-1);check(10);
 $display("PASS: 20800 landscape and portrait tile words, torn frame rejection and bank hold");$finish;
 end
endmodule

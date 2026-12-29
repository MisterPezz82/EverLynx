module readout_test;
 reg clk=0,reset=1,we=0,scale=0;
 reg [13:0] a;
 reg [3:0] pen;
 reg [14:0] host=0;
 wire [12:0] src;
 wire [15:0] raw,data,port_data;
 wire dbl,sel,ack;
 wire [14:0] word_index;
 wire [5:0] pen_index;
 reg write=0;
 reg [23:0] bus;
 video_port port_i(bus[23:1],write,ready,1'b1,data,16'h012e,word_index,pen_index,dbl,ack,sel,port_data);
 wire ready;
 lynx_tiles t(clk,reset,1'b0,we,1'b0,a,pen,src,raw,ready);
 lynx_readout r(clk,dbl,word_index,src,raw,data);
 always #5 clk=!clk;
 function [3:0] colour(input integer pos);
  colour=1+((pos*17^(pos>>5)^(pos>>9))%15);
 endfunction
 integer i,n,j,k,x,y,width;
 reg [15:0] want;
 initial begin
 repeat(3)@(negedge clk);reset=0;
 for(i=0;i<16320;i=i+1)begin we=1;a=i;pen=colour(i);@(negedge clk);end
 we=0;if(!ready)$fatal(1,"frame missing");
 for(n=1;n<=2;n=n+1)begin
  scale=n==2;width=n*20;
  for(i=0;i<4160*n*n;i=i+1)begin
   bus=(scale?24'h310000:24'h300000)+2*i;repeat(2)@(negedge clk);want=0;
   y=((i/16/width)*8+(i/2)%8)/n-1;
   for(j=0;j<4;j=j+1)begin
    x=((i/16%width)*8+(i%2)*4+j)/n;
    want={want[11:0],(y<0||y>=102)?4'd0:colour(y*160+x)};
   end
   if(!sel||want!==port_data)$fatal(1,"scale %d at %d expected %h got %h",n,i,want,data);
  end
 end
 bus=24'h32001e;#1;if(!sel||pen_index!==15||port_data!==16'h012e)$fatal(1,"CRAM");
 bus=24'h32009e;#1;if(!sel||pen_index!==47)$fatal(1,"middle");
 bus=24'h3200be;#1;if(!sel||pen_index!==63)$fatal(1,"bottom");
 bus=24'h320040;#1;if(sel)$fatal(1,"control collision");
 bus=24'h320020;#1;if(ack||port_data!==3)$fatal(1,"status");
 write=1;#1;if(!ack)$fatal(1,"release");
 bus=24'h318200;#1;if(sel||ack)$fatal(1,"address overlap");
 $display("PASS: all 20800 native and doubled VDP words");$finish;
 end
endmodule

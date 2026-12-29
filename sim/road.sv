module road_test;
 reg clk=0,reset=1,we=0,done=0;
 reg [13:0] a;
 reg [11:0] rgb;
 reg [5:0] ix;
 reg [12:0] h=0;
 reg [11:0] pix[0:16319];
 reg [15:0] palette[0:63];
 wire [15:0] data,col;
 wire ready,over;
 lynx_video dut(clk,reset,1'b0,we,done,a,rgb,h,ix,data,ready,col,over);
 always #5 clk=!clk;
 integer i,j,x,y,n,fd,base,count=0;
 reg [15:0] want;
 initial begin
 fd=$fopen("build/road/input.hex","r");
 if(!fd)$fatal(1,"No frames");
 repeat(3)@(negedge clk);reset=0;
 while($fscanf(fd,"%h",pix[0])==1)begin
  for(i=0;i<16320;i=i+1)begin
   if(i!=0 && $fscanf(fd,"%h",pix[i])!=1)$fatal(1,"short frame");
   we=1;a=i;rgb=pix[i];@(negedge clk);
  end
  we=0;repeat(3)@(negedge clk);
  if(!ready || over)$fatal(1,"overflow or incomplete frame %d",count);
  for(i=0;i<64;i=i+1)begin ix=i;#1;palette[i]=col;end
  for(i=0;i<4160;i=i+1)begin
   h=i;repeat(2)@(negedge clk);
   x=(i/16%20)*8+(i%2)*4;y=i/320*8+(i/2%8)-1;
   base=y<23?0:y<79?32:48;
   for(j=0;j<4;j=j+1)begin
    n=y*160+x+j;
    want=(n<0 || n>=16320)?0:{4'd0,pix[n][3:1],1'b0,pix[n][7:5],1'b0,pix[n][11:9],1'b0};
    if(palette[base+data[15-j*4-:4]]!==want)$fatal(1,"frame %d pixel %d",count,n);
   end
  end
  done=1;@(negedge clk);done=0;count=count+1;
 end
 if(count==0)$fatal(1,"empty");
 $display("PASS %d frames, %d RGB333 pixels including guards",count,count*16640);
 $finish;
 end
endmodule

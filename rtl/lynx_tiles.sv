// 160x102 to 20x13 MD tiles. One black row above and below.
// Producer and host handshake are synchronous to clk. Only a complete,
// sequential frame is published. Keep it stable until host_done.
module lynx_tiles(
 input wire clk,reset,portrait,pixel_write,host_done,
 input wire [13:0] pixel_addr,
 input wire [3:0] pen,
 input wire [12:0] host_word,
 output reg [15:0] host_data,
 output reg ready);
 reg [15:0] page0 [0:4159];
 reg [15:0] page1 [0:4159];
 reg [15:0] q0,q1;
 reg [11:0] group3;
 reg [13:0] expected;
 reg [7:0] x;
 reg [6:0] y;
 reg write_bank;
 wire [8:0] tile={2'b0,y[6:3],3'b000}*2 + {3'b0,y[6:3],2'b00} + x[7:3];
 // Transpose within each tile. Plane A handles tile order and flips.
 reg [11:0] stripe [0:159];
 wire [11:0] prev=stripe[x];
 wire [15:0] packed_row=y==3?{4'd0,prev[7:0],pen}:
                         y==102?{prev[7:0],pen,4'd0}:{prev,pen};
 wire [15:0] pixels=portrait?packed_row:{group3,pen};
 wire [12:0] index=portrait?{tile,x[2:0],y[2]}:{tile,y[2:0],x[2]};
 wire valid=pixel_write && pixel_addr==expected && (portrait?(y[1:0]==3 || y==102):x[1:0]==3);
 wire pad=(host_word<320 && host_word[3:1]==0) ||
          (host_word>=3840 && host_word[3:1]==7);
 reg pad_q,display_q;
 always @(posedge clk) begin
  if(pixel_write && portrait)begin
   if(pixel_addr==0)stripe[0]<={8'd0,pen};
   else stripe[x]<={prev[7:0],pen};
  end
  if(!reset && valid) begin
   if(write_bank) page1[index]<=pixels;
   else page0[index]<=pixels;
  end
  q0<=page0[host_word];q1<=page1[host_word];pad_q<=pad && !portrait;display_q<=!write_bank;
  host_data<=pad_q?16'd0:(display_q?q1:q0);
  if(reset) begin ready<=0;expected<=0;write_bank<=0;x<=0;y<=1;group3<=0;end
  else begin
   if(host_done)ready<=0;
   if(pixel_write)begin
    if(pixel_addr==0) begin expected<=1;x<=1;y<=1;group3<={8'd0,pen};end
    else if(pixel_addr!=expected)begin expected<=0;x<=0;y<=1;end
    else begin
     group3<={group3[7:0],pen};
     if(x==159)begin x<=0;y<=y+1'b1;end else x<=x+1'b1;
     expected<=expected+1'b1;
     if(pixel_addr==16319)begin
      expected<=0;y<=1;
      if(!ready||host_done)begin ready<=1;write_bank<=!write_bank;end
     end
    end
   end
  end
 end
endmodule

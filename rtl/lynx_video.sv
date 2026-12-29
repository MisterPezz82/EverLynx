// One palette per group of source tile rows: 0..2, 3..9, 10..12.
// The first row contains a guard pixel line. Slot zero is transparent.
// Register pixels to align palette capture with the tile writer.
module lynx_video(
 input wire clk,reset,portrait,pixel_write,host_done,
 input wire [13:0] pixel_addr,input wire [11:0] rgb,
 input wire [12:0] host_word,input wire [5:0] host_pen,
 output wire [15:0] host_data,output wire ready,
 output wire [15:0] cram,output reg overflow);
 reg [8:0] work[1:15],sky[1:15],road[1:15],display[0:63];
 reg [3:0] similar[0:7];
 reg [7:0] seen;
 wire [2:0] hue={rgb[11],rgb[7],rgb[3]};
 wire split1=pixel_addr==3680,split2=pixel_addr==12640;
 wire start_band=pixel_addr==0 || split1 || split2;
 reg [3:0] used,pen;
 reg over,wr;
 reg [13:0] addr;
 wire [8:0] color={rgb[11:9],rgb[7:5],rgb[3:1]};
 wire [3:0] limit=start_band?0:used;
 wire [8:0] selected=host_pen[3:0]==0?9'd0:display[host_pen];
 assign cram={4'b0,selected[2:0],1'b0,selected[5:3],1'b0,selected[8:6],1'b0};
 integer i,j;
 reg [3:0] hit;
 always @* begin
  hit=0;
  for(i=1;i<=15;i=i+1)if(i<=limit && color==work[i])hit=i;
 end
 always @(posedge clk) begin
  if(reset)begin used<=0;wr<=0;overflow<=0;over<=0;addr<=0;pen<=0;end
  else begin
   if(wr && addr==16319 && (!ready || host_done))begin
    overflow<=over;
    for(j=1;j<=15;j=j+1)begin
     display[j]<=sky[j];
     display[32+j]<=road[j];
     display[48+j]<=j<=used?work[j]:9'd0;
    end
   end
   wr<=pixel_write;addr<=pixel_addr;
   if(pixel_write)begin
    if(pixel_addr==0)over<=0;
    if(start_band)begin used<=0;seen<=0;end
    for(j=1;j<=15;j=j+1)begin
     if(split1)sky[j]<=j<=used?work[j]:9'd0;
     if(split2)road[j]<=j<=used?work[j]:9'd0;
    end
    if(color==0)pen<=0;
    else if(hit!=0)pen<=hit;
    else if(limit<15)begin
     used<=limit+1'b1;work[limit+1'b1]<=color;pen<=limit+1'b1;
     similar[hue]<=limit+1'b1;
     seen<=start_band?(8'b1<<hue):(seen | (8'b1<<hue));
    end else begin
     // Even out-of-budget pixels retain a visible pen.
     pen<=seen[hue]?similar[hue]:4'd1;over<=1;
    end
   end
  end
 end
 lynx_tiles tiles(clk,reset,portrait,wr,host_done,addr,pen,host_word,host_data,ready);
endmodule

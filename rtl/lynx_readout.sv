// MD tile readout. The host chooses the mode for the whole transfer.
// Native: 20 x 13 tiles. 2x: 40 x 26, placed at VDP line 8.
// Existing one-line guards scale to two lines, centring line 10..213.
module lynx_readout(
 input wire clk, double_size,
 input wire [14:0] word_index,
 output wire [12:0] source_word,
 input wire [15:0] source_data,
 output wire [15:0] data);
 wire [10:0] tile=word_index[14:4];
 wire [4:0] row=tile/40;
 wire [5:0] col=tile-row*40;
 wire [8:0] src_tile=row[4:1]*20+col[5:1];
 assign source_word=double_size?{src_tile,row[0],word_index[3:2],col[0]}:word_index[12:0];
 // Match the two registered stages of lynx_tiles.
 reg [1:0] mode,half;
 always @(posedge clk)begin
  mode<={mode[0],double_size};
  half<={half[0],word_index[0]};
 end
 wire [7:0] pair=half[1]?source_data[7:0]:source_data[15:8];
 assign data=mode[1]?{{2{pair[7:4]}},{2{pair[3:0]}}}:source_data;
endmodule

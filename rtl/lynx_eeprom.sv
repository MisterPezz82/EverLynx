// 93Cxx serial cartridge save interface. No generated clock or file I/O.
// BRM words 2048..4095 hold tagged bytes. Blank 00 and FF saves both
// read erased, without formatting the region or touching settings word 0.
module lynx_eeprom(
 input wire clk,reset,cs,sk,di,
 input wire [3:0] kind, // {8-bit organisation, chip number}
 output wire dout,
 output wire active,oe,we,drive,
 output wire [10:0] addr,
 input wire [15:0] din,
 output wire [15:0] data
);
 wire byte_mode=kind[3];
 wire [2:0] chip=kind[2:0];
 wire enabled=chip>=1 && chip<=5;
 wire [3:0] abits=(chip==1?4'd6:chip<4?4'd8:4'd10)+byte_mode;
 wire [4:0] width_bits=byte_mode?5'd8:5'd16;
 wire [10:0] last_byte=11'h7ff>>(5-chip);
 localparam IDLE=0,COMMAND=1,INPUT_DATA=2,READ=3,DONE=4;
 reg [2:0] state;
 reg prev,unlocked,serial,all_words;
 reg [4:0] count;
 reg [15:0] shift,buffer;
 reg [10:0] pointer;
 reg [3:0] phase;
 reg writing,second;
 wire [15:0] incoming={shift[14:0],di};
 wire [1:0] op=(incoming>>abits);
 wire [1:0] special=(incoming>>(abits-2));
 wire [10:0] target=(byte_mode?incoming[10:0]:{incoming[9:0],1'b0}) & last_byte;
 wire [10:0] next_addr=(pointer+1'b1)&last_byte;
 wire [7:0] stored=din[15:8]==8'he5 ? din[7:0]:8'hff;
 assign active=phase!=0;
 assign addr=pointer;
 assign drive=active && writing;
 assign oe=active && !writing;
 assign we=drive && phase>=3 && phase<=7;
 assign data={8'he5,(byte_mode || second)?buffer[7:0]:buffer[15:8]};
 assign dout=(!enabled || !cs)?1'b1:(writing && active)?1'b0:serial;
 always @(posedge clk) begin
  prev<=sk;
  if(reset || !enabled)begin
   prev<=0;state<=IDLE;unlocked<=0;serial<=1;phase<=0;writing<=0;
   pointer<=0;second<=0;all_words<=0;shift<=0;buffer<=0;count<=0;
  end else begin
   // Each asynchronous SRAM access gets setup and hold cycles.
   if(active)begin
    phase<=phase-1'b1;
    if(phase==1)begin
     if(!writing)buffer<={buffer[7:0],stored};
     pointer<=next_addr;
     if(!byte_mode && !second)begin second<=1;phase<=9;end
     else if(writing && all_words && next_addr!=0)begin second<=0;phase<=9;end
     else writing<=0;
    end
   end
   if(!cs)begin state<=IDLE;serial<=1;end
   else if(sk && !prev && !active)case(state)
    IDLE:if(di)begin
     count<={1'b0,abits}+5'd2;shift<=0;state<=COMMAND;
    end
    COMMAND:begin
     shift<=incoming;count<=count-1'b1;
     if(count==1)begin
      pointer<=op==0?11'd0:target;
      all_words<=op==0;second<=0;state<=DONE;
      if(op==2)begin
       serial<=0;phase<=9;writing<=0;count<=width_bits;state<=READ;
      end else if(op==0 && (special==0 || special==3))unlocked<=special==3;
      else if(unlocked)begin
       if(op==1 || (op==0 && special==1))begin
        shift<=0;count<=width_bits;state<=INPUT_DATA;
       end else begin
        buffer<=16'hffff;writing<=1;phase<=9;
       end
      end
     end
    end
    INPUT_DATA:begin
     shift<=incoming;count<=count-1'b1;
     if(count==1)begin
      buffer<=incoming;writing<=1;phase<=9;state<=DONE;
     end
    end
    READ:begin
     serial<=byte_mode?buffer[7]:buffer[15];
     buffer<={buffer[14:0],1'b0};count<=count-1'b1;
     if(count==1)begin count<=width_bits;phase<=9;second<=0;end
    end
    default:state<=DONE;
   endcase
  end
 end
endmodule

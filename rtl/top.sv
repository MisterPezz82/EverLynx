// Derived board interface: krikzz/mega-ed-pub, SE example.

module top(
	
	inout  [15:0]MD_D,
	input  [23:1]MD_A,
	input  MD_ASn,
	input  MD_CASn,
	input  MD_CEHn,
	input  MD_CELn,
	input  MD_OEn,
	input  MD_WEHn,
	input  MD_WELn,
	input  MD_VCLK,
	input  MD_ECLK,
	input  MD_SRSTFn,
	output MD_CART,
	output MD_DTAKn,
	output MD_HRSTFn,
	output [3:0]MD_SMS,
	
	output MD_DDIR,
	output MD_DOEn,
	
	output MKEY_ACT,
	output MKEY_SET,
	
	output [21:0]PSR0_A,
	inout  [15:0]PSR0_D,
	output PSR0_OEn,
	output PSR0_WEn,
	output PSR0_LBn,
	output PSR0_UBn,
	output PSR0_CEn,
	
	output [21:0]PSR1_A,
	inout  [15:0]PSR1_D,
	output PSR1_OEn,
	output PSR1_WEn,
	output PSR1_LBn,
	output PSR1_UBn,
	output PSR1_CEn,
	
	output [17:0]SRM_A,
	inout  [15:0]SRM_D,
	output SRM_OEn,
	output SRM_WEn,
	output SRM_LBn,
	output SRM_UBn,
	output SRM_CEn,
	
	output [17:0]BRM_A,
	inout  [15:0]BRM_D,	
	output BRM_OEn,
	output BRM_WEn,
	output BRM_LBn,
	output BRM_UBn,
	
	inout  [9:0]FCI_IO,
	input  FCI_MOSI,
	input  FCI_SCK,
	output FCI_MISO,
	//input  DCLK,//shorted with FCI_SCK
	
	input  FPG_GPCK,
	inout  [4:0]FPG_GPIO,
	
	input  CLK,
	input  BTN,
	output LED_G,
	output LED_R,
	
	output DAC_MCLK, 
	output DAC_LRCK, 
	output DAC_SCLK, 
	output DAC_SDIN
	
);
    // Pin definitions and board-safe inactive levels follow Krikzz's SE mapper.
    assign FCI_IO=10'bzzzzzzzzzz;
    assign FCI_IO[0]=1'b1;
    assign FCI_IO[4]=1'b1;
    assign FCI_IO[6]=BTN;
    assign FPG_GPIO=5'bzzzzz;
    assign MD_SMS=4'bzzzz;
    assign MD_CART=1'b0;
    assign MD_DTAKn=1'bz;
    assign MKEY_ACT=1'b1;
    `ifdef EVERBOY_STARTUP_RESET
    assign MKEY_SET=1'b0;
    `else
    assign MKEY_SET=1'bz;
    `endif
    assign LED_G=1'bz;
    assign LED_R=1'bz;
    `ifdef EVERBOY_STARTUP_RESET
    // Hold the console in reset through mapper initialization.
    // At 50 MHz this 24-bit counter keeps reset asserted for about 336 ms.
    reg [23:0] hold_reset=0;
    reg [2:0] button=0, srst=0;
    always @(posedge CLK) srst<={srst[1:0],MD_SRSTFn};
    `ifdef EVERBOY_SE
    // SE clocks the hard reset counter on the falling edge. Drive only low.
    always @(negedge CLK) begin
    `else
    always @(posedge CLK) begin
    `endif
        button<={button[1:0],BTN};
        if (button[2:1]==2'b01) hold_reset<=0;
        else if (hold_reset!=1) hold_reset<=hold_reset-1'b1;
    end
    assign MD_HRSTFn=hold_reset!=1?1'b0:1'bz;
    wire console_reset=!srst[2] || hold_reset!=1;
    `else
    reg [23:0] button_reset_count=24'hffffff;
    reg old_button=0;
    always @(posedge CLK) begin
        old_button<=BTN;
        if(BTN && !old_button) button_reset_count<=24'd12500000;
        else if(button_reset_count!=0) button_reset_count<=button_reset_count-1'b1;
    end
    assign MD_HRSTFn=button_reset_count!=0?1'b0:1'bz;
    wire console_reset=!MD_SRSTFn || button_reset_count!=0;
    `endif
    wire [4:0] clocks; wire locked;
    altpll #(.operation_mode("NORMAL"),.inclk0_input_frequency(20000),
      .clk0_multiply_by(32),.clk0_divide_by(25),.compensate_clock("CLK0"),
      .intended_device_family("Cyclone IV E"),.width_clock(5),
      .port_inclk0("PORT_USED"),.port_locked("PORT_USED")) pll(
      .inclk({1'b0,CLK}),.clk(clocks),.locked(locked),.areset(1'b0));
    wire ck=clocks[0];
    reg [2:0] reset_sync=7;
    reg reset_request=1;
    always @(posedge CLK) reset_request<=console_reset;
    always @(posedge ck) reset_sync<={reset_sync[1:0],reset_request || !locked};
    wire reset=reset_sync[2];
    // Match SE read direction regardless of peripheral decoding.
    assign PSR0_A={2'b00,MD_A[20:1]};
    assign PSR0_D=16'hzzzz;
    assign PSR0_CEn=MD_CELn || MD_A[21];
    assign PSR0_OEn=MD_OEn;
    assign PSR0_WEn=1;
    assign PSR0_LBn=0;
    assign PSR0_UBn=0;
    // Capture each 68000 write once, after data and address settle.
    reg [2:0] ws=0;
    reg [23:1] addr;reg [15:0] data;
    always @(posedge ck) begin
      ws<={ws[1:0],!MD_ASn && !MD_WELn && !MD_WEHn && MD_A[23:16]==8'h32};
      if(ws[0])begin addr<=MD_A;data<=MD_D;end
    end
    wire wr=ws[1] && !ws[2] && !reset;
    wire [7:0] port={addr[7:1],1'b0};
    reg run=0,freeze=0,turbo=0,portrait=0;
    wire operating=run && !reset;
    reg [3:0] ee_kind=0;
    wire ee_cs,ee_sk,ee_di,ee_do,ee_active,ee_oe,ee_we,ee_drive;
    wire [10:0] ee_addr;
    wire [15:0] ee_data;
    wire ee_enable=ee_kind[2:0]!=0;
    lynx_eeprom eeprom(.clk(ck),.reset(!operating),.kind(ee_kind),
      .cs(ee_cs),.sk(ee_sk),.di(ee_di),.dout(ee_do),.active(ee_active),
      .addr(ee_addr),.din(BRM_D),.data(ee_data),.oe(ee_oe),.we(ee_we),.drive(ee_drive));
    reg [2:0] saving=0;
    reg [15:0] settings;
    wire settings_read=!MD_CELn && !MD_OEn && MD_A[23:1]==23'h190028 && saving==0;
    reg [8:0] pad=0;
    reg [19:0] size=0;
    reg [19:0] pointer=0;
    reg [15:0] word_data;
    reg [2:0] upload=0;
    reg [18:0] dest;
    always @(posedge ck)begin
      if(reset)begin ee_kind<=0;saving<=0;turbo<=0;portrait<=0;run<=0;freeze<=0;pad<=0;size<=0;pointer<=0;upload<=0;end
      else begin
        if(saving!=0)saving<=saving-1'b1;
        if(upload!=0)upload<=upload-1'b1;
        if(wr)case(port)
          8'h40:begin run<=data[0];freeze<=data[1];turbo<=data[2];portrait<=data[3];end
          8'h54:if(!run)ee_kind<=data[3:0];
          8'h50:if(freeze && run && !ee_active && saving==0 && data[15:8]==8'ha5)begin
            settings<=data;saving<=7;
          end
          8'h42:pad<=data[8:0];
          8'h44:size[15:0]<=data;
          8'h46:size[19:16]<=data[3:0];
          8'h48:pointer<={4'd0,data};
          8'h4a:if(!run)pointer<=pointer+1'b1;
          8'h4c:if(!run)pointer<=pointer+2'd2;
          8'h4e:if(!run && upload==0)begin
            word_data<=data;dest<=pointer[19:1];upload<=7;pointer<=pointer+2'd2;
          end
        endcase
      end
    end
    wire [15:0] left,right,ra,video;
    wire [7:0] rd;
    wire drive,we,ready,overflow,select_video,rom_ce_n;
    wire [18:0] rom_word;

    lynx_system system_i(.ee_enable(ee_enable),.ee_do(ee_do),.ee_cs(ee_cs),.ee_sk(ee_sk),.ee_di(ee_di),
      .clk64(ck),.reset(!operating),.freeze(freeze),.turbo(turbo),.portrait(portrait),
      .boot_write(wr && !run && port==8'h4a),.header_write(wr && !run && port==8'h4c),
      .file_size(size),.load_address(pointer),.md_word(data),.pad(pad),
      .left(left),.right(right),.ram_a(ra),.ram_q(SRM_D[7:0]),.ram_d(rd),.ram_drive(drive),.ram_write(we),
      .md_write(wr && addr[15:1]==15'h10),.md_addr(MD_A),.ready(ready),.overflow(overflow),
      .md_read_data(video),.video_selected(select_video),.rom_word(rom_word),.rom_ce_n(rom_ce_n),.rom_data(PSR1_D));
    reg seen_ram=0,seen_cart=0,seen_video=0;
    always @(posedge ck)begin
      if(!operating)begin seen_ram<=0;seen_cart<=0;seen_video<=0;end
      else begin
        if(we)seen_ram<=1;
        if(!rom_ce_n)seen_cart<=1;
        if(ready)seen_video<=1;
      end
    end
    wire [15:0] progress={12'hac0,seen_video,seen_cart,seen_ram,operating};
    // EverDrive path and file metadata FIFO, read only filesystem commands.
    wire [31:0] fifo_status;
    wire [7:0] fifo_byte;
    reg [2:0] reading=0;
    always @(posedge ck)reading<={reading[1:0],!MD_CELn && !MD_OEn && MD_A[23:1]==23'h190030};
    ed_spi fifo(.clk(ck),.reset(reset),.mosi(FCI_MOSI),.ss(FCI_IO[1]),.spi_clk(FCI_SCK),
      .miso(FCI_MISO),.empty(FCI_IO[2]),.cpu_push(wr && port==8'h60),
      .cpu_pop(reading[2:1]==2'b10),.cpu_byte(data[7:0]),.rx_byte(fifo_byte),.status(fifo_status));
    // Reflected CRC32, MSB byte first on the MD bus. Ignore the last pad
    // byte for odd lengths. A 68000 word write takes over 30 core clocks.
    reg [31:0] crc;
    reg [15:0] shift;
    reg [4:0] bits_left;
    always @(posedge ck)begin
      if(reset || (wr && port==8'h48))begin crc<=32'hffffffff;bits_left<=0;end
      else if(wr && port==8'h4e && !run && pointer<size)begin
        shift<={data[7:0],data[15:8]};
        bits_left<=pointer+20'd1==size?8:16;
      end else if(bits_left!=0)begin
        crc<=(crc>>1)^((crc[0]^shift[0])?32'hedb88320:32'd0);
        shift<=shift>>1;bits_left<=bits_left-1'b1;
      end
    end
    wire [15:0] extra=MD_A[7:1]==7'h30 ? {8'd0,fifo_byte}:
                      MD_A[7:1]==7'h31 ? fifo_status[15:0]:
                      MD_A[7:1]==7'h32 ? ~crc[31:16]:
                      MD_A[7:1]==7'h33 ? ~crc[15:0]:
                      MD_A[7:1]==7'h29 ? progress:16'h4c58;
    wire io_read=!MD_CELn && !MD_OEn && MD_A[23:8]==16'h3200;
    assign MD_DDIR=!MD_CELn && !MD_OEn;
    assign MD_DOEn=0;
    assign MD_D=!MD_DDIR?16'hzzzz:!MD_A[21]?PSR0_D:select_video?video:settings_read?BRM_D:!io_read?16'hffff:extra;
    assign PSR1_A={3'b0,upload!=0?dest:rom_word};
    assign PSR1_D=upload!=0?word_data:16'hzzzz;
    assign PSR1_CEn=upload==0 && (!operating || rom_ce_n);
    assign PSR1_OEn=upload!=0 || !operating || rom_ce_n;
    assign PSR1_WEn=!(upload>=2 && upload<=6);
    assign PSR1_LBn=0;
    assign PSR1_UBn=0;
    assign SRM_A={2'b0,ra};
    assign SRM_D=operating && drive ? {8'd0,rd}:16'hzzzz;
    assign SRM_CEn=!operating;
    assign SRM_OEn=!operating || drive;
    assign SRM_WEn=!(operating && we);
    assign SRM_LBn=!operating;
    assign SRM_UBn=1;
    // Settings remain at word zero. A frozen cartridge cannot start a new command.
    assign BRM_A=ee_active?{7'd1,ee_addr}:18'd0;
    assign BRM_D=ee_active?(ee_drive?ee_data:16'hzzzz):saving!=0?settings:16'hzzzz;
    assign BRM_OEn=ee_active?!ee_oe:!settings_read;
    assign BRM_WEn=ee_active?!ee_we:!(saving>=2 && saving<=6);
    assign BRM_LBn=!ee_active && !settings_read && saving==0;
    assign BRM_UBn=BRM_LBn;
    assign DAC_SCLK=1;
    lynx_audio dac(.clk(ck),.enabled(operating && !freeze),.left($signed(left)>>>2),.right($signed(right)>>>2),
      .mclk(DAC_MCLK),.lrck(DAC_LRCK),.sdin(DAC_SDIN));
endmodule

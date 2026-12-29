library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity everlynx is
 port(ram_a:out std_logic_vector(15 downto 0);ram_d:out std_logic_vector(7 downto 0);ram_q:in std_logic_vector(7 downto 0);ram_drive,ram_write:out std_logic;
      clk64,reset,freeze:in std_logic;
      cart_addr:out std_logic_vector(19 downto 0);cart_read:out std_logic;
      cart_byte:in std_logic_vector(7 downto 0);cart_ack:in std_logic;
      file_size:in std_logic_vector(19 downto 0);
      load_address:in std_logic_vector(19 downto 0);
      md_word:in std_logic_vector(15 downto 0);
      header_write,boot_write:in std_logic;
      turbo_enable:in std_logic := '0';
      pad:in std_logic_vector(8 downto 0);
      pixel_addr:out integer range 0 to 16319;
      rgb:out std_logic_vector(11 downto 0);pixel_write:out std_logic;
      left,right:out std_logic_vector(15 downto 0);
      ee_enable,ee_do:in std_logic:='0';
      ee_cs,ee_sk,ee_di:out std_logic);
end;
architecture ported of everlynx is
begin
 -- The MD presents the first byte on D15..8. MiSTer loads low byte first.
 core:entity work.lynxtop port map(
 ee_enable=>ee_enable,ee_do=>ee_do,ee_cs=>ee_cs,ee_sk=>ee_sk,ee_di=>ee_di,
 ram_a=>ram_a,ram_d=>ram_d,ram_q=>ram_q,ram_drive=>ram_drive,ram_write=>ram_write,
 clk=>clk64,reset_in=>reset,pause_in=>freeze,
 rom_addr=>cart_addr,rom_byte=>cart_byte,rom_req=>cart_read,rom_ack=>cart_ack,
 romsize=>file_size,romwrite_data=>md_word(7 downto 0)&md_word(15 downto 8),
 romwrite_addr=>load_address,romwrite_wren=>header_write,
 bios_wraddr=>load_address(8 downto 0),bios_wrdata=>md_word(7 downto 0),bios_wr=>boot_write,
 pixel_out_addr=>pixel_addr,pixel_out_data=>rgb,pixel_out_we=>pixel_write,
 audio_l=>left,audio_r=>right,
 fastforward=>'0',turbo=>turbo_enable,speedselect=>"00",fpsoverlay_on=>'0',
 JoyUP=>pad(0),JoyDown=>pad(1),JoyLeft=>pad(2),JoyRight=>pad(3),
 KeyA=>pad(4),KeyB=>pad(5),Option1=>pad(6),Option2=>pad(7),KeyPause=>pad(8),
 comm_rx=>'1',comm_tx=>open,
 increaseSSHeaderCount=>'0',save_state=>'0',load_state=>'0',savestate_number=>0,state_loaded=>open,
 SAVE_out_Din=>open,SAVE_out_Dout=>(others=>'0'),SAVE_out_Adr=>open,SAVE_out_rnw=>open,
 SAVE_out_ena=>open,SAVE_out_be=>open,SAVE_out_done=>'0',
 rewind_on=>'0',rewind_active=>'0',cheat_clear=>'0',cheats_enabled=>'0',cheat_on=>'0',
 cheat_in=>(others=>'0'),cheats_active=>open);
end;

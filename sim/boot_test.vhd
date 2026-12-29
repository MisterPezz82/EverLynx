library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity boot_test is
 generic(bios,cart:string;duration_ms:positive:=80);
end;
architecture test of boot_test is
 signal clk,ack,wr,hw,req,drive,we,px:std_logic:='0';
 signal rst:std_logic:='1';
 signal a,addr,size:std_logic_vector(19 downto 0):=(others=>'0');
 signal word,ra:std_logic_vector(15 downto 0):=(others=>'0');
 signal rd,rq,dat:std_logic_vector(7 downto 0);
 signal rgb:std_logic_vector(11 downto 0);
 signal x:integer range 0 to 16319;
 type memory is array (natural range <>) of std_logic_vector(7 downto 0);
 signal ram:memory(0 to 65535):=(others=>x"00");
 signal count,writes,pixels,lit:natural:=0;
 type raw is file of character;
begin
 rq<=ram(to_integer(unsigned(ra))) after 35 ns when drive='0' else (others=>'Z');
 process(we) begin if falling_edge(we) then
 assert drive='1' severity failure;
 ram(to_integer(unsigned(ra)))<=rd;writes<=writes+1;
 end if;end process;
 clk<=not clk after 7812500 fs;
 dut:entity work.everlynx port map(ra,rd,rq,drive,we,clk,rst,'0',a,req,dat,ack,size,addr,word,hw,wr,'0',"000000000" ,x,rgb,px,open,open,'0','1',open,open,open);
 process
 file bf:raw open read_mode is bios;
 file cf:raw open read_mode is cart;
 variable image:memory(0 to 524351);
 variable c,p0,p1:character;
 variable n,delay:natural:=0;
 begin
 read(cf,p0);read(cf,p1);
 while not endfile(cf) loop assert n<image'length report "Oversized image" severity failure;read(cf,c);image(n):=std_logic_vector(to_unsigned(character'pos(c),8));n:=n+1;end loop;
 assert n>=256 report "Truncated image" severity failure;
 size<=std_logic_vector(to_unsigned(character'pos(p0)*65536,20));
 wr<='1';for i in 0 to 511 loop
 read(bf,c);word<=std_logic_vector(to_unsigned(character'pos(c),16));addr<=std_logic_vector(to_unsigned(i,20));wait until rising_edge(clk);
 end loop;assert endfile(bf) severity failure;wr<='0';
 hw<='1';
 for i in 0 to 3 loop
 addr<=std_logic_vector(to_unsigned(2*i,20));
 case i is
 when 0 => word<=x"0000";
 when 1 => word<=x"0001";
 when 2 => word<=std_logic_vector(to_unsigned(character'pos(p0),16));
 when others => word<=std_logic_vector(to_unsigned(character'pos(p1),16));
 end case;
 wait until rising_edge(clk);
 end loop;
 hw<='0';
 wait for 2 us;rst<='0';
 loop
 wait until rising_edge(clk);ack<='0';
 if req='1' then
 assert delay=0 and to_integer(unsigned(a))<n severity failure;
 dat<=image(to_integer(unsigned(a)));count<=count+1;delay:=6;
 elsif delay>0 then delay:=delay-1;if delay=0 then ack<='1';end if;end if;
 if px='1' then pixels<=pixels+1;if rgb/=x"000" and not is_x(rgb) then lit<=lit+1;end if;end if;
 end loop;
 end process;
 process begin
 for i in 1 to duration_ms loop wait for 1 ms;
 if i=1 or i mod 10=0 or i=duration_ms then
 report "cart reads "&integer'image(count)&" SRAM writes "&integer'image(writes)&" pixels "&integer'image(pixels)&" nonblack "&integer'image(lit);
 end if;
 end loop;
 assert count>32 and writes>32 report "Boot activity insufficient" severity failure;
 std.env.finish;
 end process;
end;

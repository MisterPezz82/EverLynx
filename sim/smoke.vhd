library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity smoke is generic(fast:boolean:=false;dual:boolean:=false);end;
architecture test of smoke is
 signal clk,ack,wr,hw,req:std_logic:='0';
 signal speed:std_logic;
 signal rst:std_logic:='1';
 signal a,addr:std_logic_vector(19 downto 0):=(others=>'0');
 signal word:std_logic_vector(15 downto 0):=(others=>'0');
 signal ra:std_logic_vector(15 downto 0);
 signal rd,rq:std_logic_vector(7 downto 0);
 signal drive,we:std_logic;
 type memory is array (0 to 65535) of std_logic_vector(7 downto 0);
 signal ram:memory:=(others=>x"00");
 signal count:natural:=0;
 -- FE00: read RCART0, check data, loop. Trap on incorrect read.
 type firmware is array(0 to 511) of natural;
 constant boot:firmware:=(0=>16#ad#,1=>16#b2#,2=>16#fc#,3=>16#c9#,4=>16#5a#,5=>16#d0#,6=>3,7=>16#4c#,8=>0,9=>16#fe#,10=>16#80#,11=>16#fe#,384=>16#a9#,385=>16#a5#,386=>16#8d#,387=>0,388=>2,
 389=>16#ad#,390=>1,391=>2,392=>16#ad#,393=>0,394=>2,
 395=>16#c9#,396=>16#a5#,397=>16#d0#,398=>16#fe#,
 399=>16#4c#,400=>0,401=>16#fe#,508=>0,509=>16#fe#,others=>16#ea#);
begin
 speed<='1' when fast else '0';
 rq<=ram(to_integer(unsigned(ra))) after 35 ns when drive='0' else (others=>'Z');
 process(we) begin if falling_edge(we) then
 assert drive='1' severity failure;
 ram(to_integer(unsigned(ra)))<=rd;
 end if;end process;
 clk<=not clk after 7812500 fs;
 dut:entity work.everlynx port map(ra,rd,rq,drive,we,clk,rst,'0',a,req,x"5a",ack,x"20040",addr,word,hw,wr,speed,"000000000" ,open,open,open,open,open,'0','1',open,open,open);
 process
 procedure send(i,n:natural) is begin
 addr<=std_logic_vector(to_unsigned(i,20));word<=std_logic_vector(to_unsigned(n,16));wait until rising_edge(clk);end;
 begin
 wr<='1';for i in boot'range loop send(i,boot(i));end loop;wr<='0';
 hw<='1';
 if dual then send(0,0);send(2,1);send(4,2);send(6,1);
 else send(0,16#4c59#);send(2,16#4e58#);send(4,2);send(6,0);send(8,16#0100#);end if;hw<='0';
 wait for 2 us;rst<='0';wait for 200 us;
 assert ram(512)=x"a5" severity failure;
 assert count>=8 report "Too few cartridge reads: "&integer'image(count) severity failure;
 report "PASS: "&integer'image(count)&" reads";std.env.finish;
 end process;
 process(clk)
 variable delay:natural:=0;
 begin
 if rising_edge(clk) then
 ack<='0';
 if req='1' then
 if dual then
 assert delay=0 and unsigned(a)=(count mod 2)*131072+count/2 report "Dual read "&integer'image(count)&" address "&to_hstring(a) severity failure;
 else
 assert delay=0 and unsigned(a)=64+count report "Read "&integer'image(count)&" address "&to_hstring(a) severity failure;
 end if;
 delay:=6;count<=count+1;
 elsif delay>0 then delay:=delay-1;if delay=0 then ack<='1';end if;end if;
 end if;
 end process;
end;


LIBRARY ieee;
USE ieee.std_logic_1164.all;


ENTITY dpram IS
	generic (
		 addr_width : integer := 8;
		 data_width : integer := 8
	); 
	PORT
	(
		clock_a		: IN STD_LOGIC;
		clken_a		: IN STD_LOGIC := '1';
		address_a	: IN STD_LOGIC_VECTOR (addr_width-1 DOWNTO 0);
		data_a		: IN STD_LOGIC_VECTOR (data_width-1 DOWNTO 0);
		wren_a		: IN STD_LOGIC := '0';
		q_a			: OUT STD_LOGIC_VECTOR (data_width-1 DOWNTO 0);

		clock_b		: IN STD_LOGIC;
		clken_b		: IN STD_LOGIC := '1';
		address_b	: IN STD_LOGIC_VECTOR (addr_width-1 DOWNTO 0);
		data_b		: IN STD_LOGIC_VECTOR (data_width-1 DOWNTO 0) := (others => '0');
		wren_b		: IN STD_LOGIC := '0';
		q_b			: OUT STD_LOGIC_VECTOR (data_width-1 DOWNTO 0)
	);
END dpram;

library ieee;
use ieee.numeric_std.all;
architecture portable of dpram is
 type mem_t is array (0 to 2**addr_width-1) of std_logic_vector(data_width-1 downto 0);
 signal mem: mem_t := (others=>(others=>'0'));
begin
 -- Both LynxTop RAMs connect both ports to the same core clock.
 process(clock_a)
 variable a,b:natural;
 begin
 if rising_edge(clock_a) then
 a:=to_integer(unsigned(address_a));b:=to_integer(unsigned(address_b));
 if clken_a='1' then
 q_a<=mem(a);
 if wren_a='1' then mem(a)<=data_a;q_a<=data_a;end if;
 end if;
 if clken_b='1' then
 q_b<=mem(b);
 if wren_b='1' then mem(b)<=data_b;q_b<=data_b;end if;
 end if;
 end if;
 end process;
end;

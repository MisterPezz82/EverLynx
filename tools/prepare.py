"""Build adapted VHDL in build/rtl. Keep the pinned source checkout clean."""
from pathlib import Path
import shutil
src=Path('upstream/rtl')
dst=Path('build/rtl')
dst.mkdir(parents=True,exist_ok=True)
for f in src.glob('*.vhd'):shutil.copyfile(f,dst/f.name)
# External SRAM requires setup, WE and hold. Turbo is 64/3 MHz.
for unit in ('timer_module','sound_module'):
 p=dst/(unit+'.vhd')
 s=p.read_text()
 assert "turbo = '0' or turbocnt = 0" in s
 p.write_text(s.replace("turbo = '0' or turbocnt = 0","turbo = '0' or turbocnt /= 3"))
ports="""      ram_a: out std_logic_vector(15 downto 0);
      ram_d: out std_logic_vector(7 downto 0);
      ram_q: in std_logic_vector(7 downto 0);
      ram_drive,ram_write: out std_logic;
"""
for f in ['lynxTop.vhd','memorymux.vhd']:
 p=dst/f;s=p.read_text()
 i=s.index('(',s.index('   port',s.index('entity ')))+1
 s=s[:i]+'\n'+ports+s[i:]
 if f=='lynxTop.vhd':
  i=s.index("         elsif (pause_in = '0' or ce = '1') then")
  j=s.index("      end if;",s.index("elsif (ce_counter =",i))
  j=s.index("\n",j)
  s=s[:i]+"""         elsif pause_in='1' then
            ce <= '0';
            ce_counter <= (others=>'0');
         else
            ce_counter <= ce_counter + 1;
            ce <= '0';
            if (turbo='1' and ce_counter>=2) or ce_counter=3 then
               ce_counter <= (others=>'0');
               ce <= '1';
            end if;"""+s[j:]
  i=s.index('(',s.index('imemorymux :'))+1
  s=s[:i]+'\n      ram_a=>ram_a,ram_d=>ram_d,ram_q=>ram_q,ram_drive=>ram_drive,ram_write=>ram_write,\n'+s[i:]
 else:
  s=s[:s.index('   iram: entity')] + """
   -- 16 MHz enable, 64 MHz clock. Address stays stable for four cycles.
   -- Standard cartridges only. BS93 preload and savestate RAM port disabled.
   SSMEM_ReadData_RAM <= (others=>'0');
   external_work: block
      signal phase:integer range 0 to 3:=0;
      signal bypass:std_logic:='0';
      signal value:std_logic_vector(7 downto 0);
   begin
      ram_write <= '1' when phase=2 else '0';
      ram_drive <= '1' when phase/=0 else '0';
      ram_d <= value;
      RAM_dataRead <= value when bypass='1' else ram_q;
      process(clk)
      begin
        if rising_edge(clk) then
          if reset='1' then phase<=0;bypass<='0';ram_a<=(others=>'0');
          elsif ce='1' then
            ram_a<=RAM_address;value<=RAM_dataWrite;bypass<=RAM_WE_muxed;
            if RAM_WE_muxed='1' then phase<=1;else phase<=0;end if;
          elsif phase=3 then phase<=0;
          elsif phase/=0 then phase<=phase+1;
          end if;
        end if;
      end process;
   end block;

""" + s[s.index('   ireg_shadow: entity'):]
 p.write_text(s)


# Secondary ROM bank shares the address shifter and counter. Prefetch both
# bytes before releasing the cartridge bus. The common host layout is raw.
p=dst/'lynxTop.vhd'
s=p.read_text().replace('signal bank0size ', "signal audin_enable : std_logic := '0';\n   signal page1 : std_logic_vector(15 downto 0) := (others=>'0');\n   signal bank0size ")
s=s.replace('bank1size      => x"0000"', 'bank1size      => page1')
s=s.replace('\nbegin\n',"""
begin
 process(clk) begin
  if rising_edge(clk) and romwrite_wren='1' then
   if unsigned(romwrite_addr)=0 then
    page1<=(others=>'0');
    if romwrite_data=x"0100" then audin_enable<='1';else audin_enable<='0';end if;
   elsif unsigned(romwrite_addr)=6 then page1<=romwrite_data;end if;
  end if;
 end process;
""",1)
p.write_text(s)
p=dst/'cart.vhd'
s=p.read_text().replace('   signal cart_data ', """   signal audin_select, audin_last : std_logic := '0';
   signal set_offset : unsigned(19 downto 0);
   signal second : std_logic := '0';
   signal data1 : std_logic_vector(7 downto 0);
   signal next1,addr1 : unsigned(19 downto 0);
   signal cart_data """)
s=s.replace("RCART1_readback <= (others => '0');","RCART1_readback <= data1 when unsigned(bank1size)/=0 else (others => '0');")
s=s.replace("            cart_data <= rom_byte;\n            readwait  <= '0';","""            if second='1' then
               data1<=rom_byte;second<='0';readwait<='0';
            else
               cart_data <= rom_byte;
               if unsigned(bank1size)=0 then readwait<='0';
               else second<='1';rom_addr<=std_logic_vector(next1);rom_req<='1';end if;
            end if;""")
s=s.replace('            cartShift      <= unsigned',"""            second<='0';audin_last<='0';
            cartShift      <= unsigned""")
s=s.replace('               cart_addr_1 <= cart_addr;',"""               audin_last<=audin_select;
               case bank1size is
                  when x"0100" => addr1<=resize(cartShift & cartCnt(7 downto 0),20);
                  when x"0200" => addr1<=resize(cartShift & cartCnt(8 downto 0),20);
                  when x"0400" => addr1<=resize(cartShift & cartCnt(9 downto 0),20);
                  when others => addr1<=resize(cartShift & cartCnt,20);
               end case;
               cart_addr_1 <= cart_addr;""")
s=s.replace("                  readwait  <= '1';","""                  readwait  <= '1';
                  next1<=set_offset+addr1+(resize(unsigned(bank0size),20) sll 8);""")
s=s.replace("if (cart_strobe0 = '1' and", "if ((cart_strobe0 = '1' or (cart_strobe1='1' and unsigned(bank1size)/=0)) and")
assert "next1<=" in s and "data1<=rom_byte" in s
p.write_text(s)

# Bring the cartridge counter and bidirectional AUDIN pin out to the mapper.
for unit in ('cart','lynxTop'):
 p=dst/(unit+'.vhd')
 s=p.read_text()
 i=s.index('(',s.index('   port',s.index('entity ')))+1
 s=s[:i]+"""
      ee_enable,ee_do : in std_logic;
      ee_cs,ee_sk,ee_di : out std_logic;
 """+s[i:]
 if unit=='cart':
  s=s.replace('ee_enable,ee_do : in std_logic;', 'audin_enable,ee_enable,ee_do : in std_logic;')
  # Separate the output latch from EEPROM readback. Also invalidate a
  # prefetched byte if IODAT changes without a counter/strobe change.
  s=s.replace('cart_addr /= cart_addr_1 or', 'audin_select /= audin_last or cart_addr /= cart_addr_1 or')
  s=s.replace("rom_addr  <= '0' & cart_addr;", "rom_addr <= std_logic_vector(set_offset+resize(unsigned(cart_addr),20));")
  s=s.replace("IODAT_readback(4) <= Reg_IODAT(4) when (Reg_IODIR(4) = '1') else '1';","""IODAT_readback(4) <= Reg_IODAT(4) when Reg_IODIR(4)='1' else ee_do when ee_enable='1' else '1';
   audin_select <= audin_enable and Reg_IODAT(4);
   set_offset <= (resize(unsigned(bank0size)+unsigned(bank1size),20) sll 8)
                 when audin_select='1' else (others=>'0');
   ee_di <= Reg_IODIR(4) and Reg_IODAT(4);
   ee_cs <= cartCnt(7);
   ee_sk <= cartCnt(1);""")
  s=s.replace("cart_strobe1='1' and unsigned(bank1size)/=0","cart_strobe1='1' and (unsigned(bank1size)/=0 or ee_enable='1')")
  assert 'ee_sk <=' in s
 else:
  i=s.index('(',s.index('port map',s.index('icart : entity')))+1
  s=s[:i]+"""
      audin_enable=>audin_enable,ee_enable=>ee_enable,ee_do=>ee_do,ee_cs=>ee_cs,ee_sk=>ee_sk,ee_di=>ee_di,
 """+s[i:]
 p.write_text(s)

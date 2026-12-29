// Exercise the actual mapper and its battery RAM pins, with the VHDL core stub.
integer bits,ab,mask,chipno,org,j;
task pulse(input logic b);
 begin
  dut.system_i.core.ee_di=b;
  repeat(12)@(negedge clk);
  dut.system_i.core.ee_sk=1;
  repeat(12)@(negedge clk);
  dut.system_i.core.ee_sk=0;
 end
endtask
task sendbits(input integer v,input integer n);
 integer k;
 begin for(k=n-1;k>=0;k=k-1)pulse(v[k]);end
endtask
task command(input integer op,input integer location);
 begin
  dut.system_i.core.ee_cs=1;
  pulse(1);sendbits(op,2);sendbits(location,ab);
 end
endtask
task finish_cmd;
 begin
  dut.system_i.core.ee_cs=0;
  repeat(3)@(negedge clk);
  repeat(20000)begin
   if(!dut.ee_active)disable finish_cmd;
   @(negedge clk);
  end
  $fatal(1,"busy timeout");
 end
endtask
task store(input integer location,input integer v);
 begin command(1,location);sendbits(v,bits);finish_cmd();end
endtask
task expect_data(input integer v);
 integer k;
 begin
  for(k=bits-1;k>=0;k=k-1)begin
   pulse(0);
   if(dut.ee_do!==v[k])$fatal(1,"read chip %d org %d bit %d expected %h",chipno,org,k,v);
  end
 end
endtask
task check_word(input integer location,input integer v);
 begin command(2,location);expect_data(v);finish_cmd();end
endtask
task control(input integer op);
 begin command(0,op<<(ab-2));finish_cmd();end
endtask
task test_saves;
 begin
  for(chipno=1;chipno<=5;chipno=chipno+1)for(org=0;org<=1;org=org+1)begin
   put('h40,0);
   for(j=0;j<2048;j=j+1)saves[j]=org?16'hffff:0;
   bits=org?8:16;
   ab=(chipno==1?6:chipno<4?8:10)+org;
   mask=(1<<(chipno+5+org))-1;
   put('h54,chipno+8*org);put('h40,1);
   check_word(0,-1);
   store(0,0);check_word(0,-1); // reset locks writes
   control(3);store(0,'ha501);store(mask,'h59c3);
   command(2,mask);expect_data('h59c3);expect_data('ha501);finish_cmd();
   put('h40,3);put('h50,'ha53c);put('h40,1);
   check_word(mask,'h59c3);
   put('h40,0);put('h40,1);
   check_word(0,'ha501);check_word(mask,'h59c3);
   control(3);command(3,mask);finish_cmd();check_word(mask,-1);
   check_word(0,'ha501);
   command(0,1<<(ab-2));sendbits('h1234,bits);finish_cmd();
   check_word(0,'h1234);check_word(mask,'h1234);
   control(0);store(0,0);check_word(0,'h1234);
   control(3);control(2);check_word(0,-1);check_word(mask,-1);
   if(battery!==16'ha53c)$fatal(1,"settings changed");
   for(j=(1<<(chipno+6));j<2048;j=j+1)
    if(saves[j] !== (org?16'hffff:16'h0000))$fatal(1,"out of chip range");
   $display("PASS EEPROM chip %0d x%0d persistence, protection, wrap, erase, bulk, isolation",chipno,bits);
  end
 end
endtask

module save_cpu(input clk,reset,fast,boot_write,header_write,
 input [19:0] load_address,input [15:0] md_word,
 output [15:0] ram_a,input [7:0] ram_q,output [7:0] ram_d,output ram_write,
 input [7:0] cart_byte, input [19:0] size,output [19:0] cart_addr,output cart_read,input cart_ack,output [10:0] addr,output [15:0] data,
 input [15:0] din,output we,output cs,sk,di,q);
 everlynx core(.clk64(clk),.reset(reset),.freeze(1'b0),.turbo_enable(fast),
 .cart_ack(cart_ack),.cart_read(cart_read),.cart_addr(cart_addr),.cart_byte(cart_byte),.file_size(size),
 .header_write(header_write),.boot_write(boot_write),.pad(9'd0),
 .load_address(load_address),.md_word(md_word),.ram_q(ram_q),
 .ram_a(ram_a),.ram_d(ram_d),.ram_write(ram_write),
 .ee_enable(1'b1),.ee_cs(cs),.ee_sk(sk),.ee_di(di),.ee_do(q));
 lynx_eeprom store(.clk(clk),.reset(reset),.kind(4'd1),
 .cs(cs),.sk(sk),.di(di),.dout(q),.addr(addr),.data(data),.din(din),.we(we));
endmodule

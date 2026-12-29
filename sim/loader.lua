-- Exercise the linked 68000 launcher against a scripted MCU and CRC result.
-- The CRC arithmetic itself is tested on the real mapper RTL in board.sv.
local n,idx=0,1
local bytes=''
local path='/test.LyX'
local space=manager.machine.devices[':maincpu'].spaces['program']
local sent={}
local cmd=0
local expected=tonumber(os.getenv("ROTATE"))
local count=0
local fault=os.getenv('FAULT')
local reset_count=false
local reads=0
local booted=false
local kind,header=nil,nil
local alpine=fault=='95a1ea09' or fault=='6be0e860' or fault=='headered'
local crc=({[0]=0,[1]=0xa53649f1,[2]=0x0271b6e9})[expected]
if fault then crc=fault=='headered' and 0x95a1ea09 or tonumber(fault,16) or 0 end
local words=({['7f0ec7ad']=65536,['headered']=262144,['95a1ea09']=262144,['6be0e860']=262144,['2393135f']=262144,['6eb659d7']=131040})[fault] or 131072
local function queue(s) bytes=bytes..s end
readtap=space:install_read_tap(0x320000,0x320067,'metadata',function(a,d,m)
 if a==0x320040 then
  reads=reads+1
  if fault and (reads<8 or fault=='missing') then return 0xffff end
  return 0x4c58
 end
 if a==0x320062 then return #bytes end
 if a==0x320060 then local b=string.byte(bytes);bytes=bytes:sub(2);return b or 0 end
 if a==0x320064 then return (fault and count~=words) and 0 or crc>>16 end
 if a==0x320066 then return (fault and count~=words) and 0 or crc&65535 end
 return 0
end)
writetap=space:install_write_tap(0x320000,0x320067,'launch',function(a,d,m)
 if a==0x320060 then
  sent[#sent+1]=d&255
  local k=#sent
  if k==7 then queue(string.pack('>I2',#path)..path) end
  if k==11 then queue(string.char(165,0)) end
  if k==17+#path then queue(fault and string.char(4) or string.char(0)..string.pack('>I4',131136)..string.rep(string.char(0),7)) end
 end
 if a==0x32004c and not header then header=d end
 if a==0x320054 then kind=d end
 if a==0x320048 and #sent>0 and not reset_count then count=0;reset_count=true end
 if a==0x32004e then count=count+1 end
 if a==0x320040 and d%2==1 then
  if header==(alpine and 1 or 0) and kind==(alpine and 1 or fault and 0 or 11) and fault~="missing" and fault~="bad" and count==(fault and (words==131040 and 131072 or words) or 65536) and (not fault or #sent==0) and d==(expected==0 and 1 or 9) then print('PASS launcher',expected,count) else print('FAIL',count,d) end
  booted=true
 end
 if a==0x320042 and booted then manager.machine:exit() end
end)
emu.register_frame_done(function()
 n=n+1
 if n==350 and not booted then
  if (fault=='missing' and reads==4096 and #sent==0) or (fault=='bad' and count==262144 and #sent>0) then
   print('PASS refused',fault,reads,count)
   manager.machine:exit()
  end
 end
 if n==370 then print('TIMEOUT',#sent,count);manager.machine:exit() end
end)

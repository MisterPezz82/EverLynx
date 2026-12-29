-- Feed a neutral synthetic frame into the linked 68000 launcher.
local space=manager.machine.devices[':maincpu'].spaces['program']
local mode=os.getenv("VIEW")
local crc=({cw=0xa53649f1,ccw=0x0271b6e9,off=0xa53649f1,night=0x0271b6e9})[mode] or 0x139f301d
local n,acks,prev=0,0,nil
local settings=({night=0xa5e1,off=0xa541})[mode] or 0
readtap=space:install_read_tap(0x320000,0x3200bf,'mapper',function(a,d,m)
 if a==0x320040 then return 0x4c58 end
 if a==0x320050 then return settings end
 if a==0x320020 then return 1 end
 if a==0x320064 then return crc>>16 end
 if a==0x320066 then return crc&65535 end
 if a%32==2 then return 0x422 end
 return 0
end)
writetap=space:install_write_tap(0x320000,0x320067,'ack',function(a,d,m)
 if a==0x320040 and d%2==1 then print(mode,'start',n) end
 if a==0x320020 then
  if prev and n-prev~=2 then print('FAIL cadence',n-prev) end
  prev=n;acks=acks+1
 end
end)
emu.register_frame_done(function()
 n=n+1
 if acks>=16 then
  for _,s in pairs(manager.machine.screens) do s:snapshot(mode..'.png');break end
  print('PASS',mode,n,acks);manager.machine:exit()
 elseif n>500 then print('FAIL timeout');manager.machine:exit() end
end)

local n=0
emu.register_frame_done(function()
 n=n+1
 if n==60 then
  for _,s in pairs(manager.machine.screens) do s:snapshot("vdp.png") break end
  manager.machine:exit()
 end
end)

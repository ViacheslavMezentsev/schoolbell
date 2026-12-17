-- Apply the MR3020 v3 slide switch to wireless, never to Ethernet.
local identity=require('schoolbell.device_identity')
local M={}
M.interval=2

function M.desired(host)
 local info=identity.read(nil,host)
 if info.board_name~='tplink,tl-mr3020-v3' and info.board_name~='tplink_tl-mr3020-v3' then return nil end
 if info.switch_state~='ready' then return 'off' end -- fail closed on this board
 return info.position=='AP' and 'on' or 'off'
end

local function radio_up(host)
 if host.radio_up then return host.radio_up() end
 local pipe=io.popen('/bin/ubus call network.wireless status 2>/dev/null','r')
 if not pipe then return nil end
 local raw=pipe:read(16385);pipe:close()
 if not raw or #raw>16384 then return nil end
 local data=require('luci.jsonc').parse(raw)
 if type(data)~='table' then return nil end
 for _,radio in pairs(data) do if type(radio)=='table' and radio.up==true then return true end end
 return false
end
function M.controller(host)
 host=host or {}
 local run=host.run or os.execute
 local previous,count,applied
 local guarded=host.boot_guard
 return function()
  local desired=M.desired(host)
  if desired==nil then previous=nil;count=0;return nil end
  if desired~=previous then previous=desired;count=1 else count=count+1 end
  if count<2 then return nil end
  if guarded then
   -- netifd must have consumed the temporary disable before we remove it.
   local ready=run('/bin/ubus -t 5 wait_for network.wireless && /etc/init.d/schoolbell-wifi-boot release')
   if ready~=0 and ready~=true then return false end
   guarded=false
   applied='pending'
  elseif applied==nil and desired=='on' then
   -- A package restart must not interrupt an already running AP.
   applied='on'
   return 'on'
  end
  if desired==applied then
   if desired~='off' or count%10~=0 then return nil end
   local ok,up=pcall(radio_up,host)
   if ok and up==false then return nil end
  end
  local result=run(desired=='on' and '/sbin/wifi up' or '/sbin/wifi down')
  if result==0 or result==true then applied=desired;return desired end
  return false
 end
end
return M

-- Authenticated Wi-Fi settings for the single MR3020 v3 AP.
local M={}
local function valid_ssid(v)
 return type(v)=='string' and #v>=1 and #v<=32 and not v:find('[%c]')
end
local function valid_key(v)
 return type(v)=='string' and #v>=8 and #v<=63 and not v:find('[^!-~]')
end
local function ap(c)
 local chosen
 c:foreach('wireless','wifi-iface',function(row)
  if row.mode=='ap' and row.device=='radio0' and not chosen then chosen=row['.name'] end
 end)
 return chosen
end
local function supported()
 local f=io.open('/tmp/sysinfo/board_name','r')
 if not f then return false end
 local board=f:read(96);f:close()
 return board and (board:match('^tplink,tl%-mr3020%-v3%s*$') or board:match('^tplink_tl%-mr3020%-v3%s*$'))~=nil
end
local function random_key()
 local f=assert(io.open('/dev/urandom','rb'))
 local bytes=assert(f:read(12));f:close()
 assert(#bytes==12)
 return (bytes:gsub('.',function(c)return string.format('%02x',c:byte())end))
end
local function device_mac()
 local f=io.open('/sys/class/net/br-lan/address','r')
 local raw=f and f:read(32) or '';if f then f:close() end
 local mac=raw:match('^%s*(%x%x:%x%x:%x%x:%x%x:%x%x:%x%x)%s*$')
 return mac and mac:upper() or nil
end
local function default_ssid()
 local mac=device_mac()
 if mac then return 'Schoolbell-'..mac:sub(-5):gsub(':','') end
 return 'Schoolbell'
end
local function radio_up()
 local pipe=io.popen('/bin/ubus call network.wireless status 2>/dev/null','r')
 if not pipe then return nil end
 local raw=pipe:read(16385);pipe:close()
 if not raw or #raw>16384 then return nil end
 local ok,json=pcall(require,'luci.jsonc')
 if not ok then return nil end
 local parsed,values=pcall(json.parse,raw)
 if not parsed or type(values)~='table' or type(values.radio0)~='table' then return nil end
 if type(values.radio0.up)~='boolean' then return nil end
 return values.radio0.up
end
function M.snapshot(c,reveal,read_radio)
 if not supported() then return {ok=false,code='unsupported'} end
 c=c or require('luci.model.uci').cursor()
 local section=ap(c)
 if not section then return {ok=false,code='no_ap'} end
 local key=c:get('wireless',section,'key')
 local encryption=c:get('wireless',section,'encryption')
 local secured=(encryption=='psk2' or encryption=='psk-mixed') and valid_key(key)
 local enabled=c:get('wireless','radio0','disabled')~='1' and c:get('wireless',section,'disabled')~='1'
 local ok,up=pcall(read_radio or radio_up)
 local result={ok=true,ssid=c:get('wireless',section,'ssid') or '',enabled=enabled,secured=secured and true or false,mac=device_mac()}
 if ok and type(up)=='boolean' then result.radio_up=up end
 if reveal and secured then result.password=key end
 return result
end
function M.configure(options,c,run,generate)
 if not supported() then return {ok=false,code='unsupported'} end
 c=c or require('luci.model.uci').cursor()
 run=run or os.execute
 generate=generate or random_key
 local section=ap(c)
 if not section then return {ok=false,code='no_ap'} end
 if options.enabled~='true' and options.enabled~='false' then return {ok=false,code='invalid'} end
 local enabled=options.enabled=='true'
 local ssid=options.ssid
 if enabled then
  if ssid==nil or ssid=='' or ssid=='OpenWrt' then ssid=default_ssid() end
  if not valid_ssid(ssid) then return {ok=false,code='ssid'} end
  local key=options.password
  if key==nil or key=='' then
   local current=c:get('wireless',section,'key')
   local encryption=c:get('wireless',section,'encryption')
   key=(encryption=='psk2' or encryption=='psk-mixed') and valid_key(current) and current or generate()
  end
  if not valid_key(key) then return {ok=false,code='password'} end
  c:set('wireless',section,'ssid',ssid)
  c:set('wireless',section,'encryption','psk2')
  c:set('wireless',section,'key',key)
  c:set('wireless',section,'disabled','0')
  c:set('wireless','radio0','disabled','0')
 else
  c:set('wireless',section,'disabled','1')
 end
 if not c:commit('wireless') then return {ok=false,code='write'} end
 local info=require('schoolbell.device_identity').read()
 local command=enabled and info.position=='AP' and '/sbin/wifi up' or '/sbin/wifi down'
 local status=run(command)
 local result=M.snapshot(c,enabled)
 if status~=0 and status~=true then result.ok=false;result.code='apply' end
 return result
end
return M

package.path='src/lua/?.lua;'..package.path
local position='AP'
package.loaded['schoolbell.device_identity']={read=function()return {position=position}end}
local oldopen=io.open
local board='tplink,tl-mr3020-v3'
local mac_available=true
io.open=function(path)
 if path=='/tmp/sysinfo/board_name' then return {read=function()return board end,close=function()end} end
 if path=='/sys/class/net/br-lan/address' then
  if not mac_available then return nil end
  return {read=function()return '02:00:00:00:ab:cd' end,close=function()end}
 end
 return oldopen(path)
end
local M=require('schoolbell.wifi_settings')
local data={radio0={disabled='1'},default_radio0={mode='ap',device='radio0',ssid='OpenWrt',encryption='none',disabled='1'}}
local commits=0
local c={}
function c:foreach(_,kind,fn) assert(kind=='wifi-iface');fn({['.name']='default_radio0',mode='ap',device='radio0'}) end
function c:get(_,section,key)return data[section][key]end
function c:set(_,section,key,value)data[section][key]=value end
function c:commit(name)assert(name=='wireless');commits=commits+1;return true end
local commands={}
local run=function(command)commands[#commands+1]=command;return 0 end
assert(M.snapshot(c,false,function()return false end).radio_up==false)
assert(M.snapshot(c,false,function()return true end).radio_up==true)
assert(M.snapshot(c,false,function()error('unavailable')end).radio_up==nil)
assert(M.snapshot(c).enabled==false and M.snapshot(c).password==nil and M.snapshot(c).mac=='02:00:00:00:AB:CD')
local made=M.configure({enabled='true',ssid='',password=''},c,run,function()return '0123456789abcdef01234567'end)
assert(made.ok and made.enabled and made.secured and made.password=='0123456789abcdef01234567')
assert(made.ssid=='Schoolbell-ABCD' and commands[1]=='/sbin/wifi up' and commits==1)
assert(M.snapshot(c).password==nil and M.snapshot(c,true).password==made.password)
assert(M.configure({enabled='true',ssid='A',password='bad'},c,run).code=='password' and commits==1)
position='WISP'
assert(M.configure({enabled='true',ssid='School',password=''},c,run).ok and commands[2]=='/sbin/wifi down')
assert(M.configure({enabled='false'},c,run).ok and commands[3]=='/sbin/wifi down')
assert(M.snapshot(c).enabled==false)
mac_available=false
assert(M.snapshot(c).mac==nil)
mac_available=true
board='other'
assert(M.configure({enabled='true'},c,run).code=='unsupported' and commits==3)
io.open=oldopen
print('PASS Wi-Fi settings: default WPA2 provisioning, secret reveal only on request, AP gate, disable, validation, unsupported board')

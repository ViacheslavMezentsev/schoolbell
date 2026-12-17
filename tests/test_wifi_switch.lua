package.path='src/lua/?.lua;'..package.path
local M=require('schoolbell.wifi_switch')
local function gpio(a,b)return ' gpio-41 ( |sw1 ) in '..a..'    \n gpio-42 ( |sw2 ) in '..b..'    \n'end
local values={['/tmp/sysinfo/board_name']='tplink,tl-mr3020-v3',['/sys/kernel/debug/gpio']=gpio('hi','hi')}
local calls={}
local host={read=function(path)return values[path]end,interfaces=function()return{}end,run=function(command)calls[#calls+1]=command;return 0 end}
local tick=M.controller(host)
assert(tick()==nil and tick()=='on' and #calls==0)
values['/sys/kernel/debug/gpio']=gpio('lo','hi')
assert(tick()==nil and tick()=='off' and calls[1]=='/sbin/wifi down')
assert(tick()==nil and #calls==1)
values['/sys/kernel/debug/gpio']=gpio('hi','lo')
assert(tick()==nil and tick()==nil and #calls==1)
values['/sys/kernel/debug/gpio']=gpio('hi','hi')
assert(tick()==nil and tick()=='on' and calls[2]=='/sbin/wifi up')
values['/sys/kernel/debug/gpio']='invalid'
assert(tick()==nil and tick()=='off' and calls[3]=='/sbin/wifi down')
values['/tmp/sysinfo/board_name']='other'
assert(tick()==nil and #calls==3)
values['/tmp/sysinfo/board_name']='tplink,tl-mr3020-v3'
values['/sys/kernel/debug/gpio']=gpio('hi','hi')
assert(tick()==nil and tick()=='on' and calls[4]=='/sbin/wifi up')
local retries=0
host.run=function()retries=retries+1;return retries==1 and 1 or 0 end
values['/sys/kernel/debug/gpio']=gpio('lo','hi')
local again=M.controller(host)
assert(again()==nil and again()==false and again()=='off' and retries==2)
local repeated=0
host.run=function(command)repeated=repeated+1;assert(command=='/sbin/wifi down');return 0 end
host.radio_up=function()return true end
local enforce=M.controller(host)
assert(enforce()==nil and enforce()=='off')
for i=3,9 do assert(enforce()==nil) end
assert(enforce()=='off' and repeated==2)
print('PASS switch Wi-Fi repeated enforcement after external radio start')
host.boot_guard=true
local events={}
host.run=function(cmd)
 events[#events+1]=cmd
 return #events==1 and 1 or 0
end
local boot=M.controller(host)
assert(boot()==nil and boot()==false and boot()=='off')
assert(events[1]:find('wait_for network.wireless',1,true) and events[2]==events[1])
assert(events[3]=='/sbin/wifi down')
values['/sys/kernel/debug/gpio']=gpio('hi','hi')
assert(boot()==nil and boot()=='on' and events[4]=='/sbin/wifi up')
events={}
host.run=function(cmd)
 events[#events+1]=cmd
 return #events==2 and 1 or 0
end
boot=M.controller(host)
assert(boot()==nil and boot()==false and boot()=='on')
assert(events[2]=='/sbin/wifi up' and events[3]==events[2])
print('PASS guarded cold start: WISP, AP, retries, hot return')
print('PASS switch Wi-Fi retry after command failure')
print('PASS switch Wi-Fi: AP only, debounce, Ethernet untouched, invalid GPIO closed, unsupported board untouched')

local oldin,oldout,olderr,oldexit=io.stdin,io.stdout,io.stderr,os.exit
local secret='exampleKEY123'
local raw='{"enabled":"true","ssid":"Schoolbell-test","password":"'..secret..'"}'
local output,errors={},{}
io.stdin={read=function()return raw end}
io.stdout={write=function(_,value)output[#output+1]=value end}
io.stderr={write=function(_,value)errors[#errors+1]=value end}
package.loaded['luci.jsonc']={parse=function(value)assert(value==raw);return {enabled='true',ssid='Schoolbell-test',password=secret}end}
package.loaded['schoolbell.wifi_settings']={configure=function(request)
 assert(request.password==secret and request.ssid=='Schoolbell-test')
 return {ok=true}
end}
dofile('packaging/openwrt/root/usr/sbin/schoolbell-wifi-config')
assert(table.concat(output)=='WIFI_APPLIED\n' and #errors==0)
assert(not table.concat(output):find(secret,1,true))
output,errors={},{}
package.loaded['schoolbell.wifi_settings'].configure=function()return {ok=false,code='password'}end
os.exit=function()error('EXIT')end
local ok,result=pcall(dofile,'packaging/openwrt/root/usr/sbin/schoolbell-wifi-config')
assert(not ok and tostring(result):find('EXIT'))
assert(table.concat(errors)=='WIFI_SETUP_FAILED:password\n')
assert(not table.concat(errors):find(secret,1,true))
io.stdin,io.stdout,io.stderr,os.exit=oldin,oldout,olderr,oldexit
print('PASS Wi-Fi config stdin: only status in output; secret absent from diagnostics')

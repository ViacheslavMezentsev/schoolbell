(function(){
'use strict';
var root=document.getElementById('schedule-editor'),url=root&&root.dataset.wifi,token=root&&root.dataset.token;
var enabled=document.getElementById('wifi-enabled'),ssid=document.getElementById('wifi-ssid'),password=document.getElementById('wifi-password-new');
var save=document.getElementById('wifi-save'),reveal=document.getElementById('wifi-reveal'),result=document.getElementById('wifi-result');
var status=document.getElementById('wifi-status'),mac=document.getElementById('wifi-mac'),summary=document.getElementById('wifi-summary'),current=document.getElementById('wifi-current-password'),wrap=document.getElementById('wifi-current-wrap');
var toggle=document.getElementById('wifi-password-toggle'),copy=document.getElementById('wifi-copy'),busy=false,available=false;
function controls(){
 var blocked=!available||busy||!!window.schoolbellSessionBlocked;
 enabled.disabled=blocked;ssid.disabled=blocked;password.disabled=blocked;save.disabled=blocked;
 reveal.disabled=blocked;copy.disabled=blocked||wrap.hidden;
}
function render(data,summaryOnly){
 available=!!(data&&data.ok);
 if(!available){status.textContent=data&&data.code==='unsupported'?'Управление Wi-Fi доступно только на MR3020 v3.':data&&data.code==='no_ap'?'Точка доступа Wi-Fi не найдена. Проверьте комплект OpenWrt.':'Настройки Wi-Fi недоступны.';summary.textContent='Нет данных';mac.textContent='MAC устройства: нет данных';controls();return;}
 var actual=data.radio_up===true?'Включён':data.radio_up===false?'Выключен':'Состояние неизвестно';
 summary.textContent=(data.ssid||'Имя не задано')+' · '+actual;
 mac.textContent='MAC устройства (LAN): '+(data.mac||'нет данных');
 status.textContent=data.enabled?(data.secured?'Wi-Fi настроен для AP. Сейчас: '+actual.toLowerCase()+'.':'Внимание: текущая сеть без пароля. Задайте новый пароль и сохраните настройку.'):'Wi-Fi выключен в настройках. Проводное подключение работает.';
 if(!summaryOnly){enabled.checked=!!data.enabled;ssid.value=data.ssid||'';
  if(data.password){current.value=data.password;wrap.hidden=false;}else{current.value='';wrap.hidden=true;}}
 controls();
}
async function request(fields){
 var abort=new AbortController(),timer=setTimeout(function(){abort.abort();},15000);
 try{var options={method:fields?'POST':'GET',credentials:'same-origin',cache:'no-store',redirect:'error',signal:abort.signal};
  if(fields)options.body=new URLSearchParams(Object.assign({token:token},fields));
  var response=await fetch(url,options);if(!response.ok)throw Error();
  return await response.json();
 }finally{clearTimeout(timer);}
}
if(!url||token==='demo'){
 status.textContent='В демо нет физического Wi-Fi. На устройстве эти настройки доступны после входа.';
 summary.textContent='Нет устройства';mac.textContent='MAC устройства: нет устройства';return;
}
request().then(render).catch(function(){render(null);});
setInterval(function(){if(busy||document.visibilityState==='hidden'||window.schoolbellSessionBlocked)return;
 request().then(function(data){render(data,true);}).catch(function(){summary.textContent='Состояние неизвестно';});
},5000);
save.addEventListener('click',async function(){
 if(save.disabled)return;
 busy=true;controls();result.textContent='Сохраняем Wi-Fi…';
 try{
  var data=await request({action:'configure',enabled:String(enabled.checked),ssid:ssid.value,password:password.value});
  if(!data.ok){var errors={ssid:'Имя сети должно содержать от 1 до 32 байт.',password:'Пароль: 8–63 печатных символа.',no_ap:'Точка доступа не найдена.',write:'Не удалось сохранить настройки.',apply:'Настройки сохранены, но запуск Wi-Fi не подтверждён. Проверьте положение переключателя и обновите состояние.'};result.textContent=errors[data.code]||'Настройки не применены.';return;}
  password.value='';render(data);result.textContent=data.enabled?'Сохранено. Сеть доступна в положении AP; запишите показанный пароль.':'Wi-Fi выключен. Проводное подключение сохранено.';
 }catch(_){result.textContent='Не удалось проверить сохранение. Обновите страницу и сверьте состояние.';}
 finally{busy=false;controls();}
});
reveal.addEventListener('click',async function(){
 if(reveal.disabled)return;busy=true;controls();
 try{var data=await request({action:'reveal'});if(data.ok&&data.password){current.value=data.password;wrap.hidden=false;result.textContent='Пароль показан только в этом окне.';}else result.textContent='Защищённая сеть ещё не настроена.';}
 catch(_){result.textContent='Не удалось прочитать пароль.';}finally{busy=false;controls();}
});
toggle.addEventListener('click',function(){password.type=password.type==='password'?'text':'password';var shown=password.type==='text';toggle.setAttribute('aria-pressed',String(shown));toggle.setAttribute('aria-label',shown?'Скрыть новый пароль':'Показать новый пароль');toggle.title=toggle.getAttribute('aria-label');});
copy.addEventListener('click',async function(){if(wrap.hidden)return;try{await navigator.clipboard.writeText(current.value);result.textContent='Пароль скопирован.';}catch(_){result.textContent='Копирование недоступно. Выделите пароль в поле.';}});
window.addEventListener('schoolbell-session-lost',function(){current.value='';wrap.hidden=true;available=false;controls();});
}());

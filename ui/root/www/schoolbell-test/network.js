(function(){
'use strict';
var root=document.getElementById('schedule-editor'),enabled=document.getElementById('network-enabled'),host=document.getElementById('network-host'),save=document.getElementById('network-save'),result=document.getElementById('network-result');
var current=null,busy=false,dirty=false;
function valid(s){return typeof s==='string' && s.length>0 && s.length<=253 && s.split('.').every(function(p){return /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/i.test(p);});}
function controls(){var blocked=!current || busy || !!window.schoolbellSessionBlocked;enabled.disabled=blocked;host.disabled=blocked;save.disabled=blocked || !dirty || !valid(host.value);}
function duration(seconds){
 if(seconds<60)return Math.floor(seconds)+' с';
 if(seconds<3600)return Math.floor(seconds/60)+' мин';
 if(seconds<86400)return Math.floor(seconds/3600)+' ч';
 return Math.floor(seconds/86400)+' дн.';
}
window.schoolbellClockGap=function(delta){
 var el=document.getElementById('network-clock-gap');if(!el)return;
 el.hidden=window.schoolbellSessionBlocked===true || !Number.isFinite(delta) || Math.abs(delta)<=5;
 el.textContent=el.hidden?'':'Часы '+(delta>0?'отстают':'спешат')+' на '+Math.round(Math.abs(delta))+' с';
 el.title=el.hidden?'':'Сравнение с часами браузера. Проверьте время на обоих устройствах.';
};
function line(id,prefix,value){
 var el=document.getElementById(id);if(!el)return;value=value || {state:'unknown'};
 var names={available:'доступен',unconfirmed:'не подтверждён',checking:'проверка…',unknown:'нет данных',disabled:'проверка выключена',synced:'синхронизирован',waiting:'ожидание синхронизации',stopped:'служба остановлена',demo:'нет данных'};
 var text=names[value.state] || names.unknown;if(prefix==='NTP' && value.state==='disabled')text='выключен';
 var confirmed=prefix==='NTP' && value.confirmation==='stratum' && Number.isFinite(value.confirmed_epoch) &&
  Number.isFinite(value.age_seconds) && value.age_seconds>=0 &&
  (value.state==='synced' || (value.state==='waiting' && value.age_seconds>900));
 if(confirmed){
  text=(value.state==='synced'?'синхронизация':'последнее подтверждение')+' '+duration(value.age_seconds)+' назад';
 }
 el.textContent=prefix+' · '+text;el.dataset.tone=['unconfirmed','stopped'].includes(value.state) || (value.state==='waiting' && !confirmed)?'warning':'normal';
 var info=prefix==='Интернет'?'Ответ проверяемого адреса; отсутствие ответа не доказывает отсутствие Интернета.':'Состояние синхронизации часов Школьника. Запущенная служба и её периодические уведомления не подтверждают свежий обмен с сервером. Отсутствие подтверждения не означает, что часы неверны.';
 if(value.host)info+=' Адрес: '+value.host+'.';
 if(typeof value.age_seconds==='number')info+=' Давность '+(prefix==='Интернет'?'проверки':'события NTP')+': '+value.age_seconds+' с.';
 if(confirmed){
  info+=' Подтверждение по времени браузера: '+new Date(value.confirmed_epoch*1000).toLocaleString('ru-RU')+'.';
 }
 el.title=value.state==='demo'?'Устройство не подключено; состояние сети и NTP неизвестно.':info;
}
window.schoolbellNetworkRender=function(snapshot){
 line('network-internet','Интернет',snapshot && snapshot.internet);line('network-ntp','NTP',snapshot && snapshot.ntp);
 if(snapshot && snapshot.config){current=snapshot.config;if(!dirty && !busy){enabled.checked=current.enabled;host.value=current.host;}}
 else current=null;
 controls();
};
function change(){dirty=!!current && (enabled.checked!==current.enabled || host.value!==current.host);controls();}
enabled.addEventListener('change',change);host.addEventListener('input',change);
save.addEventListener('click',async function(){
 if(save.disabled)return;busy=true;controls();result.textContent='Сохраняем…';
 var abort=new AbortController(),timer=setTimeout(function(){abort.abort();},15000);
 try{var r=await fetch(root.dataset.network,{method:'POST',credentials:'same-origin',cache:'no-store',redirect:'error',signal:abort.signal,body:new URLSearchParams({token:root.dataset.token,enabled:String(enabled.checked),host:host.value})});
  if(!r.ok)throw Error();var data=await r.json();if(!data.ok)throw Error();
  dirty=false;busy=false;window.schoolbellNetworkRender(data.network);result.textContent='Сохранено. Следующая проверка — в течение минуты.';
 }catch(_){result.textContent='Сохранение не подтверждено. Обновите страницу и проверьте настройку.';}
 finally{clearTimeout(timer);busy=false;controls();}
});
window.addEventListener('schoolbell-session-lost',function(){current=null;window.schoolbellClockGap(null);window.schoolbellNetworkRender(null);});
}());

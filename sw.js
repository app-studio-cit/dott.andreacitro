// Service worker: nessuna cache dei dati; gestisce solo le notifiche push.
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('push',e=>{
  let d={};try{d=e.data?e.data.json():{}}catch(_){}
  e.waitUntil((async()=>{await self.registration.showNotification(d.title||'Studio Citro',{body:d.body||'',icon:'icon-192.png',badge:'icon-192.png',data:{url:d.url||'./'}});
  if(self.navigator.setAppBadge)await self.navigator.setAppBadge((await self.registration.getNotifications()).length||1).catch(()=>{});
  })());
});
self.addEventListener('notificationclick',e=>{
  e.notification.close();
  e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(l=>{for(const c of l){if('focus' in c)return c.focus()}return self.clients.openWindow(e.notification.data?.url||'./')}));
});

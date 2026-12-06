// Catchie Service Worker – hält die App offline startfähig
const V='catchie-v4';
const CORE=['./','./index.html','./manifest.webmanifest','./icon.svg','./icon-180.png','./icon-192.png','./icon-512.png'];
const CDN=['https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css','https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js','https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.min.js'];
self.addEventListener('install',e=>{e.waitUntil((async()=>{const c=await caches.open(V);await c.addAll(CORE);await Promise.allSettled(CDN.map(u=>c.add(new Request(u,{mode:'cors'}))));self.skipWaiting()})())});
self.addEventListener('activate',e=>{e.waitUntil((async()=>{for(const k of await caches.keys())if(k!==V&&k!=='catchie-tiles')await caches.delete(k);await self.clients.claim()})())});
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET')return;const u=new URL(r.url);
  // App selbst: erst Netz (für Updates), sonst Zwischenspeicher
  if(u.origin===location.origin){e.respondWith((async()=>{try{const n=await fetch(r);if(n.ok){const c=await caches.open(V);c.put(r,n.clone())}return n}catch(_){return(await caches.match(r,{ignoreSearch:true}))||(await caches.match('./index.html'))}})());return}
  // Bibliotheken und Schriften: Zwischenspeicher zuerst
  if(/cdn\.jsdelivr\.net|fonts\.(googleapis|gstatic)\.com/.test(u.host)){e.respondWith((async()=>{const m=await caches.match(r);if(m)return m;try{const n=await fetch(r);if(n.ok||n.type==='opaque'){const c=await caches.open(V);c.put(r,n.clone())}return n}catch(_){return m||Response.error()}})());return}
  // Kartenkacheln: zuletzt gesehene Ausschnitte für offline merken (max. ~600)
  if(/tile\.openstreetmap\.org|arcgisonline\.com/.test(u.host)){e.respondWith((async()=>{const c=await caches.open('catchie-tiles');const m=await c.match(r);
    const net=fetch(r).then(async n=>{if(n.ok||n.type==='opaque'){await c.put(r,n.clone());const ks=await c.keys();if(ks.length>600)for(const k of ks.slice(0,ks.length-600))await c.delete(k)}return n}).catch(()=>null);
    return m||(await net)||Response.error()})())}
});

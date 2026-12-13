const CACHE = "textile-v24";
const ASSETS = ["./", "./index.html", "./manifest.json", "./icon.svg"];

self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(CACHE).then(cache => cache.addAll(ASSETS))
  );
  self.skipWaiting();
});

self.addEventListener("activate", event => {
  event.waitUntil(
    caches.keys().then(keys =>
      Promise.all(keys.filter(key => key !== CACHE).map(key => caches.delete(key)))
    )
  );
  self.clients.claim();
});

self.addEventListener("fetch", event => {
  if (event.request.method !== "GET") return;
  event.respondWith((async()=>{
    const url=new URL(event.request.url);
    const isAppShell=url.pathname.endsWith("/")||url.pathname.endsWith("/index.html")||url.pathname.endsWith("/manifest.json")||url.pathname.endsWith("/sw.js");
    if(isAppShell){
      try{
        const fresh=await fetch(event.request,{cache:"no-store"});
        const cache=await caches.open(CACHE);
        cache.put(event.request,fresh.clone());
        return fresh;
      }catch(error){
        return (await caches.match(event.request))||caches.match("./index.html");
      }
    }
    return (await caches.match(event.request))||fetch(event.request);
  })());
});

// 앱 껍데기(HTML/아이콘)만 캐시합니다. Supabase 요청(로그인·게시판 데이터)은 캐시하지 않고 항상 네트워크로 보냅니다.
const CACHE = "yju-shell-v2";
const SHELL = ["./", "index.html", "manifest.webmanifest", "icon.svg"];
self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener("fetch", e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== "GET" || url.origin !== location.origin) return; // 외부(Supabase, CDN)는 그대로 통과
  // 네트워크 우선, 실패(오프라인) 시 캐시 → 항상 최신 화면을 먼저 보여줌
  e.respondWith(fetch(req).then(res => {
    const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); return res;
  }).catch(() => caches.match(req).then(r => r || caches.match("index.html"))));
});

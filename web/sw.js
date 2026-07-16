// Service worker minimo, a proposito.
//
// Flutter 3.41 dejo de generar el suyo (deprecaron --pwa-strategy) porque cachear
// los assets provocaba que la gente se quedara clavada en versiones viejas. No
// repetimos ese error: aqui NO se cachea nada de la app. Siempre va a la red.
//
// Existe por dos razones concretas:
//  1. Tener un 'fetch' handler es lo que hace que Chrome ofrezca "Instalar app".
//  2. Si se cae la conexion, la clinica ve una pagina nuestra explicandolo en vez
//     del error del navegador, que parece que la app se rompio.
const CACHE = 'san-jose-sin-conexion-v1';
const PAGINA_SIN_CONEXION = 'sin-conexion.html';

self.addEventListener('install', (evento) => {
  evento.waitUntil(
    caches.open(CACHE)
      .then((c) => c.add(new Request(PAGINA_SIN_CONEXION, { cache: 'reload' })))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (evento) => {
  evento.waitUntil(
    caches.keys()
      .then((claves) => Promise.all(
        claves.filter((k) => k !== CACHE).map((k) => caches.delete(k)),
      ))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (evento) => {
  // Solo intervenimos al abrir la app. El resto (main.dart.js, canvaskit, API)
  // pasa directo a la red sin tocarlo: si cacheamos, servimos builds viejos.
  if (evento.request.mode !== 'navigate') return;
  evento.respondWith(
    fetch(evento.request).catch(() => caches.match(PAGINA_SIN_CONEXION)),
  );
});

// Archivo aparte y no un <script> en linea: el CSP no permite scripts en linea.
// Se registra tras 'load' para no competir con el arranque de Flutter.
window.addEventListener('load', function () {
  if (!('serviceWorker' in navigator)) return;
  navigator.serviceWorker.register('sw.js').catch(function (e) {
    // Que falle el SW no debe tumbar la app: solo perdemos la pagina de
    // "sin conexion" y el aviso de instalar.
    console.warn('No se pudo registrar el service worker:', e);
  });
});

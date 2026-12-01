// Arma www/ (lo que va dentro del APK) a partir de la versión web de la raíz del repo.
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const www = path.join(root, 'www');
fs.rmSync(www, { recursive: true, force: true });
fs.mkdirSync(www, { recursive: true });

const copy = f => { if (fs.existsSync(path.join(root, f))) fs.cpSync(path.join(root, f), path.join(www, f), { recursive: true }); };
['zxing.min.js', 'icon.svg', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png', 'favicon-32.png', 'fonts'].forEach(copy);

const version = Number(process.env.OSO_VERSION_CODE || 1);
let html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
// Dentro del APK no hace falta el service worker (los archivos ya vienen en la app) ni el manifest
html = html.replace(/if \("serviceWorker" in navigator\)[^\n]*\n/, '');
html = html.replace(/<link rel="manifest"[^>]*>\n?/, '');
if (html.includes('serviceWorker.register')) throw new Error('No se pudo quitar el service worker');
const tag = `<script>window.OSO_APK = { version: ${version} };</script>\n`;
html = html.replace('</head>', tag + '</head>');
if (!html.includes('window.OSO_APK')) throw new Error('No se pudo marcar la versión');
fs.writeFileSync(path.join(www, 'index.html'), html);
console.log('www listo, versión', version, fs.readdirSync(www).join(', '));

import { createServer } from 'node:http';
import { createReadStream, existsSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';

const root = normalize(join(process.cwd(), 'build', 'web'));
const port = 5299;
if (!existsSync(join(root, 'index.html'))) {
  throw new Error('build/web/index.html not found; run flutter build web --release first.');
}

createServer((request, response) => {
  let requestPath = decodeURIComponent(new URL(request.url ?? '/', `http://localhost:${port}`).pathname);
  if (requestPath === '/') requestPath = '/index.html';
  const filePath = normalize(join(root, requestPath.replace(/^\/+/, '')));
  if (!filePath.startsWith(root) || !existsSync(filePath)) {
    response.writeHead(404).end('Not found');
    return;
  }
  const contentType = new Map([
    ['.html', 'text/html; charset=utf-8'],
    ['.js', 'text/javascript; charset=utf-8'],
    ['.json', 'application/json; charset=utf-8'],
    ['.wasm', 'application/wasm'],
    ['.png', 'image/png'],
    ['.svg', 'image/svg+xml'],
  ]).get(extname(filePath)) ?? 'application/octet-stream';
  response.writeHead(200, { 'content-type': contentType });
  createReadStream(filePath).pipe(response);
}).listen(port, '127.0.0.1');

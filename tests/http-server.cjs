// A loopback-only fixture for the XHTTP health probe.
const http = require('node:http');
const fs = require('node:fs');
const sockets = new Set();
const server = http.createServer((req, res) => {
  const isProbe = req.method === 'POST' && req.headers.host === 'edge.example.com' &&
    /^\/probe\/0123456789abcdef\/[a-f0-9-]{36}\/0$/.test(req.url);
  res.writeHead(req.url === '/' || isProbe ? 200 : 404);
  res.end('fixture');
});
server.on('connection', socket => {
  sockets.add(socket);
  socket.on('close', () => sockets.delete(socket));
});
function stop() {
  for (const socket of sockets) socket.destroy();
  server.close(() => process.exit(0));
}
process.on('SIGTERM', stop);
setTimeout(stop, 20000);
server.listen(0, '127.0.0.1', () => {
  fs.writeFileSync(process.argv[2], String(server.address().port), 'utf8');
});

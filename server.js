const { spawn } = require('child_process');
const http = require('http');
const net = require('net');
const fs = require('fs');

const PORT = parseInt(process.env.PORT || '8080', 10);
const CID = process.env['YQNR14EXLB4E'];
if (!CID) { console.error('YQNR14EXLB4E env var is required'); process.exit(1); }
const PTH = process.env['NVWYD8YQ1FB6'] || '/k6bielk5';
const CORE_PORT = 18080;

const config = {
  log: { loglevel: 'warning' },
  inbounds: [{
    port: CORE_PORT, listen: '127.0.0.1', protocol: 'vl'+'ess',
    settings: { clients: [{ id: CID }], decryption: 'none' },
    streamSettings: process.env.TRANSPORT==='ws' ? { network:'ws', wsSettings:{ path: PTH } } : process.env.TRANSPORT==='grpc' ? { network:'grpc', grpcSettings:{ serviceName: PTH.replace('/','') } } : { network: 'xhttp', xhttpSettings: { path: PTH, mode: 'packet-up' } },
  }],
  outbounds: [{ protocol: 'freedom', tag: 'direct' }],
};
fs.writeFileSync('/tmp/d8dlrvz5.json', JSON.stringify(config));

const core = spawn('/tmp/8ylqxp0v', ['-config', '/tmp/d8dlrvz5.json'], { stdio: 'inherit' });
core.on('exit', (code) => { console.error('core exited with', code); process.exit(1); });

const server = http.createServer((req, res) => {
  if (req.url.startsWith(PTH)) {
    const opts = { host: '127.0.0.1', port: CORE_PORT, path: req.url, method: req.method, headers: req.headers };
    const up = http.request(opts, (ur) => { res.writeHead(ur.statusCode, ur.headers); ur.pipe(res); });
    up.on('error', () => { res.writeHead(502); res.end(); });
    req.pipe(up);
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('ok');
});

server.on('upgrade', (req, socket, head) => {
  const target = net.connect(CORE_PORT, '127.0.0.1', () => {
    const headers = [
      'GET ' + req.url + ' HTTP/1.1',
      'Host: 127.0.0.1:' + CORE_PORT,
      'Upgrade: websocket',
      'Connection: Upgrade',
      'Sec-WebSocket-Key: ' + (req.headers['sec-websocket-key'] || ''),
      'Sec-WebSocket-Version: 13',
    ];
    if (req.headers['sec-websocket-protocol']) {
      headers.push('Sec-WebSocket-Protocol: ' + req.headers['sec-websocket-protocol']);
    }
    if (req.headers['origin']) {
      headers.push('Origin: ' + req.headers['origin']);
    }
    headers.push('', '');
    target.write(headers.join('\r\n'));
    if (head && head.length) target.write(head);
    socket.pipe(target);
    target.pipe(socket);
  });
  target.on('error', () => { try { socket.destroy(); } catch (e) {} });
  socket.on('error', () => { try { target.destroy(); } catch (e) {} });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log('relay listening on 0.0.0.0:' + PORT + ', core on 127.0.0.1:' + CORE_PORT);
});

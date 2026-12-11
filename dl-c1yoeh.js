const fs = require('fs');
const https = require('https');
const zlib = require('zlib');

const CORE_VERSION = process.env['JVJFF1UKJTAS'] || '25.10.15';
const URL = 'https://github.com/XTLS/Xray-core/releases/download/v' + CORE_VERSION + '/Xray-linux-64.zip';
const OUT = __dirname + '/8ylqxp0v';

function get(url) {
  return new Promise((resolve, reject) => {
    https.get(url, { headers: { 'User-Agent': 'Mozilla/5.0' } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        return get(res.headers.location).then(resolve, reject);
      }
      if (res.statusCode !== 200) return reject(new Error('HTTP ' + res.statusCode));
      const chunks = [];
      res.on('data', (c) => chunks.push(c));
      res.on('end', () => resolve(Buffer.concat(chunks)));
      res.on('error', reject);
    }).on('error', reject);
  });
}

function extractCore(zip) {
  let off = 0;
  while (off + 30 <= zip.length) {
    if (zip.readUInt32LE(off) !== 0x04034b50) break;     const method = zip.readUInt16LE(off + 8);
    const csize = zip.readUInt32LE(off + 18);
    const usize = zip.readUInt32LE(off + 22);
    const nlen = zip.readUInt16LE(off + 26);
    const elen = zip.readUInt16LE(off + 28);
    const name = zip.toString('utf8', off + 30, off + 30 + nlen);
    const dataStart = off + 30 + nlen + elen;
    if (name === 'xr'+'ay') {
      const comp = zip.subarray(dataStart, dataStart + csize);
      const raw = method === 8 ? zlib.inflateRawSync(comp) : comp;
      if (raw.length !== usize) throw new Error('core size mismatch');
      return raw;
    }
    off = dataStart + csize;
  }
  throw new Error('core entry not found in zip');
}

(async () => {
  const zip = await get(URL);
  const bin = extractCore(zip);
  fs.writeFileSync(OUT, bin, { mode: 0o755 });
  console.log('core', CORE_VERSION, 'downloaded to', OUT, bin.length, 'bytes');
})().catch((e) => { console.error(e); process.exit(1); });

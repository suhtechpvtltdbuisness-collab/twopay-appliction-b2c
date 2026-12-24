// Local testing only. The API refuses requests from http://localhost:8080, so
// this forwards them without the browser's Origin header.
//
//   node tool/dev_proxy.mjs
//   flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=http://localhost:8787/api/v1
//
// It talks to the LIVE server: OTPs, bookings and payments are real.
import http from 'node:http';
import https from 'node:https';

const API_HOST = 'customer.twopaygo.com';
const APP_ORIGIN = 'http://localhost:8080';
const PORT = 8787;

http
  .createServer((req, res) => {
    const fail = (status, message) => {
      if (res.headersSent) return res.destroy();
      res.writeHead(status, { 'content-type': 'application/json' });
      res.end(JSON.stringify({ success: false, message }));
    };
    // Other websites open in the browser must not be able to use this proxy.
    if (req.headers.origin !== APP_ORIGIN) return fail(403, 'Origin is not allowed');
    if (!req.url.startsWith('/api/v1/')) return fail(404, 'Not found');

    res.setHeader('access-control-allow-origin', APP_ORIGIN);
    res.setHeader('vary', 'Origin');
    if (req.method === 'OPTIONS') {
      res.writeHead(204, {
        'access-control-allow-methods': 'GET,POST,PUT,PATCH,DELETE',
        'access-control-allow-headers': req.headers['access-control-request-headers'] ?? '',
      });
      return res.end();
    }

    const headers = { ...req.headers, host: API_HOST };
    for (const name of Object.keys(headers)) {
      if (/^(origin|referer|cookie|connection|sec-.*)$/.test(name)) delete headers[name];
    }
    const upstream = https.request({ host: API_HOST, path: req.url, method: req.method, headers }, (reply) => {
      for (const [name, value] of Object.entries(reply.headers)) {
        if (!/^(access-control-.*|cross-origin-.*|connection|transfer-encoding|vary|set-cookie|strict-transport-security)$/.test(name)) {
          res.setHeader(name, value);
        }
      }
      // Path and status only: bodies and headers carry OTPs and tokens.
      console.log(reply.statusCode, req.method, req.url.split('?')[0]);
      res.writeHead(reply.statusCode);
      reply.pipe(res);
      reply.on('error', () => res.destroy());
    });
    upstream.on('error', (e) => fail(502, `Proxy could not reach the API: ${e.code}`));
    res.on('close', () => upstream.destroy());
    req.pipe(upstream);
  })
  .listen(PORT, 'localhost', () => console.log(`Proxy on http://localhost:${PORT} -> https://${API_HOST}`));

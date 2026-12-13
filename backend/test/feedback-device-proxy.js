// Used only by the Redmi integration test to disconnect its backend transport.
import http from 'node:http';

let successfulSubmissions = 0;
const proxy = http.createServer((incoming, outgoing) => {
  const request = http.request({
    host: '127.0.0.1',
    port: 8001,
    method: incoming.method,
    path: incoming.url,
    headers: { ...incoming.headers, connection: 'close' },
  }, (response) => {
    outgoing.writeHead(response.statusCode, { ...response.headers, connection: 'close' });
    if (
      incoming.url === '/api/v1/feedbacks/' &&
      response.statusCode === 201 && ++successfulSubmissions === 2
    ) {
      outgoing.once('finish', () => proxy.close());
    }
    response.pipe(outgoing);
  });
  request.on('error', () => outgoing.destroy());
  incoming.pipe(request);
});

proxy.listen(8002, '127.0.0.1');

import release from './release.json';

function apkBody(assets, first, last) {
  let offset = first;
  return new ReadableStream({
    async pull(controller) {
      const part = Math.floor(offset / release.chunkSize);
      const response = await assets.fetch(new URL('https://assets.local/parts/' + part + '.bin'));
      if (!response.ok) throw new Error('APK asset part is unavailable');
      const bytes = new Uint8Array(await response.arrayBuffer());
      const start = offset % release.chunkSize;
      const data = bytes.subarray(start, Math.min(bytes.length, start + last - offset + 1));
      if (!data.length) throw new Error('APK asset part ended unexpectedly');
      controller.enqueue(data);
      offset += data.length;
      if (offset > last) controller.close();
    },
  }).pipeThrough(new FixedLengthStream(last - first + 1));
}

export default {
  fetch(request, env) {
    if (new URL(request.url).pathname !== release.path) {
      return new Response('Not found', { status: 404 });
    }
    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return new Response(null, { status: 405, headers: { Allow: 'GET, HEAD' } });
    }

    const etag = '"sha256-' + release.sha256 + '"';
    const headers = new Headers({
      'Accept-Ranges': 'bytes',
      'Cache-Control': 'no-store',
      'Content-Disposition': 'attachment; filename="' + release.filename + '"',
      'Content-Type': 'application/vnd.android.package-archive',
      'X-Robots-Tag': 'noindex',
      ETag: etag,
    });
    let first = 0;
    let last = release.size - 1;
    let status = 200;
    const ifRange = request.headers.get('If-Range');
    const range = request.headers.get('Range');
    const match = request.method === 'GET' && range && (!ifRange || ifRange === etag)
      && /^bytes=(\d*)-(\d*)$/.exec(range);
    if (match && (match[1] || match[2])) {
      first = match[1] ? Number(match[1]) : Math.max(0, release.size - Number(match[2]));
      if (match[1] && match[2]) last = Math.min(last, Number(match[2]));
      if (first > last) {
        return new Response(null, { status: 416, headers: { 'Content-Range': 'bytes */' + release.size } });
      }
      status = 206;
      headers.set('Content-Range', 'bytes ' + first + '-' + last + '/' + release.size);
    }
    headers.set('Content-Length', String(last - first + 1));
    const body = request.method === 'HEAD' ? null : apkBody(env.PARTS, first, last);
    return new Response(body, { status, headers });
  },
};

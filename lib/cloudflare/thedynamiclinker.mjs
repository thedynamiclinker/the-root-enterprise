export default {
  fetch(request) {
    if (new URL(request.url).hostname === 'thedynamiclinker.com') {
      return fetch(request);
    }
    return new Response('Not found', { status: 404 });
  },
};

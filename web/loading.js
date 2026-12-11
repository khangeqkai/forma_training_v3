// Runs the loading screen (see #loading in index.html). A separate file
// rather than an inline script, so the Content Security Policy in _headers
// can forbid inline scripts.
(function () {
  // The app normally starts within seconds. If it hasn't after this long the
  // download failed or is crawling (weak signal): say so and offer a reload
  // rather than spinning forever.
  var STALLED_AFTER_MS = 15000;

  var loading = document.getElementById('loading');
  var stalledTimer = setTimeout(function () {
    loading.classList.add('stalled');
    // The status's name is what screen readers announce, not its text.
    loading.setAttribute('aria-label',
        'Still loading. This is taking longer than usual. Check your ' +
        'connection, or reload.');
  }, STALLED_AFTER_MS);

  document.getElementById('loading-reload').addEventListener('click', function () {
    window.location.reload();
  });

  // Flutter's first frame replaces the loading screen.
  window.addEventListener('flutter-first-frame', function () {
    clearTimeout(stalledTimer);
    loading.remove();
  });
})();

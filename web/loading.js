// Removes the loading spinner (see #loading in index.html) on Flutter's first
// frame. A separate file rather than an inline script, so the Content Security
// Policy in _headers can forbid inline scripts.
window.addEventListener('flutter-first-frame', function () {
  document.getElementById('loading').remove();
});

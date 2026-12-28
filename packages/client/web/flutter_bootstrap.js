{{flutter_js}}
{{flutter_build_config}}

// For characters missing in the bundled fonts (e.g. an emoji typed by a pupil)
// the engine downloads a font, by default from fonts.gstatic.com. Pointing it at
// our own server keeps the client off the internet; there the request simply
// ends in a 404.
_flutter.loader.load({
  config: { fontFallbackBaseUrl: '/fallback-fonts/' },
});

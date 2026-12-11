// Firefox prefs for battery life. Symlink into each profile:
//   ln -sf ~/.config/firefox/user.js ~/.mozilla/firefox/<profile>/user.js
// user.js is re-applied on every Firefox start, so about:config edits to these
// keys will not stick; change them here instead.

// Hardware video decode through VA-API (Intel iHD driver, intel-media-driver).
// Firefox blocklists X11 + Intel by default, so it has to be forced.
user_pref("media.ffmpeg.vaapi.enabled", true);
user_pref("media.hardware-video-decoding.force-enabled", true);

// Let Firefox unload background tabs under memory pressure instead of keeping
// every ChatGPT tab live. about:unloads lists candidates and unloads on demand.
user_pref("browser.tabs.unloadOnLowMemory", true);

// Block audio and video autoplay (5 = block all; Firefox's default is 1, block
// audible only). Stops pages from opening a sound stream on load, which keeps
// the sound card and CPU awake. Allow a site from the address-bar icon.
user_pref("media.autoplay.default", 5);

// No telemetry collection or upload.
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);

// Save the session to disk every 60s instead of every 15s.
user_pref("browser.sessionstore.interval", 60000);

// ---- Resource / battery (added 2026-12-12) ----

// Built-in AI features: local ML models (smart tab groups, link previews) and
// the AI chatbot sidebar. Off so Firefox doesn't download or run them.
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.linkPreview.enabled", false);
user_pref("browser.tabs.groups.smart.enabled", false);
user_pref("extensions.ml.enabled", false);

// No speculative loading: don't prefetch links, pre-resolve DNS, or open
// connections to sites you hover / start typing. Slightly slower first loads.
user_pref("network.prefetch-next", false);
user_pref("network.dns.disablePrefetch", true);
user_pref("network.dns.disablePrefetchFromHTTPS", true);
user_pref("network.predictor.enabled", false);
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("browser.urlbar.speculativeConnect.enabled", false);
user_pref("browser.places.speculativeConnect.enabled", false);

// Fewer web content processes (default 8): less RAM with many tabs.
user_pref("dom.ipc.processCount", 4);

// Cap repaint rate at 30fps (default = monitor rate). Fewer redraws during
// streaming text / animations; scrolling is visibly choppier. Delete to undo.
user_pref("layout.frame_rate", 30);

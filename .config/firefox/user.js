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

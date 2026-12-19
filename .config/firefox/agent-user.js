// Extra prefs for the "agent" Firefox profile that Claude Code / Codex drive
// (task 27). agentfox writes ~/.config/firefox/user.js + this file into the
// profile's user.js on every start, so edit these two files, not the profile.

// Extensions copied into the profile's extensions/ dir start enabled instead
// of waiting for a click on the sideload prompt.
user_pref("extensions.autoDisableScopes", 0);

// Reopen the previous tabs on start, quietly.
user_pref("browser.startup.page", 3);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.tabs.warnOnClose", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("trailhead.firstrun.didSeeAboutWelcome", true);
user_pref("datareporting.policy.firstRunURL", "");

// Stay logged in: keep cookies across restarts.
user_pref("network.cookie.lifetimePolicy", 0);
user_pref("privacy.sanitize.sanitizeOnShutdown", false);

// Software rendering. Started on hidden tag 9, the GPU (WebRender/EGL) path
// stopped presenting to the screen: titles changed but the picture stayed
// stuck when viewed (2026-12-19). The agent doesn't need the GPU.
user_pref("gfx.webrender.software", true);
user_pref("layers.acceleration.disabled", true);

// Never offer to save passwords here; log in by hand.
user_pref("signon.rememberSignons", false);

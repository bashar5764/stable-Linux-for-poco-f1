// Clean Adreno 630 (Freedreno) + Wayland mobile defaults for Firefox on Xiaomi Poco F1 (beryllium)
// Prevents GPU/DMABUF blank panes and VA-API video decoder hangs while keeping smooth touch scrolling.

// Touch & mobile viewport UX
pref("apz.allow_zooming", true);
pref("dom.w3c_touch_events.enabled", 1);
pref("widget.use-xdg-desktop-portal.file-picker", 1);
pref("browser.uidensity", 2);

// Freedreno / Adreno 630 Wayland rendering stability
pref("gfx.webrender.all", true);
pref("gfx.webrender.compositor", false);
pref("gfx.x11-egl.force-disabled", true);
pref("widget.dmabuf.force-enabled", false);
pref("media.ffmpeg.vaapi.enabled", false);
pref("media.hardware-video-decoding.force-enabled", false);
pref("layers.gpu-process.enabled", true);

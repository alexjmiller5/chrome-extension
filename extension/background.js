// MV3 service worker — event-driven, killed when idle (no long-lived state;
// persist anything that matters in chrome.storage).
chrome.runtime.onInstalled.addListener(() => {
  console.log("CHANGEME installed");
});

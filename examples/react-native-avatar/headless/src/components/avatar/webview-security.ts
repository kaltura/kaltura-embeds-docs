import { Linking } from 'react-native';
import type { ShouldStartLoadRequest } from 'react-native-webview/lib/WebViewTypes';

// The page is rendered from an HTML string with this base URL. It is the only page the WebView may show:
// the native bridge (window.ReactNativeWebView) and the microphone belong to it alone.
export const PAGE_BASE_URL = 'https://avatar.example';

function isAvatarPage(url: string) {
  return (
    url === 'about:blank' ||
    url === PAGE_BASE_URL ||
    url.startsWith(`${PAGE_BASE_URL}/`)
  );
}

// Keeps the WebView on the avatar page. Any other top-level navigation (a link in the agent's output,
// a redirect) opens in the system browser instead, so another site never gets the bridge or the microphone.
// Frames inside the page (the SDK's own) load as usual.
export function onShouldStartLoadWithRequest(request: ShouldStartLoadRequest) {
  if (request.isTopFrame === false || isAvatarPage(request.url)) {
    return true;
  }

  if (/^https?:\/\//i.test(request.url)) {
    Linking.openURL(request.url).catch(() => {});
  }

  return false;
}

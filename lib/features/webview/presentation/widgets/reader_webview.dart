import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

const readerPlatformChannel = MethodChannel('freedium/webview');

/// Start before creating the WebView so Android answers ahead of its setup.
Future<bool> readerUsesHybridComposition() async {
  if (WebViewPlatform.instance is! AndroidWebViewPlatform) return false;
  try {
    final sdk = await readerPlatformChannel
        .invokeMethod<int>('getAndroidSdkVersion')
        .timeout(const Duration(seconds: 1));
    // Native composition avoids the texture path's fast WebView scroll jank.
    // Android <10 has an extra per-frame copy cost, so retain its default.
    return sdk != null && sdk >= 29;
  } on MissingPluginException {
    // Alternate/test embeddings can retain the plugin's default mode.
  } on PlatformException catch (e) {
    debugPrint('Reader composition lookup failed: $e');
  } on TimeoutException {
    debugPrint('Reader composition lookup timed out');
  }
  return false;
}

WebViewWidget createReaderWebView(
  WebViewController controller, {
  required bool hybridComposition,
}) {
  PlatformWebViewWidgetCreationParams params =
      PlatformWebViewWidgetCreationParams(controller: controller.platform);
  if (WebViewPlatform.instance is AndroidWebViewPlatform) {
    params =
        AndroidWebViewWidgetCreationParams.fromPlatformWebViewWidgetCreationParams(
          params,
          displayWithHybridComposition: hybridComposition,
        );
  }
  return WebViewWidget.fromPlatformCreationParams(params: params);
}

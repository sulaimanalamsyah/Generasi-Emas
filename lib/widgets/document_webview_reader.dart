import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../core/constants.dart';

/// Shared Android WebView setup enabling third-party cookies, autoplay,
/// and fullscreen custom-widget support across video/document/form viewers.
void configureAndroidWebView(
  WebViewController controller, {
  required BuildContext Function() getContext,
  required bool Function() isMounted,
  bool Function()? isPageFullscreen,
}) {
  if (controller.platform is! AndroidWebViewController) return;
  final androidController = controller.platform as AndroidWebViewController;
  final cookieManager = WebViewCookieManager().platform;
  if (cookieManager is AndroidWebViewCookieManager) {
    cookieManager.setAcceptThirdPartyCookies(androidController, true);
  }
  androidController.setMediaPlaybackRequiresUserGesture(false);

  var customWidgetShown = false;
  SystemUiMode targetUiMode() =>
      (isPageFullscreen?.call() ?? false)
          ? SystemUiMode.immersiveSticky
          : SystemUiMode.edgeToEdge;

  androidController.setCustomWidgetCallbacks(
    onShowCustomWidget: (Widget widget, OnHideCustomWidgetCallback callback) {
      if (!isMounted()) return;
      customWidgetShown = true;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

      Navigator.of(getContext()).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => PopScope(
            canPop: true,
            onPopInvokedWithResult: (bool didPop, dynamic result) {
              if (didPop) {
                customWidgetShown = false;
                callback();
                SystemChrome.setEnabledSystemUIMode(targetUiMode());
              }
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(child: SizedBox.expand(child: widget)),
            ),
          ),
        ),
      ).then((_) {
        if (customWidgetShown) {
          customWidgetShown = false;
          callback();
        }
        SystemChrome.setEnabledSystemUIMode(targetUiMode());
      });
    },
    onHideCustomWidget: () {
      SystemChrome.setEnabledSystemUIMode(targetUiMode());
      if (customWidgetShown && isMounted()) {
        customWidgetShown = false;
        final nav = Navigator.of(getContext());
        if (nav.canPop()) nav.pop();
      }
    },
  );
}

/// Shared WebViewController builder for Module & Reference PDF/Flipbook readers.
WebViewController createDocumentWebViewController({
  required BuildContext Function() getContext,
  required bool Function() isMounted,
  required bool Function() isPageFullscreen,
  required VoidCallback onPageFinished,
  required ValueChanged<String> onError,
  bool allowDoi = false,
}) {
  final controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.white)
    ..setUserAgent(
      'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    )
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) => onPageFinished(),
        onWebResourceError: (error) {
          if (!isMounted()) return;
          if (error.isForMainFrame != true) return;
          if (error.description.contains('ERR_UNKNOWN_URL_SCHEME')) return;
          onError('Gagal memuat dokumen langsung: ${error.description}');
        },
        onNavigationRequest: (NavigationRequest request) {
          final uri = Uri.parse(request.url);
          if (request.url.contains('drive.google.com') ||
              request.url.contains('docs.google.com') ||
              request.url.contains('google.com') ||
              (allowDoi && request.url.contains('doi.org')) ||
              request.url.startsWith('about:') ||
              request.url.startsWith('data:') ||
              uri.scheme == 'http' ||
              uri.scheme == 'https') {
            return NavigationDecision.navigate;
          }
          launchUrl(uri, mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        },
      ),
    );

  configureAndroidWebView(
    controller,
    getContext: getContext,
    isMounted: isMounted,
    isPageFullscreen: isPageFullscreen,
  );
  return controller;
}

/// Shared PDF/Flipbook WebView viewport with loading overlay and error retry state.
class DocumentWebViewCanvas extends StatelessWidget {
  final WebViewController controller;
  final bool interactive;
  final bool isLoading;
  final String? errorMessage;
  final String loadingText;
  final VoidCallback onRetry;
  final VoidCallback onOpenExternal;

  const DocumentWebViewCanvas({
    super.key,
    required this.controller,
    required this.interactive,
    required this.isLoading,
    required this.errorMessage,
    required this.loadingText,
    required this.onRetry,
    required this.onOpenExternal,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFF334155),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: ElevatedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: OutlinedButton.icon(
                      onPressed: onOpenExternal,
                      icon: const Icon(Icons.open_in_browser_rounded, size: 16),
                      label: const Text('Buka Dokumen'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        RepaintBoundary(
          child: WebViewWidget(
            controller: controller,
            gestureRecognizers: interactive
                ? {
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  }
                : const <Factory<OneSequenceGestureRecognizer>>{},
          ),
        ),
        if (isLoading)
          Container(
            color: Colors.white.withValues(alpha: 0.9),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(kPrimary),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    loadingText,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Shared metadata pill badge used across Module and Reference detail pages.
class DocumentInfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const DocumentInfoBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

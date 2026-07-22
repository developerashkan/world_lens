import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class EarthGlobeWebView extends StatefulWidget {
  final Function(String)? onMarkerClick;
  final VoidCallback? onPageLoaded;

  const EarthGlobeWebView({
    super.key,
    this.onMarkerClick,
    this.onPageLoaded,
  });

  @override
  State<EarthGlobeWebView> createState() => EarthGlobeWebViewState();
}

class EarthGlobeWebViewState extends State<EarthGlobeWebView> {
  late final WebViewController _controller;
  bool _isPageLoaded = false;
  List<Map<String, dynamic>>? _pendingMarkers;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            debugPrint('WEBVIEW: Page finished loading: $url');
            if (mounted) {
              setState(() {
                _isPageLoaded = true;
              });
              widget.onPageLoaded?.call();
              if (_pendingMarkers != null) {
                debugPrint('WEBVIEW: Delivering ${_pendingMarkers!.length} pending markers');
                addMarkers(_pendingMarkers!);
                _pendingMarkers = null;
              }
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WEBVIEW_ERROR: ${error.description}');
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('WEBVIEW_LOG: ${message.message}');
          try {
            final data = jsonDecode(message.message);
            if (data['type'] == 'markerClick') {
              widget.onMarkerClick?.call(data['id'].toString());
            }
          } catch (e) {
            // Ignore non-json messages (logs)
          }
        },
      )
      ..loadFlutterAsset('assets/globe/index.html');
  }

  void addMarkers(List<Map<String, dynamic>> markers) {
    debugPrint('WEBVIEW: Attempting to add ${markers.length} markers');
    if (!_isPageLoaded) {
      debugPrint('WEBVIEW: Page not ready, buffering markers');
      _pendingMarkers = markers;
      return;
    }
    
    try {
      final markersJson = jsonEncode(markers);
      final base64Json = base64Encode(utf8.encode(markersJson));
      
      _controller.runJavaScript('if (window.addMarkers) { window.addMarkers("$base64Json", true); } else { console.error("addMarkers not found on window"); }');
    } catch (e) {
      debugPrint('WEBVIEW_ERROR: Failed to process markers: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}

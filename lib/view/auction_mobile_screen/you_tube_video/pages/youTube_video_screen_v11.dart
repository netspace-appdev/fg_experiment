import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../controller/auction_controller/auction_video_controller_v1.dart';
import '../../../../controllers/youtube_failsafe_controller.dart';

class YouTubeVideoScreenV1 extends StatelessWidget {
  final String videoId;
  final void Function(bool) onFullScreen;
  final void Function(dynamic) onController;

  // Cache WebView controllers per videoId to prevent recreation
  static final Map<String, WebViewController> _webCache = {};

  const YouTubeVideoScreenV1({
    Key? key,
    required this.videoId,
    required this.onFullScreen,
    required this.onController,
  }) : super(key: key);

  WebViewController _getOrCreateWebController(String vid, YouTubeFailSafeController failSafeController) {
    final cached = _webCache[vid];
    if (cached != null && !failSafeController.hasError.value) return cached;
    
    final web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000))
      ..enableZoom(true)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 11; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.6099.199 Mobile Safari/537.36')
      ..setOnConsoleMessage((JavaScriptConsoleMessage message) {
        debugPrint('YouTube Console [${message.level.name}]: ${message.message}');
      })
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            debugPrint('YouTube Page Started: $url');
            failSafeController.setLoading(true);
            failSafeController.clearError();
          },
          onPageFinished: (String url) {
            debugPrint('YouTube Page Finished: $url');
            failSafeController.setLoading(false);
          },
           onNavigationRequest: (NavigationRequest request) {
             debugPrint('Navigation Request: ${request.url}');
             // Allow all YouTube and Google domains needed for video playback
             if (request.url.contains('youtube.com') || 
                 request.url.contains('youtube-nocookie.com') ||
                 request.url.contains('googlevideo.com') ||
                 request.url.contains('ytimg.com') ||
                 request.url.contains('ggpht.com') ||
                 request.url.contains('gstatic.com') ||
                 request.url.contains('google.com')) {
               return NavigationDecision.navigate;
             }
             // Allow data URIs and about:blank
             if (request.url.startsWith('data:') || request.url.startsWith('about:')) {
               return NavigationDecision.navigate;
             }
             // Block other navigation
             debugPrint('Blocking navigation to: ${request.url}');
             return NavigationDecision.prevent;
           },
          onWebResourceError: (WebResourceError error) {
            debugPrint('YouTube Video Error: ${error.description} | Type: ${error.errorType}');
            
            // Only show error for main frame errors, ignore subresource errors
            if (error.isForMainFrame == true) {
              if (error.errorType == WebResourceErrorType.hostLookup ||
                  error.errorType == WebResourceErrorType.connect ||
                  error.errorType == WebResourceErrorType.timeout) {
                failSafeController.setError('Network error. Please check your connection.');
                failSafeController.isOffline.value = true;
              } else {
                failSafeController.setError('Failed to load video. Please try again.');
              }
            }
          },
          onHttpError: (HttpResponseError error) {
            debugPrint('YouTube HTTP Error: ${error.response?.statusCode}');
            if (error.response?.statusCode == 404) {
              failSafeController.setError('Video not found. Please check the video ID.');
            } else {
              failSafeController.setError('Video unavailable. Please try again later.');
            }
          },
         ),
       );
    
    // Load YouTube embed URL directly without HTML wrapper
    // This avoids Error 153 configuration issues
    final embedUrl = 'https://www.youtube-nocookie.com/embed/$vid?autoplay=0&playsinline=1&controls=1&rel=0&modestbranding=1&iv_load_policy=3&origin=https://www.youtube.com';
    debugPrint('Loading YouTube embed URL: $embedUrl');
    web.loadRequest(Uri.parse(embedUrl));
    
    _webCache[vid] = web;
    return web;
  }

   String getEmbedUrl(String vid, {required bool autoplay}) {
     final auto = autoplay ? '1' : '0';
     return 'https://www.youtube-nocookie.com/embed/$vid?autoplay=$auto&playsinline=1&controls=1&rel=0&modestbranding=1&iv_load_policy=3&origin=https://www.youtube.com';
   }

  AuctionVideoControllerV1 _getVideoController() {
    try {
      return Get.find<AuctionVideoControllerV1>();
    } catch (_) {
      return Get.put(AuctionVideoControllerV1());
    }
  }

  static void clearCached(String vid) {
    _webCache.remove(vid);
  }

  Widget _buildErrorPlaceholder(YouTubeFailSafeController failSafeController) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(() => Icon(
              failSafeController.isOffline.value ? Icons.wifi_off : Icons.error_outline,
              color: Colors.white70,
              size: 40,
            )),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(() => Text(
                failSafeController.errorMessage.value.isNotEmpty 
                    ? failSafeController.errorMessage.value 
                    : 'Unable to load video',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                final hasInternet = await failSafeController.verifyInternetConnection();
                if (hasInternet) {
                  _webCache.remove(videoId);
                  failSafeController.retryLoadVideo();
                } else {
                  Get.snackbar(
                    'No Internet',
                    'Please check your connection',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red.withOpacity(0.8),
                    colorText: Colors.white,
                    duration: const Duration(seconds: 2),
                  );
                }
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: const Size(0, 32),
              ),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () async {
                try {
                  final uri = Uri.parse('https://www.youtube.com/watch?v=$videoId');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (e) {
                  Get.snackbar(
                    'Error',
                    'Failed to open YouTube',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new, size: 14),
              label: const Text('Open in YouTube', style: TextStyle(fontSize: 11)),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                minimumSize: const Size(0, 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      color: Colors.black87,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: Colors.white70,
                strokeWidth: 2,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Loading video...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get or create fail-safe controller
    final failSafeController = Get.put(
      YouTubeFailSafeController(),
      tag: videoId,
    );

    return Obx(() {
      // Show error placeholder if there's an error
      if (failSafeController.hasError.value) {
        return _buildErrorPlaceholder(failSafeController);
      }

      final webController = _getOrCreateWebController(videoId, failSafeController);
      final videoController = _getVideoController();
      // expose controller upwards for optional external control
      onController(webController);

      return Stack(
        children: [
          // Ensure the webview respects the rounded parent by making its background black and letting parent clip
          Positioned.fill(
            child: WebViewWidget(controller: webController),
          ),
          
          // Loading indicator
          if (failSafeController.isLoading.value)
            Positioned.fill(
              child: _buildLoadingPlaceholder(),
            ),

          // Bottom left: Open in YouTube button
          if (!failSafeController.isLoading.value && !failSafeController.hasError.value)
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  tooltip: 'Open in YouTube',
                  icon: const Icon(Icons.open_in_new, color: Colors.white, size: 20),
                  onPressed: () async {
                    try {
                      final uri = Uri.parse('https://www.youtube.com/watch?v=$videoId');
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    } catch (e) {
                      Get.snackbar(
                        'Error',
                        'Failed to open YouTube app',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                ),
              ),
            ),

          // Top right: Fullscreen button
          if (!failSafeController.isLoading.value && !failSafeController.hasError.value)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: const Icon(Icons.fullscreen, color: Colors.white, size: 24),
                  onPressed: () async {
                    final hasInternet = await failSafeController.verifyInternetConnection();
                    if (hasInternet) {
                      await _openFullscreen(context, videoController);
                    } else {
                      Get.snackbar(
                        'No Internet',
                        'Internet connection required for fullscreen mode',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red.withOpacity(0.8),
                        colorText: Colors.white,
                      );
                    }
                  },
                ),
              ),
            ),
          
          // Network status indicator (top left)
          if (failSafeController.isOffline.value && !failSafeController.hasError.value)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Offline',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  Future<void> _openFullscreen(BuildContext context, AuctionVideoControllerV1 videoController) async {
    // Enter immersive landscape and open dedicated fullscreen route focused on the video
    videoController.toggleFullScreen(true);
    onFullScreen(true);

    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        barrierColor: Colors.black,
        pageBuilder: (ctx, a1, a2) {
          final controller = WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..setBackgroundColor(const Color(0xFF000000))
            ..setUserAgent('Mozilla/5.0 (Linux; Android 11; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.6099.199 Mobile Safari/537.36')
            ..loadRequest(Uri.parse(getEmbedUrl(videoId, autoplay: true)));
          return Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                Positioned.fill(child: WebViewWidget(controller: controller)),
                Positioned(
                  top: 12,
                  left: 12,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
              ],
            ),
          );
        },
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ),
    );

    // Restore portrait and normal UI
    videoController.toggleFullScreen(false);
    onFullScreen(false);
  }
}

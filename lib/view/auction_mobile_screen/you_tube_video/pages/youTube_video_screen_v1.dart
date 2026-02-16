import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../controller/auction_controller/auction_video_controller_v1.dart';

class YouTubeVideoScreenV1 extends StatefulWidget {
  final String videoId;
  final void Function(bool) onFullScreen;
  final void Function(dynamic) onController;

  const YouTubeVideoScreenV1({
    Key? key,
    required this.videoId,
    required this.onFullScreen,
    required this.onController,
  }) : super(key: key);

  @override
  State<YouTubeVideoScreenV1> createState() => _YouTubeVideoScreenV1State();
}

class _YouTubeVideoScreenV1State extends State<YouTubeVideoScreenV1> {
  WebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;
  bool _pageHasStartedLoading = false; // Track if WebView has started loading the page

  @override
  void initState() {
    super.initState();
    print("🎬 YouTube Video Screen V1 - Starting (direct load mode)");
    // Initialize WebView and load video immediately
    _initializeWebView();
    // Load video URL immediately
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _loadVideoUrl();
      }
    });
  }
  
  Future<void> _loadVideoUrl() async {
    if (_webViewController == null) {
      print("❌ WebView controller not initialized!");
      return;
    }
    
    print("🌐 Loading video URL...");
    
    // Small delay to ensure state is properly updated before loading
    await Future.delayed(const Duration(milliseconds: 100));
    
    if (mounted && _webViewController != null) {
      _webViewController!.loadRequest(
        Uri.parse('https://m.youtube.com/watch?v=${widget.videoId}'),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Linux; Android 11; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
        },
      );
      print("✅ Load request sent to WebView");
    }
  }

  void _injectHideUIScript() {
    if (_webViewController == null) {
      print('⚠️ Cannot inject UI script - controller is null');
      return;
    }
    print('🎬 Starting UI injection script...');
    _webViewController!.runJavaScript('''
      (function hideYouTubeUI() {
        console.log('🎬 hideYouTubeUI function started');
        // Remove ALL padding and margins from EVERYTHING
        var style = document.createElement('style');
        // Use textContent instead of innerHTML to bypass Trusted Types
        style.textContent = `
          * { 
            margin: 0 !important; 
            padding: 0 !important; 
            box-sizing: border-box !important;
          }
          html, body { 
            width: 100vw !important; 
            height: 100vh !important; 
            overflow: hidden !important; 
            background: #000 !important;
            position: fixed !important;
            top: 0 !important;
            left: 0 !important;
          }
          #player-container-inner,
          #player-container,
          #player,
          .player-container,
          ytm-watch,
          ytm-app,
          #player-theater-container,
          .player-wrapper {
            position: fixed !important;
            top: 0 !important;
            left: 0 !important;
            width: 100vw !important;
            height: 100vh !important;
            margin: 0 !important;
            padding: 0 !important;
            z-index: 9999 !important;
            background: #000 !important;
          }
          .html5-video-player {
            position: absolute !important;
            width: 100% !important;
            height: 100% !important;
            top: 0 !important;
            left: 0 !important;
          }
          video {
            width: 100% !important;
            height: 100% !important;
            object-fit: contain !important;
          }
          /* FORCE HIDE everything that's not the player */
          #below-the-fold,
          #watch-below-the-player,
          ytm-single-column-watch-next-results-renderer > *:not(#player),
          #secondary,
          #below,
          #related,
          #contents > *:not(#player) {
            display: none !important;
            visibility: hidden !important;
            height: 0 !important;
            overflow: hidden !important;
          }
          /* Video player controls */
          .ytp-chrome-bottom,
          .ytp-chrome-controls,
          .ytp-volume-panel,
          .ytp-button,
          .ytp-progress-bar-container,
          .ytp-time-display,
          .ytp-play-button,
          .ytp-mute-button,
          .ytp-volume-slider,
          .ytp-settings-button,
          .ytp-fullscreen-button,
          .ytp-chrome-top,
          .ytp-gradient-top,
          .ytp-gradient-bottom,
          .player-controls-top,
          .player-controls-bottom,
          .player-controls,
          .controls {
            pointer-events: auto !important;
          }
        `;
        document.head.appendChild(style);
        console.log('✅ CSS injected successfully (using textContent)');
        
        // Hide ALL YouTube UI elements (comments, related, etc)
        var elementsToHide = document.querySelectorAll(`
          ytm-mobile-topbar-renderer,
          .mobile-topbar-header,
          ytm-topbar-menu-button-renderer,
          ytm-topbar-logo-renderer,
          ytm-search-box-legacy-renderer,
          ytm-slim-video-metadata-section-renderer,
          ytm-comments-section-renderer,
          ytm-engagement-panel-section-list-renderer,
          ytm-pivot-bar-renderer,
          ytm-item-section-renderer,
          ytm-watch-metadata-app-promo-renderer,
          #comments,
          #related,
          #below,
          #engagement-panel,
          c3-engagement-panel,
          .watch-below-the-player,
          [aria-label*="Open in app"],
          button[aria-label*="YouTube"],
          button[aria-label*="Comments"]
        `);
        
        elementsToHide.forEach(function(el) {
          el.style.display = 'none';
          el.remove();  // Remove from DOM completely
        });
        
        // Force player to fullscreen
        var player = document.querySelector('#player');
        if (player) {
          player.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;z-index:9999!important;';
        }
        
        // Remove all wrappers' padding and force fullscreen
        var containers = document.querySelectorAll('ytm-watch, ytm-single-column-watch-next-results-renderer, #content, #page-manager');
        containers.forEach(function(el) {
          el.style.cssText = 'margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;position:fixed!important;top:0!important;left:0!important;';
        });
        
        // AGGRESSIVELY hide everything that's not the player
        var allElements = document.querySelectorAll('body > *:not(style):not(script)');
        allElements.forEach(function(el) {
          var hasPlayer = el.querySelector('#player') || el.id === 'player';
          if (!hasPlayer) {
            el.style.display = 'none';
            el.remove();
          }
        });
        
        // Find player and force it to cover everything
        var playerElement = document.querySelector('#player');
        if (playerElement) {
          // Remove all siblings
          if (playerElement.parentElement) {
            var siblings = Array.from(playerElement.parentElement.children);
            siblings.forEach(function(sibling) {
              if (sibling !== playerElement && sibling.id !== 'player') {
                sibling.style.display = 'none';
                sibling.remove();
              }
            });
          }
          
          // Force player to body level
          playerElement.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;z-index:999999!important;background:#000!important;';
        }
        
        // Lock scroll position to top
        window.scrollTo(0, 0);
        document.documentElement.scrollTop = 0;
        document.body.scrollTop = 0;
        
        // Make video clickable to ensure unmuted
        var video = document.querySelector('video');
        if (video) {
          // Ensure unmuted when video starts playing
          video.addEventListener('play', function() {
            video.muted = false;
            video.volume = 1.0;
            console.log('🔊 Video play event - unmuted');
          });
          
          // Monitor volumechange event
          video.addEventListener('volumechange', function() {
            console.log('🔊 Volume changed - muted:', video.muted, 'volume:', video.volume);
          });
        }
        
        console.log('✅ YouTube UI cleaned - Comments removed');
      })();
    ''');
    
    // Re-inject after delay to catch lazy-loaded elements
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && _webViewController != null) {
        print('🔄 Re-injecting cleanup script (1 second delay)...');
        _webViewController!.runJavaScript('''
          (function reapplyCleanup() {
            console.log('🔄 reapplyCleanup function started');
            // Lock scroll to top (prevent any scrolling down)
            window.scrollTo(0, 0);
            document.documentElement.scrollTop = 0;
            document.body.scrollTop = 0;
            
            // Force body/html to stay fixed
            document.documentElement.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;';
            document.body.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;';
            
            // Force remove padding from all containers
            var allContainers = document.querySelectorAll('*');
            allContainers.forEach(function(el) {
              var computed = window.getComputedStyle(el);
              if (computed.paddingLeft !== '0px' || computed.paddingRight !== '0px') {
                el.style.padding = '0 !important';
              }
            });
            
            // Ensure video stays unmuted
            var video = document.querySelector('video');
            if (video) {
              video.muted = false;
              video.volume = 1.0;
            }
            
            // Re-hide YouTube UI (including comments)
            var elementsToHide = document.querySelectorAll(`
              ytm-mobile-topbar-renderer, 
              ytm-slim-video-metadata-section-renderer, 
              ytm-pivot-bar-renderer, 
              ytm-comments-section-renderer,
              ytm-engagement-panel-section-list-renderer,
              #comments,
              #below,
              .watch-below-the-player,
              [aria-label*="Open in app"],
              button[aria-label*="Comments"]
            `);
            elementsToHide.forEach(function(el) {
              el.style.display = 'none';
              el.remove();
            });
            
            // Ensure player is fullscreen
            var player = document.querySelector('#player');
            if (player) {
              player.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;margin:0!important;padding:0!important;z-index:9999!important;';
            }
            
            // Force video to fill and unmute
            var video = document.querySelector('video');
            if (video) {
              video.style.cssText = 'width:100%!important;height:100%!important;object-fit:contain!important;';
              // Ensure video stays unmuted
              video.muted = false;
              video.volume = 1.0;
            }
            
            console.log('✅ Controls protected, padding removed, video unmuted (delayed)');
          })();
        ''');
      }
    });
    
    // Additional check after 2 seconds for controls
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted && _webViewController != null) {
        print('🎮 Final check (2 second delay)...');
        _webViewController!.runJavaScript('''
          console.log('🎮 Final check started');
          
          // Force scroll to top again
          window.scrollTo(0, 0);
          document.documentElement.scrollTop = 0;
          document.body.scrollTop = 0;
          
          // Ensure player is still fullscreen
          var player = document.querySelector('#player');
          if (player) {
            player.style.cssText = 'position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;z-index:999999!important;background:#000!important;';
          }
          
          // Ensure video is playing with sound
          var video = document.querySelector('video');
          if (video) {
            // Always ensure video is unmuted
            video.muted = false;
            video.volume = 1.0;
            
            if (video.paused) {
              video.play().catch(function(e) { 
                console.log('Video needs user interaction to play'); 
              });
            }
            video.style.cssText = 'width:100%!important;height:100%!important;object-fit:contain!important;';
            console.log('🔊 Video unmuted in final check');
          }
          
          console.log('✅ Final check - Player fullscreen, scroll locked');
        ''');
      }
    });
  }

  void _initializeWebView() {
    print("🌐 Initializing WebView...");
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..enableZoom(false)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 11; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            print('📺 Page started loading: $url');
            setState(() {
              _pageHasStartedLoading = true; // Mark that page has started loading
              _isLoading = true;
              _hasError = false;
            });
            print("🔄 State during page start: _pageHasStartedLoading=$_pageHasStartedLoading, _isLoading=$_isLoading");
          },
          onPageFinished: (String url) {
            print('✅ Page finished loading: $url');
            print('🔧 Injecting JavaScript to hide UI and lock scroll...');
            
            // Inject scripts immediately (don't wait)
            if (mounted && _webViewController != null) {
              // Disable scrolling completely and lock to top
              _webViewController!.runJavaScript('''
                  // Scroll to top FIRST
                  window.scrollTo(0, 0);
                  document.documentElement.scrollTop = 0;
                  document.body.scrollTop = 0;
                  
                  // Prevent all scrolling
                  document.documentElement.style.cssText = 'overflow:hidden!important;position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;';
                  document.body.style.cssText = 'overflow:hidden!important;position:fixed!important;top:0!important;left:0!important;width:100vw!important;height:100vh!important;background:#000!important;';
                  
                  // Block all scroll events
                  document.addEventListener('touchmove', function(e) {
                    if (!e.target.closest('.ytp-chrome-bottom')) {
                      e.preventDefault();
                    }
                  }, { passive: false });
                  
                  document.addEventListener('wheel', function(e) {
                    e.preventDefault();
                  }, { passive: false });
                  
                  // Block scroll completely
                  window.addEventListener('scroll', function() {
                    window.scrollTo(0, 0);
                  }, { passive: false });
                  
                  // Auto-play the video with sound
                  var video = document.querySelector('video');
                  if (video) {
                    // Unmute the video first
                    video.muted = false;
                    video.volume = 1.0; // Set volume to maximum
                    console.log('🔊 Video unmuted, volume set to 1.0');
                    
                    video.play().catch(function(e) { 
                      console.log('Autoplay blocked, user interaction needed'); 
                    });
                    // Force show controls
                    video.setAttribute('controls', 'controls');
                    video.controls = true;
                  }
                  
                  console.log('✅ Scroll locked to top');
                ''');
              
              print('🎨 Injecting UI hiding script...');
              // Hide YouTube mobile UI elements
              _injectHideUIScript();
              print('✅ All scripts injected!');
            }
            
            setState(() {
              _isLoading = false;
            });
            print("✅ Loading finished. State: _isLoading=$_isLoading, _pageHasStartedLoading=$_pageHasStartedLoading");
          },
          onWebResourceError: (WebResourceError error) {
            print('❌ WebResource Error: ${error.description} (isForMainFrame: ${error.isForMainFrame})');
            // Show error UI only for main frame errors
            if (error.isForMainFrame == true) {
              setState(() {
                _hasError = true;
                _isLoading = false;
              });
              print("⚠️ Error state set - showing fallback");
            } else {
              print("⚠️ Error ignored (not main frame)");
            }
          },
        ),
      )
      ..setOnConsoleMessage((JavaScriptConsoleMessage message) {
        print('🎬 YouTube Console: ${message.message}');
      });
      // Don't load URL yet - wait for user to tap play button

    print("✅ WebView controller initialized and ready");
    // Expose controller
    widget.onController(_webViewController!);
  }

  String _getThumbnailUrl(String videoId) {
    // Try high quality first, fallback to medium quality
    return 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
  }

  Future<void> _openYouTube() async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=${widget.videoId}');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error launching YouTube: $e');
      Get.snackbar(
        'Error',
        'Could not open YouTube app',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print("🏗️ Building widget - _pageHasStartedLoading=$_pageHasStartedLoading, _isLoading=$_isLoading, _hasError=$_hasError");
    
    // If error, show fallback UI
    if (_hasError) {
      final thumbnailUrl = _getThumbnailUrl(widget.videoId);
      print('❌ Error state - showing fallback thumbnail');
      
      return GestureDetector(
        onTap: _openYouTube,
        child: Container(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Video Thumbnail
              CachedNetworkImage(
                imageUrl: thumbnailUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey[900],
                  child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
                        CircularProgressIndicator(color: Colors.red),
                        SizedBox(height: 16),
                        Text(
                          'Loading thumbnail...',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                errorWidget: (context, url, error) {
                  print('❌ Thumbnail failed to load: $error');
                  return Container(
                    color: Colors.grey[900],
                    child: const Center(
                      child: Icon(Icons.video_library, size: 80, color: Colors.white54),
                    ),
                  );
                },
              ),
              
              // Dark overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.5),
          ],
        ),
      ),
              ),
              
              // Play button
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.play_arrow, size: 50, color: Colors.white),
                ),
              ),
              
              // YouTube logo (top right)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'YouTube',
              style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }

    // If error after video started, just show WebView with error overlay
    // (Don't show thumbnail again)

    // Show WebView with loading indicator (only if controller is initialized)
    if (_webViewController == null) {
    return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Stack(
      children: [
        // Only show WebView AFTER page has started loading
        if (_pageHasStartedLoading)
          WebViewWidget(controller: _webViewController!)
        else
          // Show black background while waiting for page to start
          Container(color: Colors.black),
        
        // Loading indicator - completely covers WebView
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black, // Solid black, not transparent
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
                    CircularProgressIndicator(color: Colors.red),
                    SizedBox(height: 16),
            Text(
              'Loading video...',
              style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
            ),
          ),
        
        // Open in YouTube button (bottom left)
        if (!_isLoading && !_hasError)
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
                onPressed: _openYouTube,
                ),
              ),
            ),
        ],
      );
  }

  @override
  void dispose() {
    print("🗑️ Disposing YouTube Player V1");
    super.dispose();
  }
}

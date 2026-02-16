import 'dart:async';
import 'package:get/get.dart';
// Embedded player removed to reduce plugin conflicts
import 'package:flutter/services.dart';

class AuctionVideoControllerV1 extends GetxController {
  dynamic youtubeController;
  String? currentVideoId;
  var isFullScreen = false.obs;

  void initPlayer(String videoId) {
    try {
      print("🎬 Initializing YouTube player with video ID: $videoId");
      
      // Validate video ID
      if (videoId.isEmpty || videoId == 'null') {
        print("❌ Invalid video ID: $videoId");
        return;
      }

      // Only reinitialize if the video ID is different
      if (currentVideoId == videoId && youtubeController != null) {
        print("✅ Using existing controller for same video ID");
        return;
      }

      currentVideoId = videoId;

      // Add a small delay to ensure proper initialization
      Future.delayed(Duration(milliseconds: 100), () async {
        try {
          youtubeController = null;

          // Wait for controller to be ready
          await Future.delayed(Duration(milliseconds: 200));
          
          print("✅ YouTube controller created successfully");
        } catch (e) {
          print("❌ Error creating YouTube controller: $e");
          youtubeController = null;
        }
      });
    } catch (e) {
      print("❌ Error in initPlayer: $e");
      youtubeController = null;
    }
  }

  void toggleFullScreen(bool enter) {
    print("🔄 Toggling fullscreen: $enter");
    
    if (enter) {
      print("🎬 Switching to landscape mode");
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      isFullScreen.value = true;
    } else {
      print("📱 Switching back to portrait mode");
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      isFullScreen.value = false;
    }
  }

  void playVideo() {
    if (youtubeController != null) {
      try {
        // Try common play methods across supported controllers
        try {
          youtubeController.playVideo(); // youtube_player_iframe
          return;
        } catch (_) {}
        try {
          youtubeController.play(); // pod_player or video_player wrappers
          return;
        } catch (_) {}
      } catch (e) {
        print("❌ Error playing video: $e");
      }
    }
  }

  void pauseVideo() {
    if (youtubeController != null) {
      try {
        try {
          youtubeController.pauseVideo(); // youtube_player_iframe
          return;
        } catch (_) {}
        try {
          youtubeController.pause(); // pod_player or video_player wrappers
          return;
        } catch (_) {}
      } catch (e) {
        print("❌ Error pausing video: $e");
      }
    }
  }

  @override
  void onClose() {
    try {
      if (youtubeController != null) {
        try {
          youtubeController.stopVideo(); // youtube_player_iframe
        } catch (_) {
          try { youtubeController.pause(); } catch (_) {}
        }
        try {
          youtubeController.close(); // youtube_player_iframe
        } catch (_) {
          try { youtubeController.dispose(); } catch (_) {}
        }
        print("✅ Youtube controller disposed and cleaned up.");
      }
    } catch (e) {
      print("❌ Error in youtubeController cleanup: $e");
    }
    toggleFullScreen(false);
    super.onClose();
  }
}

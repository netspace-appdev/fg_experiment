
import 'dart:async';

import 'package:get/get.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:flutter/services.dart';

/*
class AuctionVideoController extends GetxController {
  late YoutubePlayerController youtubeController;
  var isFullScreen = false.obs;

  void initPlayer(String videoId) {
    youtubeController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        mute: false,
        showFullscreenButton: false,
        loop: false,


      ),
    );
  }

  void toggleFullScreen(bool enter) {
    if (enter) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      isFullScreen.value = true;
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      isFullScreen.value = false;
    }
  }

  void playVideo() {
    youtubeController.playVideo();
  }
  void onPause() {
    youtubeController.pauseVideo();

  }
  @override
  void onClose() {
    youtubeController.close();

    toggleFullScreen(false); // Reset on exit
    super.onClose();
  }

*/
/*  @override
  void onClose() {
    try {
      youtubeController.pauseVideo();
      youtubeController.stopVideo();
      youtubeController.close();

      print("🎯 Youtube controller fully disposed in onClose");
    } catch (e) {
      print("❌ Error disposing youtubeController: $e");
    }

    toggleFullScreen(false); // Reset orientation
    super.onClose();
  }*//*


}
*/



///pan 2


class AuctionVideoController extends GetxController {
  late YoutubePlayerController youtubeController;
  String? currentVideoId;

  var isFullScreen = false.obs;

  void initPlayer(String videoId) {
    // Only reinitialize if the video ID is different
    if (currentVideoId == videoId ) {
      return;
    }

    currentVideoId = videoId;

    youtubeController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        mute: false,
        showFullscreenButton: true, // Enable built-in fullscreen button

        loop: false,
        playsInline: true,
      ),
    );

    // Set up fullscreen listener to handle orientation changes
    youtubeController.setFullScreenListener((isFullScreen) {
      print("🎬 YouTube fullscreen state changed: $isFullScreen");
      toggleFullScreen(isFullScreen);
    });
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
    youtubeController.playVideo();
  }

  @override
  void onClose() {
    try {
      youtubeController.pauseVideo();
      youtubeController.stopVideo();
      youtubeController.close(); // This is sufficient
      print("✅ Youtube controller closed and cleaned up.");
    } catch (e) {
      print("❌ Error in youtubeController cleanup: $e");
    }
    toggleFullScreen(false);
    super.onClose();
  }
}

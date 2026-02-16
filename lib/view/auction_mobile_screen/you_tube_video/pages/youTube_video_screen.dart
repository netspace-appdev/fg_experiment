import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shaerylproject/utils/theme_data/color_util.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:flutter/services.dart';

import '../../../../controller/auction_controller/auction_video_controller.dart';

const List<String> _videoIds = [
  // 'LISyrMiSG60',
  // 'KETr8j8KXlY',
  // 'jXCkMArzhrY',
  'dQw4w9WgXcQ', // Rick Roll - always available
  'jNQXAC9IVRw', // Me at the zoo - First YouTube video
  'kJQP7kiw5Fk', // Luis Fonsi - Despacito
];
/*
class YouTubeVideoScreen extends StatefulWidget {
  const YouTubeVideoScreen({super.key, this.videoId, required this.onFullScreen, required this.onController});

  final String? videoId;
  final Function(bool) onFullScreen;
  final Function(YoutubePlayerController) onController;

  @override
  State<YouTubeVideoScreen> createState() => _YouTubeVideoScreenState();
}

class _YouTubeVideoScreenState extends State<YouTubeVideoScreen> {
  late YoutubePlayerController _controller;



  @override
  void initState() {
    print("video screen");
    super.initState();

    // Ensure the default orientation is portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId ?? _videoIds.first,
      autoPlay: false,

      params: const YoutubePlayerParams(
        showControls: true,
        mute: false,
        showFullscreenButton: true,
        loop: false,

        ///pan
        playsInline: true,
      ),
    );

    _controller.setFullScreenListener((isFullScreen) {
      print("isFullScreen===>${isFullScreen}");
      if (isFullScreen) {
        // Switch to landscape when entering fullscreen
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        print("🎬 Entered fullscreen - switched to landscape");
      } else {
        print("📱 Exiting fullscreen - switching back to portrait");
        // Switch back to portrait when exiting fullscreen
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,

        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }

      widget.onFullScreen(isFullScreen);
      log('${isFullScreen ? 'Entered' : 'Exited'} Fullscreen.');
    });





    widget.onController(_controller);

    if (widget.videoId != null) {
      // _controller.loadVideoById(videoId: widget.videoId!);
      _controller.cueVideoById(videoId: widget.videoId!);
    } else {
      // _controller.loadPlaylist(
      //   list: _videoIds,
      //   listType: ListType.playlist,
      //   startSeconds: 0,
      // );
      _controller.cuePlaylist(
        list: _videoIds,
        listType: ListType.playlist,
        startSeconds: 0,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ModalRoute.of(context)?.addScopedWillPopCallback(_onWillPop);
    });
  }

  Future<bool> _onWillPop() async {
    // Ensure video is stopped when navigating away
    _controller.stopVideo();
    return true; // Allow navigation
  }

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
  //     // Pause the video when app is not active
  //     _controller.pauseVideo();
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    ///old
    return YoutubePlayerScaffold(

      backgroundColor: black131313,
      aspectRatio: 16 / 9,
      controller: _controller,
      builder: (context, player) {
        return player;
      },
    );


  }

  @override
  void dispose() {
    // Cleanup controller and remove pop callback
    ModalRoute.of(context)?.removeScopedWillPopCallback(_onWillPop);
    _controller.stopVideo();

    // Reset orientation to default (portrait)
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }
}*/

/// todo : new code
// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:shaerylproject/utils/theme_data/color_util.dart';
// import 'package:youtube_player_iframe/youtube_player_iframe.dart';
// import 'package:flutter/services.dart';
//
// const List<String> _videoIds = [
//   'LISyrMiSG60',
//   'KETr8j8KXlY',
//   'jXCkMArzhrY',
// ];
//
// class YouTubeVideoScreen extends StatefulWidget {
//   const YouTubeVideoScreen({
//     super.key,
//     this.videoId,
//     required this.onFullScreen,
//     required this.onController,
//   });
//
//   final String? videoId;
//   final Function(bool) onFullScreen;
//   final Function(YoutubePlayerController) onController;
//
//   @override
//   State<YouTubeVideoScreen> createState() => _YouTubeVideoScreenState();
// }
//
// class _YouTubeVideoScreenState extends State<YouTubeVideoScreen> {
//   late YoutubePlayerController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = YoutubePlayerController.fromVideoId(
//       videoId: widget.videoId ?? _videoIds.first,
//       autoPlay: false,
//       params: const YoutubePlayerParams(
//         showControls: true,
//         mute: false,
//         showFullscreenButton: true,
//         loop: false,
//       ),
//     );
//
//     _controller.setFullScreenListener((isFullScreen) {
//       if (isFullScreen) {
//         SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//         SystemChrome.setPreferredOrientations([
//           DeviceOrientation.landscapeLeft,
//           DeviceOrientation.landscapeRight,
//         ]);
//       } else {
//         SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//         SystemChrome.setPreferredOrientations([
//           DeviceOrientation.portraitUp,
//           DeviceOrientation.portraitDown,
//         ]);
//       }
//
//       widget.onController(_controller);
//       widget.onFullScreen(isFullScreen);
//       log('${isFullScreen ? 'Entered' : 'Exited'} Fullscreen.');
//     });
//
//     if (widget.videoId != null) {
//       _controller.loadVideoById(videoId: widget.videoId!);
//     } else {
//       _controller.loadPlaylist(
//         list: _videoIds,
//         listType: ListType.playlist,
//         startSeconds: 0,
//       );
//     }
//   }
//
//   void stopVideo() {
//     _controller.stopVideo();
//     log('Video stopped.');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return YoutubePlayerScaffold(
//       backgroundColor: black131313,
//       controller: _controller,
//       builder: (context, player) {
//         return player;
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller.stopVideo();
//     _controller.close();
//     super.dispose();
//   }
// }

///Pan Experiment working
/*class YouTubeVideoScreen extends StatelessWidget {
  final String videoId;
  final void Function(bool) onFullScreen;
  final void Function(YoutubePlayerController) onController;

  YouTubeVideoScreen({
    required this.videoId,
    required this.onFullScreen,
    required this.onController,
  });

  final AuctionVideoController _videoController = Get.put(AuctionVideoController());

  @override
  Widget build(BuildContext context) {
    _videoController.initPlayer(videoId);
    onController(_videoController.youtubeController);


    return GestureDetector(
      onTap: _videoController.playVideo,
      child: Stack(
        children: [
          /// 🔥 Force player to use all available space
           SizedBox.expand(
            child: YoutubePlayerScaffold(
              aspectRatio: 16 / 9, ///added
              controller: _videoController.youtubeController,
              builder: (context, player) => player,
            ),
          ),

          // 🟩 Fullscreen Button
          Positioned(
            bottom: 0,
            right: 160,
            child: IconButton(
              icon: const Icon(Icons.fullscreen, color: Colors.white, size: 28),
              onPressed: () {
                bool newState = !_videoController.isFullScreen.value;
                _videoController.toggleFullScreen(newState);
                onFullScreen(newState);
              },
            ),
          ),
        ],
      ),
    );
  }
}*/


///pan 2


class YouTubeVideoScreen extends StatelessWidget {
  final String videoId;
  final void Function(bool) onFullScreen;
  final void Function(YoutubePlayerController) onController;

  YouTubeVideoScreen({
    required this.videoId,
    required this.onFullScreen,
    required this.onController,
  });

  final AuctionVideoController _videoController = Get.put(AuctionVideoController());

  @override
  Widget build(BuildContext context) {
    _videoController.initPlayer(videoId);
    onController(_videoController.youtubeController);

    return GestureDetector(
      onTap: _videoController.playVideo,
      child: YoutubePlayerScaffold(
        aspectRatio: 16 / 9,
        controller: _videoController.youtubeController,
        builder: (context, player) => player,
      ),
    );
  }
}









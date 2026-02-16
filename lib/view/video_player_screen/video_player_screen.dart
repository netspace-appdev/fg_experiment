/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';



///pan code


class VideoScreen extends StatefulWidget {
  final String? url;
  final String? videoAssetPath;
  final double? height;

  const VideoScreen({
    Key? key,
    this.url,
    this.videoAssetPath,
    this.height,
  }) : super(key: key);

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late VideoPlayerController videoPlayerController;
  ChewieController? chewieController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }


  Future<void> _initializePlayer() async {
    try {
      // Dispose previous controllers safely
      try {
        chewieController?.dispose();
        await videoPlayerController.dispose();
      } catch (e) {
        debugPrint("Disposal error (probably first init): $e");
      }

      // Initialize the new controller
      if (widget.videoAssetPath != null && widget.videoAssetPath!.isNotEmpty) {
        videoPlayerController = VideoPlayerController.asset(widget.videoAssetPath!);
      } else if (widget.url != null && widget.url!.isNotEmpty) {
        videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.url!));
      } else {
        debugPrint("No valid video source provided.");
        return;
      }

      await videoPlayerController.initialize();

      chewieController = ChewieController(
        videoPlayerController: videoPlayerController,
        autoPlay: false,
        looping: false,
        aspectRatio: videoPlayerController.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              'Error: $errorMessage',
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Video init error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load video: $e')),
        );
      }
    }
  }



  @override
  void dispose() {
    chewieController?.dispose();
    videoPlayerController.dispose();
    super.dispose();

  }

  @override
  Widget build(BuildContext context) {
    return _isInitialized && chewieController != null
        ? Container(
      color: Colors.black,
      height: widget.height ?? 250,
      width: double.infinity,
      child: Chewie(controller: chewieController!),
    )
        : const Center(child: CircularProgressIndicator());
  }
}



*/

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/event_model.dart';

class EventDetailPage extends StatefulWidget {
  final EventModel event;
  const EventDetailPage({super.key, required this.event});

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  final Map<String, VideoPlayerController> _videoControllers = {};
  final Map<String, Future<void>> _initializeVideoPlayerFutures = {};

  @override
  void initState() {
    super.initState();
    for (String videoPath in widget.event.videoPaths) {
      final controller = kIsWeb
          ? VideoPlayerController.networkUrl(Uri.parse(videoPath))
          : VideoPlayerController.file(File(videoPath));
      _videoControllers[videoPath] = controller;
      _initializeVideoPlayerFutures[videoPath] = controller.initialize().then((_) {
        setState(() {}); // Rebuild to show the first frame
      });
    }
  }

  @override
  void dispose() {
    _videoControllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.event.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${widget.event.category}'),
            Text('Tanggal: ${widget.event.date.toLocal()}'.split(' ')[0]),
            Text('Deskripsi: ${widget.event.description}'),
            if (widget.event.imagePaths.isNotEmpty)
              SizedBox(
                height: 150,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.event.imagePaths.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: kIsWeb
                          ? Image.network(widget.event.imagePaths[index], width: 150, fit: BoxFit.cover)
                          : Image.file(File(widget.event.imagePaths[index]), width: 150, fit: BoxFit.cover),
                    );
                  },
                ),
              ),
            if (widget.event.videoPaths.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.event.videoPaths.length,
                  itemBuilder: (context, index) {
                    final videoPath = widget.event.videoPaths[index];
                    final controller = _videoControllers[videoPath];
                    final initializeFuture = _initializeVideoPlayerFutures[videoPath];

                    if (controller == null || initializeFuture == null) {
                      return const Center(child: Text('Error loading video'));
                    }

                    return FutureBuilder(
                      future: initializeFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                AspectRatio(
                                  aspectRatio: controller.value.aspectRatio,
                                  child: VideoPlayer(controller),
                                ),
                                VideoProgressIndicator(controller, allowScrubbing: true),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        controller.value.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          controller.value.isPlaying
                                              ? controller.pause()
                                              : controller.play();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        } else {
                          return const Center(child: CircularProgressIndicator());
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/event_model.dart';
import '../utils/storage_helper.dart';

class MediaPage extends StatefulWidget {
  const MediaPage({super.key});

  @override
  State<MediaPage> createState() => MediaPageState();
}

class MediaPageState extends State<MediaPage> {
  late Future<List<EventModel>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  void _loadMedia() {
    setState(() {
      _eventsFuture = StorageHelper.getEvents();
    });
  }

  void refreshMedia() {
    _loadMedia();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Media Event'),
      ),
      body: FutureBuilder<List<EventModel>>(
        future: _eventsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child: Text('Tidak ada media. Tambahkan event dengan media!'));
          } else {
            final List<Widget> mediaWidgets = [];
            for (var event in snapshot.data!) {
              for (var imagePath in event.imagePaths) {
                mediaWidgets.add(Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text('Gambar dari: ${event.title}'),
                      kIsWeb
                          ? Image.network(imagePath, height: 150)
                          : Image.file(File(imagePath), height: 150),
                    ],
                  ),
                ));
              }
              for (var videoPath in event.videoPaths) {
                mediaWidgets.add(Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text('Video dari: ${event.title}'),
                      Text('Video Path: ${videoPath.split('/').last}'),
                    ],
                  ),
                ));
              }
            }

            if (mediaWidgets.isEmpty) {
              return const Center(
                  child:
                      Text('Tidak ada media. Tambahkan event dengan media!'));
            } else {
              return ListView(children: mediaWidgets);
            }
          }
        },
      ),
    );
  }
}

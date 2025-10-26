import 'dart:io';
import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../utils/storage_helper.dart';
import 'add_event_page.dart';

import 'event_detail_page.dart';

// Halaman untuk menampilkan daftar event yang tersimpan.
class EventListPage extends StatefulWidget {
  const EventListPage({Key? key}) : super(key: key);

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  List<EventModel> _events = [];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // Memuat daftar event dari penyimpanan lokal.
  Future<void> _loadEvents() async {
    debugPrint('Memuat event dari penyimpanan lokal...'); // Debug log
    final events = await StorageHelper.getEvents(); // Ubah ini
    // Pastikan widget masih terpasang sebelum memanggil setState
    if (!mounted) return;
    setState(() {
      _events = events;
    });
    debugPrint('Jumlah event yang dimuat: ${_events.length}'); // Debug log
  }

  // Menghapus event dari penyimpanan lokal.
  void _deleteEvent(int index) async {
    // StorageHelper.deleteEvent sekarang menerima EventModel
    await StorageHelper.deleteEvent(_events[index]); // Ubah ini
    _loadEvents(); // Muat ulang daftar setelah penghapusan
  }

  // Membuka halaman AddEventPage untuk menambahkan event baru.
  // Callback onEventSaved akan memicu _loadEvents() setelah event disimpan.
  void _openAddEventPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AddEventPage(
          onEventSaved: _loadEvents, // Callback untuk refresh daftar
        ),
      ),
    );
  }

  // Membuka halaman EventDetailPage untuk melihat detail event.
  void _openEventDetail(EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => EventDetailPage(event: event),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Event'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openAddEventPage,
          )
        ],
      ),
      body: _events.isEmpty
          ? const Center(child: Text('Belum ada event.'))
          : ListView.builder(
              itemCount: _events.length,
              itemBuilder: (ctx, index) {
                final event = _events[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: event.imagePaths.isNotEmpty
                        ? Image.file(File(event.imagePaths.first),
                            width: 60, fit: BoxFit.cover)
                        : const Icon(Icons.event, size: 40),
                    title: Text(event.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kategori: ${event.category}'),
                        Text(
                            'Tanggal: ${event.date.day}/${event.date.month}/${event.date.year}'),
                        if (event.imagePaths.isNotEmpty)
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: event.imagePaths.length,
                              itemBuilder: (context, imgIndex) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Image.file(File(event.imagePaths[imgIndex]), width: 50, fit: BoxFit.cover),
                                );
                              },
                            ),
                          ),
                        if (event.videoPaths.isNotEmpty)
                          SizedBox(
                            height: 30,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: event.videoPaths.length,
                              itemBuilder: (context, vidIndex) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Chip(
                                    label: Text(
                                      event.videoPaths[vidIndex].split('/').last,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                    onTap: () => _openEventDetail(event),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteEvent(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

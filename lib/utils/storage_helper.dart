import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import 'package:flutter/foundation.dart'; // Untuk debugPrint

class StorageHelper {
  static const String _eventsKey = 'events';

  // Menyimpan daftar event ke SharedPreferences
  static Future<void> _saveEventsList(List<EventModel> events) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString =
        json.encode(events.map((e) => e.toMap()).toList());
    await prefs.setString(_eventsKey, jsonString);
    debugPrint('[StorageHelper] Events saved: $jsonString');
  }

  // Mengambil daftar event dari SharedPreferences
  static Future<List<EventModel>> getEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_eventsKey);
    if (jsonString == null || jsonString.isEmpty) {
      debugPrint('[StorageHelper] No events found. Returning empty list.');
      return [];
    }
    debugPrint('[StorageHelper] Events loaded: $jsonString');
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((jsonMap) => EventModel.fromMap(jsonMap)).toList();
  }

  // Menambahkan event baru
  static Future<void> addEvent(EventModel event) async {
    final List<EventModel> events = await getEvents();
    events.add(event);
    await _saveEventsList(events);
    debugPrint('[StorageHelper] Event added: ${event.title}');
  }

  // Menghapus event
  static Future<void> deleteEvent(EventModel eventToDelete) async {
    final List<EventModel> events = await getEvents();
    events.removeWhere((event) =>
        event.title == eventToDelete.title &&
        event.date == eventToDelete.date &&
        event.category ==
            eventToDelete.category); // Hapus berdasarkan properti unik
    await _saveEventsList(events);
    debugPrint('[StorageHelper] Event deleted: ${eventToDelete.title}');
  }
}

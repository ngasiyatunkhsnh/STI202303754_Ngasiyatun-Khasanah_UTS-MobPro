import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/event_model.dart';
import '../utils/storage_helper.dart';
import '../utils/file_helper.dart'; // Import FileHelper

class AddEventPage extends StatefulWidget {
  final VoidCallback? onEventSaved;

  const AddEventPage({super.key, this.onEventSaved});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final List<String> _categories = [
    'Seminar',
    'Ulang Tahun',
    'Kegiatan Kampus',
    'Lainnya'
  ];
  String? _selectedCategory;
  final List<File> _imageFiles = [];
  final List<File> _videoFiles = [];

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories[0];
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile =
          await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final copiedPath = await FileHelper.copyFileToAppDirectory(
            File(pickedFile.path), 'images');
        setState(() {
          _imageFiles.add(File(copiedPath));
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e. Pastikan izin diberikan.'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    try {
      final pickedFile =
          await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (pickedFile != null) {
        final copiedPath = await FileHelper.copyFileToAppDirectory(
            File(pickedFile.path), 'videos');
        setState(() {
          _videoFiles.add(File(copiedPath));
        });
      }
    } catch (e) {
      debugPrint('Error picking video: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih video: $e. Pastikan izin diberikan.'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _submitForm() async {
    debugPrint('[_submitForm] Tombol Simpan Event ditekan.');
    if (_formKey.currentState!.validate()) {
      debugPrint('[_submitForm] Form valid.');
      final newEvent = EventModel(
        title: _titleController.text,
        category: _selectedCategory!,
        date: _selectedDate,
        description: _descriptionController.text,
        imagePaths: _imageFiles.map((file) => file.path).toList(),
        videoPaths: _videoFiles.map((file) => file.path).toList(),
      );
      debugPrint('[_submitForm] New Event created: ${newEvent.toMap()}');

      try {
        await StorageHelper.addEvent(newEvent);
        debugPrint('[_submitForm] Event successfully added to storage.');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Event berhasil disimpan!'),
              duration: Duration(seconds: 2),
            ),
          );
        }

        widget.onEventSaved?.call();
        debugPrint('[_submitForm] onEventSaved callback called.');

        if (!mounted) return;
        Navigator.pop(context);
        debugPrint('[_submitForm] Navigated back to previous page.');

        _titleController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedDate = DateTime.now();
          _selectedCategory = _categories[0];
          _imageFiles.clear();
          _videoFiles.clear();
        });
        debugPrint('[_submitForm] Form cleared.');
      } catch (e) {
        debugPrint('[_submitForm] Error inserting event: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyimpan event: $e'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } else {
      debugPrint('[_submitForm] Form tidak valid.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Event Baru'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Event'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mohon masukkan judul event';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categories
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ))
                    .toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mohon pilih kategori';
                  }
                  return null;
                },
              ),
              ListTile(
                title: Text(
                    'Tanggal: ${_selectedDate.toLocal().toIso8601String().split('T')[0]}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mohon masukkan deskripsi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text('Pilih Gambar'),
              ),
              if (_imageFiles.isNotEmpty)
                SizedBox(
                  height: 100, // Tinggi tetap untuk daftar gambar horizontal
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageFiles.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: kIsWeb
                            ? Image.network(_imageFiles[index].path, width: 100, fit: BoxFit.cover)
                            : Image.file(_imageFiles[index], width: 100, fit: BoxFit.cover),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickVideo,
                child: const Text('Pilih Video'),
              ),
              if (_videoFiles.isNotEmpty)
                SizedBox(
                  height: 50, // Tinggi tetap untuk daftar video horizontal
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _videoFiles.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Chip(
                          label: Text(
                            _videoFiles[index].path.split('/').last,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Simpan Event'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

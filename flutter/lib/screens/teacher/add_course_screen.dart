import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';
import '../../models/course.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show File;

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  final _priceController = TextEditingController();
  String? _base64Thumbnail; // Store picked image as base64

  List<PlatformFile> _uploadedFiles = [];
  final Map<String, String> _fileDurations = {};
  bool _isPublishing = false;

  Future<void> _pickThumbnail() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null) {
      final file = result.files.first;
      if (file.bytes != null) {
        final base64String = base64Encode(file.bytes!);
        setState(() {
          _base64Thumbnail =
              'data:image/${file.extension ?? "png"};base64,$base64String';
        });
      }
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: true,
      withData: true,
    );

    if (result != null) {
      setState(() {
        _uploadedFiles.addAll(result.files);
      });

      // Calculate durations in background
      for (var file in result.files) {
        _getVideoDuration(file).then((duration) {
          if (mounted) {
            setState(() {
              _fileDurations[file.name] = duration;
            });
          }
        });
      }
    }
  }

  Future<String> _getVideoDuration(PlatformFile file) async {
    VideoPlayerController? controller;
    try {
      if (kIsWeb && file.bytes != null) {
        // For web, use a data URI. Note: Large files might have issues here
        // but it's a common strategy for short/medium videos.
        final uri = Uri.dataFromBytes(file.bytes!, mimeType: 'video/mp4');
        controller = VideoPlayerController.networkUrl(uri);
      } else if (file.path != null) {
        controller = VideoPlayerController.file(File(file.path!));
      }

      if (controller != null) {
        await controller.initialize();
        final duration = controller.value.duration;
        final minutes = duration.inMinutes;
        final seconds = duration.inSeconds % 60;
        return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
      }
    } catch (e) {
      debugPrint('Error getting duration: $e');
    } finally {
      controller?.dispose();
    }
    return "10:00"; // Fallback
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.userProfile;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('New Course & Content'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Basic Information'),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Course Title'),
                validator: (v) => v!.isEmpty ? 'Enter title' : null,
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: Provider.of<AppState>(context, listen: false)
                          .categories
                          .map((category) {
                        return DropdownMenuItem(
                          value: category.name,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      validator: (v) => v == null ? 'Select category' : null,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration:
                          const InputDecoration(labelText: 'Price (USD)'),
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter price';
                        if (double.tryParse(v) == null) return 'Invalid price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              _buildSectionTitle('Course Thumbnail'),
              const SizedBox(height: AppTheme.spacingM),
              GestureDetector(
                onTap: _pickThumbnail,
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                  child: _base64Thumbnail != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          child: Image.memory(
                            base64Decode(_base64Thumbnail!.split(',').last),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_a_photo_outlined,
                                color: AppTheme.primaryColor),
                            const SizedBox(height: 8),
                            Text('Upload Course Image',
                                style: AppTheme.bodySmall),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              _buildSectionTitle('Upload Course Content'),
              const SizedBox(height: AppTheme.spacingM),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spacingL),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: Colors.grey.withOpacity(0.3),
                      style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  color: AppTheme.cardColor,
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_upload_outlined,
                        size: 48, color: AppTheme.primaryColor),
                    const SizedBox(height: AppTheme.spacingM),
                    ElevatedButton.icon(
                      onPressed: _pickFiles,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Files from Computer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        foregroundColor: AppTheme.primaryColor,
                      ),
                    ),
                    if (_uploadedFiles.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingM),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _uploadedFiles.length,
                        itemBuilder: (context, index) {
                          final file = _uploadedFiles[index];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor:
                                  AppTheme.primaryColor.withOpacity(0.1),
                              child: Text('${index + 1}',
                                  style: const TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            title: Text(file.name, style: AppTheme.bodySmall),
                            subtitle: Text(
                                '${(file.size / 1024 / 1024).toStringAsFixed(2)} MB • ${_fileDurations[file.name] ?? "Processing..."}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  _uploadedFiles.removeAt(index);
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isPublishing
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _isPublishing = true);

                            try {
                              List<Lesson> lessons = [];
                              for (var file in _uploadedFiles) {
                                String? videoUrl;
                                if (file.bytes != null) {
                                  videoUrl = await appState.uploadVideo(
                                      file.bytes!, file.name);
                                }

                                lessons.add(Lesson(
                                  id: file.name,
                                  title: file.name,
                                  duration:
                                      _fileDurations[file.name] ?? '10:00',
                                  number: _uploadedFiles.indexOf(file) + 1,
                                  videoUrl: videoUrl ??
                                      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
                                ));
                              }

                              final newCourse = Course(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                title: _titleController.text,
                                category: _selectedCategory!, // Validated above
                                instructor: user.name,
                                instructorImage: user.avatar,
                                teacherId: user.id,
                                thumbnail: _base64Thumbnail ?? '📚',
                                price: double.parse(_priceController.text),
                                description: _descriptionController.text,
                                duration: '0 hours',
                                rating: 0.0,
                                reviewCount: 0,
                                studentCount: 0,
                                hasCertificate: true,
                                lessons: lessons,
                                reviews: [],
                              );

                              await appState.addCourse(newCourse);
                              if (mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Course & Content published!')),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isPublishing = false);
                              }
                            }
                          }
                        },
                  child: _isPublishing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Publish Course'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTheme.heading3.copyWith(color: AppTheme.primaryColor),
    );
  }
}

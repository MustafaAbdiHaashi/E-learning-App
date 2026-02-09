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

class EditCourseScreen extends StatefulWidget {
  final Course course;
  const EditCourseScreen({super.key, required this.course});

  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  String? _base64Thumbnail;
  late List<Lesson> _currentLessons;

  @override
  void initState() {
    super.initState();
    _base64Thumbnail = widget.course.thumbnail;
    _currentLessons = List.from(widget.course.lessons);
  }

  late final _formKey = GlobalKey<FormState>();
  late final _titleController =
      TextEditingController(text: widget.course.title);
  late final _descriptionController =
      TextEditingController(text: widget.course.description);
  late final _categoryController =
      TextEditingController(text: widget.course.category);
  late final _priceController =
      TextEditingController(text: widget.course.price.toString());

  List<PlatformFile> _uploadedFiles = [];
  final Map<String, String> _newFileDurations = {};
  bool _isUpdating = false;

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
              _newFileDurations[file.name] = duration;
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

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Course Content'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Update Information'),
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
                    child: TextFormField(
                      controller: _categoryController,
                      decoration: const InputDecoration(labelText: 'Category'),
                      validator: (v) => v!.isEmpty ? 'Enter category' : null,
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
              const SizedBox(height: AppTheme.spacingXL),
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
                  child: _base64Thumbnail != null &&
                          _base64Thumbnail!.startsWith('data:image')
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
                            Text(
                                _base64Thumbnail != null &&
                                        !_base64Thumbnail!
                                            .startsWith('data:image')
                                    ? _base64Thumbnail!
                                    : 'Upload Course Image',
                                style: AppTheme.bodySmall),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              _buildSectionTitle('Manage Content'),
              const SizedBox(height: AppTheme.spacingM),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spacingL),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  color: AppTheme.cardColor,
                ),
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickFiles,
                      icon: const Icon(Icons.add),
                      label: const Text('Add More Lesson Videos'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.infoColor.withOpacity(0.1),
                        foregroundColor: AppTheme.infoColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    if (_currentLessons.isNotEmpty) ...[
                      const Divider(),
                      const Text('Existing Lessons:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _currentLessons.length,
                        itemBuilder: (context, index) {
                          final lesson = _currentLessons[index];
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
                            title:
                                Text(lesson.title, style: AppTheme.bodySmall),
                            subtitle: Text(lesson.duration,
                                style: AppTheme.bodySmall
                                    .copyWith(color: AppTheme.textSecondary)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppTheme.errorColor, size: 20),
                              onPressed: () {
                                setState(() {
                                  _currentLessons.removeAt(index);
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ],
                    if (_uploadedFiles.isNotEmpty) ...[
                      const Divider(),
                      const Text('Newly Added (To be uploaded):',
                          style: TextStyle(fontWeight: FontWeight.bold)),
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
                                  AppTheme.secondaryColor.withOpacity(0.1),
                              child: Text(
                                  '${_currentLessons.length + index + 1}',
                                  style: const TextStyle(
                                      color: AppTheme.secondaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            title: Text(file.name, style: AppTheme.bodySmall),
                            subtitle: Text(_newFileDurations[file.name] ??
                                "Processing..."),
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
                  onPressed: _isUpdating
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _isUpdating = true);

                            try {
                              List<Lesson> lessons = List.from(_currentLessons);

                              if (_uploadedFiles.isNotEmpty) {
                                for (var file in _uploadedFiles) {
                                  String? videoUrl;
                                  if (file.bytes != null) {
                                    videoUrl = await appState.uploadVideo(
                                        file.bytes!, file.name);
                                  }

                                  lessons.add(Lesson(
                                    id: 'new_${file.name}',
                                    title: file.name,
                                    duration:
                                        _newFileDurations[file.name] ?? '10:00',
                                    number: lessons.length + 1,
                                    videoUrl: videoUrl ??
                                        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
                                  ));
                                }
                              }

                              // Re-number lessons
                              for (int i = 0; i < lessons.length; i++) {
                                lessons[i] = lessons[i].copyWith(number: i + 1);
                              }

                              final updatedCourse = Course(
                                id: widget.course.id,
                                title: _titleController.text,
                                category: _categoryController.text,
                                instructor: widget.course.instructor,
                                instructorImage: widget.course.instructorImage,
                                teacherId: widget.course.teacherId,
                                thumbnail:
                                    _base64Thumbnail ?? widget.course.thumbnail,
                                price: double.parse(_priceController.text),
                                description: _descriptionController.text,
                                duration: widget.course.duration,
                                rating: widget.course.rating,
                                reviewCount: widget.course.reviewCount,
                                studentCount: widget.course.studentCount,
                                hasCertificate: true,
                                lessons: lessons,
                                reviews: widget.course.reviews,
                              );

                              await appState.updateCourse(updatedCourse);
                              if (mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Course updated successfully!')),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isUpdating = false);
                              }
                            }
                          }
                        },
                  child: _isUpdating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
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

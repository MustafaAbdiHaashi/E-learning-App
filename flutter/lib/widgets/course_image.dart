import 'package:flutter/material.dart';
import 'dart:convert';

class CourseImage extends StatelessWidget {
  final String thumbnail;
  final double iconSize;
  final BoxFit fit;

  const CourseImage({
    super.key,
    required this.thumbnail,
    this.iconSize = 40,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (thumbnail.startsWith('data:image')) {
      try {
        final base64Data = thumbnail.split(',').last;
        return Image.memory(
          base64Decode(base64Data),
          fit: fit,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    } else if (thumbnail.startsWith('http')) {
      return Image.network(
        thumbnail,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    } else {
      // It's likely an emoji
      return Center(
        child: Text(
          thumbnail,
          style: TextStyle(fontSize: iconSize),
        ),
      );
    }
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        '📚',
        style: TextStyle(fontSize: iconSize),
      ),
    );
  }
}

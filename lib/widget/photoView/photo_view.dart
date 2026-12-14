// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';

class PhotoViewScreen extends StatelessWidget {
  final String imageUrl;

  const PhotoViewScreen({super.key, required this.imageUrl});

  ImageProvider _getImageProvider() {
    final trimmed = imageUrl.trim();
    if (trimmed.startsWith('data:image')) {
      final clean = trimmed.contains(',') ? trimmed.split(',').last : trimmed;
      final bytes = base64Decode(clean);
      return MemoryImage(bytes);
    }
    return CachedNetworkImageProvider(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: PhotoView(
          backgroundDecoration: BoxDecoration(
            color: ColorConstant.white,
          ),
          imageProvider: _getImageProvider(),
        ),
      ),
    );
  }
}

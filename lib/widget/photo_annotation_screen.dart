// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:image_painter/image_painter.dart';

// Project imports:
import 'custom_text_t.dart';

class PhotoAnnotationScreen extends StatelessWidget {
  final String imagePath;
  PhotoAnnotationScreen({super.key, required this.imagePath});

  final ImagePainterController _controller = ImagePainterController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TText("Annotate Image"),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () async {
              // Show loading while exporting the image
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );
              try {
                final editedBytes = await _controller.exportImage();
                Navigator.of(context).pop(); // close loader
                Navigator.of(context).pop(editedBytes); // return bytes
              } catch (e) {
                // Ensure loader is closed on error
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: TText('Failed to export image'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ImagePainter.file(
        File(imagePath),
        controller: _controller,
        scalable: true,
      ),
    );
  }
}

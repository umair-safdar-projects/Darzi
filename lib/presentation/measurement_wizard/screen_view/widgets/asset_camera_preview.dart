import 'dart:io';
import 'package:flutter/material.dart';
import 'package:darzis/core/theme/app_colors.dart';

class AssetCameraPreview extends StatelessWidget {
  final String title;
  final String? imagePath;
  final VoidCallback onCapture;
  final VoidCallback onClear;

  const AssetCameraPreview({
    Key? key,
    required this.title,
    this.imagePath,
    required this.onCapture,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
        ),
        Container(
          height: 200,
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: imagePath == null
              ? Center(
                  child: InkWell(
                    onTap: onCapture,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 48, color: AppColors.textMuted),
                        SizedBox(height: 8),
                        Text('Tap to Capture', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(File(imagePath!), fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onClear,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

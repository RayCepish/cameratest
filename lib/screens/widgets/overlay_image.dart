import 'dart:io';

import 'package:flutter/material.dart';

class OverlayImage extends StatelessWidget {
  final String filePath;
  final double opacity;

  const OverlayImage({super.key, required this.filePath, this.opacity = 0.2});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Opacity(
        opacity: opacity,
        child: Image.file(File(filePath), fit: BoxFit.cover),
      ),
    );
  }
}

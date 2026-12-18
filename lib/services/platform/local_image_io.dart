import 'dart:io';

import 'package:flutter/material.dart';

/// صورة محفوظة على الجهاز.
Widget buildLocalImage(String path, {BoxFit fit = BoxFit.cover, Widget? fallback}) {
  final file = File(path);
  if (!file.existsSync()) {
    return fallback ?? const Center(child: Icon(Icons.image_not_supported_outlined));
  }
  return Image.file(
    file,
    fit: fit,
    width: double.infinity,
    errorBuilder: (_, __, ___) => fallback ?? const Center(child: Icon(Icons.image_not_supported_outlined)),
  );
}

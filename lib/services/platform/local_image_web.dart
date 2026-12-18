import 'package:flutter/material.dart';

/// على الويب الصورة بتبقى blob: URL أو data: URL، و Image.network بيرسمها.
Widget buildLocalImage(String path, {BoxFit fit = BoxFit.cover, Widget? fallback}) {
  if (path.isEmpty) {
    return fallback ?? const Center(child: Icon(Icons.image_not_supported_outlined));
  }
  return Image.network(
    path,
    fit: fit,
    width: double.infinity,
    errorBuilder: (_, __, ___) => fallback ?? const Center(child: Icon(Icons.image_not_supported_outlined)),
  );
}

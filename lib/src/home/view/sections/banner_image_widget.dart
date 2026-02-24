import 'package:flutter/material.dart';

/// Reusable banner image with optional top-left or bottom label overlay.
class BannerImageWidget extends StatelessWidget {
  const BannerImageWidget({
    super.key,
    required this.path,
    required this.height,
    this.label,
    this.topLeftLabel,
  });

  final String path;
  final double height;
  final String? label;
  final String? topLeftLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (_, Object? e, StackTrace? st) => Container(
                color: Colors.grey[800],
                child: const Icon(Icons.image, color: Colors.white54, size: 48),
              ),
            ),
            if (topLeftLabel != null)
              Positioned(
                left: 12,
                top: 12,
                child: Text(
                  topLeftLabel!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            if (label != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                    ),
                  ),
                  child: Text(
                    label!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

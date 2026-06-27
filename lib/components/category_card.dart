import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

/// A category tile for the home screen grid. Pulls the first image from
/// the category's own JSON as its thumbnail, so the home screen shows real
/// artwork from each category instead of a generic icon — no emoji.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.categoryName,
    required this.jsonPath,
    required this.progressLabel,
    required this.onTap,
  });

  final String categoryName;
  final String jsonPath;
  final String progressLabel;
  final VoidCallback onTap;

  Future<String?> _loadCoverImage() async {
    try {
      final jsonString = await rootBundle.loadString(jsonPath);
      final List<dynamic> data = json.decode(jsonString);
      if (data.isEmpty) return null;
      final url = data.first['url'] as String?;
      return (url != null && url.isNotEmpty) ? url : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  color: Colors.blue.withOpacity(0.12),
                  padding: const EdgeInsets.all(12),
                  child: FutureBuilder<String?>(
                    future: _loadCoverImage(),
                    builder: (context, snapshot) {
                      final url = snapshot.data;
                      if (url == null) {
                        return const Center(
                          child: Icon(Icons.image_outlined, size: 36, color: Colors.deepPurple),
                        );
                      }
                      return url.toLowerCase().endsWith('.svg')
                          ? SvgPicture.asset(url, fit: BoxFit.contain)
                          : Image.asset(url, fit: BoxFit.contain);
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoryName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    progressLabel,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
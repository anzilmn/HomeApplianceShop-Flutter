// widgets/product_image_widget.dart

import 'package:flutter/material.dart';
import 'dart:io'; // Needed for the File object

class ProductImageWidget extends StatelessWidget {
  // The imageUrl field now stores either a web URL or a local file path.
  final String? imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;

  const ProductImageWidget({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  // Helper method to determine if the string is likely a web URL
  bool _isNetworkUrl(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    // 1. Handle case where imageUrl is null or empty
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        height: height,
        width: width,
        color: Colors.grey[300], // Placeholder color
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey,
            size: 40,
          ),
        ),
      );
    }

    // 2. Check if the string is a network URL
    if (_isNetworkUrl(imageUrl!)) {
      return Image.network(
        imageUrl!,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          width: width,
          color: Colors.red[100],
          child: const Center(child: Text('URL Error')),
        ),
      );
    } 
    
    // 3. If it's not a URL, treat it as a local file path
    else {
      // We wrap the Image.file with a try/catch error handler
      try {
        return Image.file(
          File(imageUrl!),
          height: height,
          width: width,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => Container(
            height: height,
            width: width,
            color: Colors.red[100],
            child: const Center(child: Text('File Error')),
          ),
        );
      } catch (e) {
        // Fallback for any other file system error
        return Container(
          height: height,
          width: width,
          color: Colors.orange[100],
          child: Center(child: Text('Load Error: $e')),
        );
      }
    }
  }
}
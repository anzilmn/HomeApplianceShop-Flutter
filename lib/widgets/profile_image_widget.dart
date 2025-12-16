// widgets/profile_image_widget.dart

import 'package:flutter/material.dart';
import 'dart:io'; // Required for File object

import '../utils/constants.dart'; // kAccentColor, kCardColor

class ProfileImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ProfileImageWidget({
    super.key,
    required this.imageUrl,
    required this.size,
  });

  // VRO FIX: Helper method to determine if the string is likely a web URL OR the special mock path
  bool _isNetworkUrl(String path) {
    return path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('mock-uploaded-file://');
  }

  Widget _buildDefaultAvatar(double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: kAccentColor,
      child: Icon(
        Icons.person,
        size: radius,
        color: kCardColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double radius = size / 2;

    // 1. Handle case where imageUrl is null or empty
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildDefaultAvatar(radius);
    }

    final String path = imageUrl!;

    // 2. Check if the string is a network URL (or mock-uploaded path)
    if (_isNetworkUrl(path)) {
      // Extract the clean source path (remove cache-buster and mock scheme if present)
      String imageSourcePath = path.split('?t=').first;

      // VRO FIX: Determine if we need to switch from Image.network to Image.file for the mock
      if (imageSourcePath.startsWith('mock-uploaded-file://')) {
        // Strip the scheme to get the actual local file system path
        imageSourcePath =
            imageSourcePath.substring('mock-uploaded-file://'.length);

        // VRO DEBUG: Log the local file path being loaded
        print(
            '>>> VRO DEBUG (ProfileImageWidget): Loading MOCK uploaded local file: $imageSourcePath');

        // Use Image.file for the mock path to show the actual picked image
        try {
          return ClipOval(
            child: Image.file(
              File(imageSourcePath), // Use the actual local path
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to default avatar on local file error
                return _buildDefaultAvatar(radius);
              },
            ),
          );
        } catch (e) {
          return _buildDefaultAvatar(radius);
        }
      }

      // Use Image.network for real http/https URLs
      else {
        // VRO DEBUG: Log the network URL being loaded
        print(
            '>>> VRO DEBUG (ProfileImageWidget): Attempting to load network image: $path');

        return ClipOval(
          child: Image.network(
            imageSourcePath, // Real Network URL (without cache-buster)
            width: size,
            height: size,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return CircleAvatar(
                radius: radius,
                backgroundColor: kAccentColor.withOpacity(0.5),
                child: const CircularProgressIndicator(
                  color: kCardColor,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              print(
                  '>>> VRO DEBUG (ProfileImageWidget): Failed to load network image: $error');
              // Fallback to default avatar on network error
              return _buildDefaultAvatar(radius);
            },
          ),
        );
      }
    }

    // 3. If it's not a URL, treat it as a local file path (initial preview)
    else {
      // VRO DEBUG: Log the initial local preview path
      print(
          '>>> VRO DEBUG (ProfileImageWidget): Attempting to load initial local file: $path');

      try {
        return ClipOval(
          child: Image.file(
            File(path), // Local File Path (for initial preview)
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildDefaultAvatar(radius);
            },
          ),
        );
      } catch (e) {
        return _buildDefaultAvatar(radius);
      }
    }
  }
}

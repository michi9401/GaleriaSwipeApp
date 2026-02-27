import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class PhotoThumbnail extends StatefulWidget {
  final AssetEntity asset;
  final VoidCallback onTap;

  const PhotoThumbnail({
    super.key,
    required this.asset,
    required this.onTap,
  });

  @override
  State<PhotoThumbnail> createState() => _PhotoThumbnailState();
}

class _PhotoThumbnailState extends State<PhotoThumbnail> {
  Uint8List? _thumbnail;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    try {
      final Uint8List? data = await widget.asset.thumbnailDataWithSize(
        const ThumbnailSize(300, 300),
        quality: 80,
      );
      if (!mounted) return;
      if (data == null) {
        setState(() { _error = true; _loading = false; });
      } else {
        setState(() { _thumbnail = data; _loading = false; });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = true; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        color: const Color(0xFF1A1A2E),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white24),
          ),
        ),
      );
    }

    if (_error || _thumbnail == null) {
      return const Center(
        child: Icon(Icons.image_not_supported_outlined, color: Colors.white12, size: 32),
      );
    }

    return Image.memory(
      _thumbnail!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
    );
  }
}
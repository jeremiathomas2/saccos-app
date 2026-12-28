import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';
import '../api/providers.dart';

/// A profile avatar that shows the uploaded photo (or initials fallback)
/// and lets the user pick a new picture from the camera or gallery,
/// uploading it to [uploadPath] (e.g. '/member/profile/photo').
class EditableAvatar extends ConsumerStatefulWidget {
  const EditableAvatar({
    super.key,
    required this.initials,
    required this.uploadPath,
    this.imageUrl,
    this.radius = 30,
    this.onUploaded,
  });

  final String? imageUrl;
  final String initials;
  final String uploadPath;
  final double radius;
  final VoidCallback? onUploaded;

  @override
  ConsumerState<EditableAvatar> createState() => _EditableAvatarState();
}

class _EditableAvatarState extends ConsumerState<EditableAvatar> {
  bool _uploading = false;
  String? _localPreview;

  Future<void> _pickAndUpload(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _uploading = true;
      _localPreview = picked.path;
    });

    try {
      await uploadProfilePhoto(
        ref,
        widget.uploadPath,
        picked.path,
        fileName: picked.name,
      );
      widget.onUploaded?.call();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _uploading = false;
          _localPreview = null;
        });
      }
    }
  }

  void _showSourceSheet() {
    if (_uploading) return;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUpload(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUpload(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl;
    final showLocal = _localPreview != null;

    return GestureDetector(
      onTap: _showSourceSheet,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: widget.radius,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            backgroundImage: showLocal
                ? FileImage(File(_localPreview!))
                : (url != null && url.isNotEmpty
                    ? NetworkImage(url)
                    : null),
            child: (showLocal || (url != null && url.isNotEmpty))
                ? (_uploading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : null)
                : Text(
                    widget.initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.radius * 0.73,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.brand,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: _uploading
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.photo_camera_rounded,
                      size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

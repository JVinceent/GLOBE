import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Full-screen square/circle crop for the profile photo. Pops with the cropped
/// PNG bytes, or null if cancelled.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.image});

  final Uint8List image;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _controller = CropController();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppFont.poppinsSemiBold(fontSize: 14);
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm)));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.sm),
              child: Text(
                'Move and zoom to crop',
                style: AppFont.poppinsSemiBold(fontSize: AppFontSize.md, color: Colors.white),
              ),
            ),
            Expanded(
              child: Crop(
                image: widget.image,
                controller: _controller,
                aspectRatio: 1,
                withCircleUi: true,
                baseColor: Colors.black,
                maskColor: Colors.black.withValues(alpha: 0.6),
                onCropped: (result) {
                  if (!mounted) return;
                  switch (result) {
                    case CropSuccess(:final croppedImage):
                      Navigator.of(context).pop(croppedImage);
                    case CropFailure():
                      setState(() => _busy = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Couldn’t crop that photo. Try another one.')),
                      );
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        shape: buttonShape,
                        textStyle: labelStyle,
                        minimumSize: const Size(0, 48),
                      ),
                      onPressed: _busy ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Brand.blueDeep,
                        foregroundColor: Colors.white,
                        shape: buttonShape,
                        textStyle: labelStyle,
                        minimumSize: const Size(0, 48),
                      ),
                      onPressed: _busy
                          ? null
                          : () {
                              setState(() => _busy = true);
                              _controller.cropCircle();
                            },
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Done'),
                    ),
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

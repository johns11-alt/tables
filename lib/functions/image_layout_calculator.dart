import 'package:flutter/material.dart';
import 'dart:math' as math;

class ImageLayoutCalculator {
  static Rect getImageRect(BoxFit fit, Size imageSize, Size containerSize) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return Rect.fromLTWH(0, 0, containerSize.width, containerSize.height);
    }

    final aspectRatio = imageSize.width / imageSize.height;
    final containerAspectRatio = containerSize.width / containerSize.height;

    double width, height, left, top;

    switch (fit) {
      case BoxFit.contain:
        if (containerAspectRatio > aspectRatio) {
          // Container is wider than image
          height = containerSize.height;
          width = height * aspectRatio;
          left = (containerSize.width - width) / 2;
          top = 0;
        } else {
          // Container is taller than image
          width = containerSize.width;
          height = width / aspectRatio;
          left = 0;
          top = (containerSize.height - height) / 2;
        }
        break;
      
      case BoxFit.cover:
        if (containerAspectRatio > aspectRatio) {
          width = containerSize.width;
          height = width / aspectRatio;
          left = 0;
          top = (containerSize.height - height) / 2;
        } else {
          height = containerSize.height;
          width = height * aspectRatio;
          left = (containerSize.width - width) / 2;
          top = 0;
        }
        break;
      
      case BoxFit.fill:
        width = containerSize.width;
        height = containerSize.height;
        left = 0;
        top = 0;
        break;
      
      case BoxFit.fitWidth:
        width = containerSize.width;
        height = width / aspectRatio;
        left = 0;
        top = (containerSize.height - height) / 2;
        break;
      
      case BoxFit.fitHeight:
        height = containerSize.height;
        width = height * aspectRatio;
        left = (containerSize.width - width) / 2;
        top = 0;
        break;
      
      case BoxFit.none:
        width = imageSize.width;
        height = imageSize.height;
        left = (containerSize.width - width) / 2;
        top = (containerSize.height - height) / 2;
        break;
      
      case BoxFit.scaleDown:
        final scale = math.min(
          containerSize.width / imageSize.width,
          containerSize.height / imageSize.height,
        ).clamp(0.0, 1.0);
        width = imageSize.width * scale;
        height = imageSize.height * scale;
        left = (containerSize.width - width) / 2;
        top = (containerSize.height - height) / 2;
        break;
    }

    return Rect.fromLTWH(left, top, width, height);
  }

  static Offset convertToImageCoordinates(Offset containerOffset, Rect imageRect, Size containerSize) {
    final relativeX = (containerOffset.dx - imageRect.left) / imageRect.width;
    final relativeY = (containerOffset.dy - imageRect.top) / imageRect.height;
    return Offset(relativeX, relativeY);
  }

  static Offset convertFromImageCoordinates(Offset imageOffset, Rect imageRect) {
    final absoluteX = imageRect.left + (imageOffset.dx * imageRect.width);
    final absoluteY = imageRect.top + (imageOffset.dy * imageRect.height);
    return Offset(absoluteX, absoluteY);
  }
}
import 'package:flutter/material.dart';
import 'dart:math' as math;

class Responsive {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double _safeAreaHorizontal;
  static late double _safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;
  static late double pixelRatio;
  static late TextScaler textScaler;

  // Design dimensions (iPhone 13 mini/12 mini as reference: 375x812)
  static const double _designWidth = 375.0;
  static const double _designHeight = 812.0;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    pixelRatio = _mediaQueryData.devicePixelRatio;
    textScaler = _mediaQueryData.textScaler;

    _safeAreaHorizontal =
        _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    _safeAreaVertical =
        _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;

    safeBlockHorizontal = (screenWidth - _safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - _safeAreaVertical) / 100;
  }

  /// Get scaled width based on screen width
  static double setWidth(num width) => (width * screenWidth) / _designWidth;

  /// Get scaled height based on screen height
  static double setHeight(num height) =>
      (height * screenHeight) / _designHeight;

  /// Get scaled font size based on the smaller dimension to prevent overly large text on tablets/foldables
  static double setSp(num fontSize) {
    final scale = math.min(
      screenWidth / _designWidth,
      screenHeight / _designHeight,
    );
    return fontSize * scale;
  }

  /// Get responsive width (percentage of screen width)
  static double widthPercentage(num percent) => screenWidth * (percent / 100);

  /// Get responsive height (percentage of screen height)
  static double heightPercentage(num percent) => screenHeight * (percent / 100);

  /// Check if device is in landscape mode
  static bool get isLandscape => screenWidth > screenHeight;

  /// Check if device is a large screen (e.g., tablet or unfolded foldable)
  static bool get isLargeScreen => screenWidth > 600;
}

extension ResponsiveNum on num {
  double get w => Responsive.setWidth(this);
  double get h => Responsive.setHeight(this);
  double get sp => Responsive.setSp(this);
  double get wp => Responsive.widthPercentage(this);
  double get hp => Responsive.heightPercentage(this);
}

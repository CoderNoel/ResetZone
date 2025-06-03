import 'package:flutter/material.dart';

class ResponsiveUtils {
  // Screen size breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  // Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  // Check if device is mobile
  static bool isMobile(BuildContext context) {
    return getScreenWidth(context) < mobileBreakpoint;
  }

  // Check if device is tablet
  static bool isTablet(BuildContext context) {
    final width = getScreenWidth(context);
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  // Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return getScreenWidth(context) >= desktopBreakpoint;
  }

  // Get responsive padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final width = getScreenWidth(context);
    if (width < mobileBreakpoint) {
      return const EdgeInsets.all(16.0);
    } else if (width < tabletBreakpoint) {
      return const EdgeInsets.all(24.0);
    } else {
      return const EdgeInsets.all(32.0);
    }
  }

  // Get responsive font size
  static double getResponsiveFontSize(BuildContext context, double baseFontSize) {
    final width = getScreenWidth(context);
    if (width < 350) {
      // Very small screens (like older iPhones)
      return baseFontSize * 0.9;
    } else if (width < 400) {
      // Small screens
      return baseFontSize * 0.95;
    } else if (width > 800) {
      // Large screens
      return baseFontSize * 1.1;
    }
    return baseFontSize;
  }

  // Get responsive card width for grid layouts
  static double getCardWidth(BuildContext context, {int maxCardsPerRow = 2}) {
    final screenWidth = getScreenWidth(context);
    final padding = getResponsivePadding(context).horizontal;
    final spacing = 16.0 * (maxCardsPerRow - 1);
    return (screenWidth - padding - spacing) / maxCardsPerRow;
  }

  // Get responsive button width
  static double getButtonWidth(BuildContext context, {double maxWidth = 200}) {
    final screenWidth = getScreenWidth(context);
    final availableWidth = screenWidth * 0.8; // 80% of screen width
    return availableWidth < maxWidth ? availableWidth : maxWidth;
  }

  // Safe text style that prevents overflow
  static TextStyle getSafeTextStyle(BuildContext context, TextStyle? baseStyle) {
    if (baseStyle == null) return const TextStyle();
    
    return baseStyle.copyWith(
      fontSize: getResponsiveFontSize(context, baseStyle.fontSize ?? 14),
      overflow: TextOverflow.ellipsis,
    );
  }

  // Get responsive icon size
  static double getResponsiveIconSize(BuildContext context, double baseSize) {
    final width = getScreenWidth(context);
    if (width < 350) {
      return baseSize * 0.9;
    } else if (width > 800) {
      return baseSize * 1.1;
    }
    return baseSize;
  }

  // Get responsive spacing
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final width = getScreenWidth(context);
    if (width < 350) {
      return baseSpacing * 0.8;
    } else if (width > 800) {
      return baseSpacing * 1.2;
    }
    return baseSpacing;
  }

  // Calculate columns for grid layouts
  static int calculateColumns(BuildContext context, {double minItemWidth = 300}) {
    final screenWidth = getScreenWidth(context);
    final padding = getResponsivePadding(context).horizontal;
    final availableWidth = screenWidth - padding;
    final columns = (availableWidth / minItemWidth).floor();
    return columns > 0 ? columns : 1;
  }

  // Get safe container constraints
  static BoxConstraints getSafeConstraints(BuildContext context, {
    double? maxWidth,
    double? maxHeight,
    double? minWidth,
    double? minHeight,
  }) {
    final screenWidth = getScreenWidth(context);
    final screenHeight = getScreenHeight(context);
    
    return BoxConstraints(
      maxWidth: maxWidth ?? screenWidth * 0.9,
      maxHeight: maxHeight ?? screenHeight * 0.8,
      minWidth: minWidth ?? 0,
      minHeight: minHeight ?? 0,
    );
  }
} 
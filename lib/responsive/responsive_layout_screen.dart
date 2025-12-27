import 'package:flutter/material.dart';

// Kích thước chuẩn để phân biệt Web và Mobile
const webScreenSize = 600;

class ResponsiveLayout extends StatelessWidget {
  final Widget webScreenLayout;
  final Widget mobileScreenLayout;

  const ResponsiveLayout({
    super.key,
    required this.webScreenLayout,
    required this.mobileScreenLayout,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > webScreenSize) {
          // Nếu chiều rộng > 600px -> Hiển thị Web Layout
          return webScreenLayout;
        }
        // Ngược lại -> Hiển thị Mobile Layout
        return mobileScreenLayout;
      },
    );
  }
}
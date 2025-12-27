import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// Hàm chọn ảnh từ thư viện
pickImage(ImageSource source) async {
  final ImagePicker imagePicker = ImagePicker();

  XFile? file = await imagePicker.pickImage(source: source);

  if (file != null) {
    // Đọc file dưới dạng bytes (Uint8List) để tương thích tốt cả Web và Mobile
    return await file.readAsBytes();
  }
  print('No image selected');
}

// Hàm hiển thị thông báo (SnackBar)
showSnackBar(String content, BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(content),
    ),
  );
}
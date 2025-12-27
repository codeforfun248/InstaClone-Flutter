import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';

class StorageMethods {
  // THAY THÔNG TIN CỦA BẠN VÀO ĐÂY
  final String cloudName = 'dh2yomvvx'; // Ví dụ: dxyzw123
  final String uploadPreset = 'insta_clone'; // Ví dụ: ml_default

  // Hàm upload ảnh
  Future<String> uploadImageToStorage(String childName, Uint8List file, bool isPost) async {
    try {
      // Khởi tạo Cloudinary
      var cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

      // Upload file
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromByteData(
          ByteData.view(file.buffer),
          identifier: childName, // Tên định danh (không bắt buộc)
          folder: "insta_clone/$childName", // Tạo thư mục trên Cloudinary cho gọn
        ),
      );

      // Trả về link ảnh (Secure Url)
      return response.secureUrl;

    } catch (e) {
      print("Lỗi upload Cloudinary: $e");
      // Trả về chuỗi rỗng hoặc ném lỗi để bên ngoài xử lý
      throw Exception(e.toString());
    }
  }
}
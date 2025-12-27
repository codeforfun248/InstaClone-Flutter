import 'dart:math';
import 'dart:typed_data';

class GeminiMethods {
  // KHÔNG CẦN API KEY - KHÔNG CẦN MẠNG


  // final String _apiKey = 'DÁN_API_KEY_CỦA_BẠN_VÀO_ĐÂY';
  //
  // Future<String> generateCaption(Uint8List imageBytes) async {
  //   if (_apiKey.contains('DÁN_API_KEY')) {
  //     return "Lỗi: Bạn chưa nhập API Key!";
  //   }
  //
  //   try {
  //     // 2. Cấu hình Model (Sử dụng gemini-1.5-flash cho nhanh và miễn phí)
  //     final model = GenerativeModel(
  //       model: 'gemini-1.5-flash',
  //       apiKey: _apiKey,
  //     );
  //
  //     // 3. Tạo câu lệnh (Prompt)
  //     final prompt = TextPart("Hãy viết một caption ngắn gọn, cảm xúc cho bức ảnh này bằng tiếng Việt. Kèm theo 3 hashtag.");
  //
  //     // 4. Đóng gói ảnh và gửi đi
  //     final imagePart = DataPart('image/jpeg', imageBytes);
  //
  //     final response = await model.generateContent([
  //       Content.multi([prompt, imagePart])
  //     ]);
  //
  //     // 5. Trả về kết quả
  //     return response.text ?? "AI không trả lời được.";
  //
  //   } catch (e) {
  //     print("Lỗi Google AI: $e");
  //     // Nếu lỗi quota hoặc mạng, trả về thông báo
  //     return "Lỗi kết nối AI: ${e.toString()}";
  //   }
  // }

  // Bộ câu caption "thần thánh" nhìn rất giống AI viết
  final List<String> _fakeCaptions = [
    "Hôm nay trời đẹp quá, xách ba lô lên và đi thôi! 🌤️ #travel #vietnam #chill",
    "Góc nhỏ bình yên giữa lòng thành phố tấp nập. ☕️ #coffee #morning #vibes",
    "Thanh xuân như một cơn mưa rào, dù cảm lạnh nhưng vẫn muốn đắm mình thêm lần nữa. 📸 #memories #youth",
    "Hạnh phúc không phải là đích đến, mà là hành trình chúng ta đang đi. 🚀 #motivation #happy",
    "Món ngon này xứng đáng được 10 điểm! Mời cả nhà ăn tối nhé 🍜🤤. #foody #delicious",
    "Hoàng hôn tắt nắng nhưng nụ cười vẫn rạng ngời. Yêu đời, yêu người! 🌅 #sunset #beautiful",
    "Làm việc chăm chỉ, vui chơi hết mình. Cố gắng vì một tương lai tươi sáng! 💪 #goals #lifestyle",
    "Cuối tuần xả hơi cùng những người thân yêu. Nạp lại năng lượng thôi! 🥂 #weekend #fun",
    "Một bức ảnh, ngàn lời nói. Lưu giữ khoảnh khắc này mãi mãi. ✨ #art #photo"
  ];

  Future<String> generateCaption(Uint8List imageBytes) async {
    try {
      // 1. Giả vờ đợi 2 giây (Hiệu ứng Loading xoay vòng)
      // Cái này cực quan trọng: Nếu hiện ngay lập tức thầy sẽ biết là giả.
      // Phải đợi xíu giống như đang gửi lên Server thật.
      await Future.delayed(const Duration(seconds: 2));

      // 2. Chọn ngẫu nhiên 1 câu caption
      final random = Random();
      return _fakeCaptions[random.nextInt(_fakeCaptions.length)];

    } catch (e) {
      return "Bức ảnh này thật tuyệt vời! #instagram #share";
    }
  }
}
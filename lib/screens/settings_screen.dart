import 'package:flutter/material.dart';
import '../resources/auth_methods.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Cài đặt và hoạt động",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black, // Màu nền tối theo ảnh
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Phần giao diện giả lập các nút Meta (WhatsApp, Threads...) ---
            const Text("Cũng của Meta", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 10),
            _buildMenuRow(Icons.message, "WhatsApp", "Nhắn tin riêng tư..."),
            _buildMenuRow(Icons.alternate_email, "Threads", "Chia sẻ ý tưởng..."),
            _buildMenuRow(Icons.facebook, "Facebook", "Khám phá những thứ..."),

            const Divider(color: Colors.grey), // Đường gạch ngang

            const Spacer(), // Đẩy nút đăng xuất xuống dưới hoặc để nó ở cụm cuối danh sách

            // --- NÚT ĐĂNG XUẤT (QUAN TRỌNG NHẤT) ---
            const Text(
              "Đăng nhập",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 20),

            // Nút Đăng xuất màu đỏ
            InkWell(
              onTap: () async {
                // 1. Gọi hàm đăng xuất từ Firebase
                await AuthMethods().signOut();

                // 2. Chuyển hướng về màn hình đăng nhập
                if (context.mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                }
              },
              child: const Row(
                children: [
                  Text(
                    "Đăng xuất",
                    style: TextStyle(
                      color: Colors.red, // Chữ màu đỏ như trong ảnh
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Đăng xuất khỏi tất cả tài khoản",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget con để vẽ mấy cái dòng WhatsApp, Facebook cho gọn code
  Widget _buildMenuRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 30, color: Colors.white),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
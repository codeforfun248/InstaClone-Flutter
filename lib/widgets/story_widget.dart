import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../resources/firestore_methods.dart';
import '../screens/story_screen.dart';
import '../utils/utils.dart'; // Hàm pickImage

class StoryWidget extends StatelessWidget {
  final String uid;
  final String username;
  final String defaultAvatarUrl;
  final bool isMe;

  const StoryWidget({
    super.key,
    required this.uid,
    required this.username,
    required this.defaultAvatarUrl,
    required this.isMe,
  });

  // 1. HÀM CHỌN ẢNH VÀ ĐĂNG
  void _postStory(BuildContext context) async {
    print("Đang mở thư viện ảnh..."); // <--- Debug: In ra xem hàm có chạy không
    try {
      Uint8List? file = await pickImage(ImageSource.gallery);

      if (file != null) {
        print("Đã chọn ảnh, đang upload..."); // <--- Debug
        // Hiện loading
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đang đăng tin...")));

        String res = await FirestoreMethods().uploadStory(
          "",
          file,
          uid,
          username,
          defaultAvatarUrl,
        );

        if (res == "success") {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã đăng tin thành công!")));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
        }
      } else {
        print("Người dùng hủy chọn ảnh");
      }
    } catch (e) {
      print("Lỗi chọn ảnh: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime yesterday = DateTime.now().subtract(const Duration(hours: 24));

    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('stories')
          .where('uid', isEqualTo: uid)
          .where('datePublished', isGreaterThan: yesterday)
          .orderBy('datePublished', descending: false)
          .snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {

        bool hasStory = false;
        List<Map<String, dynamic>> storiesData = [];

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          hasStory = true;
          storiesData = snapshot.data!.docs.map((e) => e.data() as Map<String, dynamic>).toList();
        }

        // 2. SỰ KIỆN BẤM (GESTURE DETECTOR)
        return GestureDetector(
          onTap: () {
            print("Đã bấm vào StoryWidget"); // <--- Debug

            if (isMe && !hasStory) {
              // TRƯỜNG HỢP 1: Là mình và chưa có story -> ĐĂNG
              _postStory(context);
            } else if (hasStory) {
              // TRƯỜNG HỢP 2: Có story -> XEM
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => StoryScreen(stories: storiesData),
              ));
            } else {
              // TRƯỜNG HỢP 3: Là mình nhưng ĐÃ CÓ story rồi
              // Bạn có thể chọn: Cho đăng tiếp hoặc Cho xem story cũ
              // Tạm thời cho xem story cũ giống Instagram
              if (isMe && hasStory) {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => StoryScreen(stories: storiesData),
                ));
              }
            }
          },
          child: Padding(
            // ... (Phần giao diện UI giữ nguyên)
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: hasStory
                        ? const LinearGradient(
                      colors: [Colors.purple, Colors.orange, Colors.red],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : null,
                    border: hasStory ? null : Border.all(color: Colors.grey),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: NetworkImage(defaultAvatarUrl),
                        ),
                        if (isMe && !hasStory)
                          const Positioned(
                            bottom: 0, right: 0,
                            child: Icon(Icons.add_circle, color: Colors.blue, size: 20),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(username, style: const TextStyle(fontSize: 12, color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }
}
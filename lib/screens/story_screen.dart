import 'package:flutter/material.dart';
import 'package:story_view_plus/story_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../resources/firestore_methods.dart';

class StoryScreen extends StatefulWidget {
  final List<Map<String, dynamic>> stories;
  const StoryScreen({super.key, required this.stories});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final StoryController controller = StoryController();
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    List<StoryItem> storyItems = widget.stories.map((story) {
      return StoryItem.pageImage(
        url: story['storyUrl'],
        controller: controller,
        caption: Text(
          story['description'] ?? "",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            shadows: [Shadow(blurRadius: 10, color: Colors.black)],
          ),
        ),
        duration: const Duration(seconds: 5),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          StoryView(
            storyItems: storyItems,
            controller: controller,
            // --- SỬA LẠI ĐOẠN NÀY ---
            // Thêm tham số 'index' vào hàm callback
            onStoryShow: (StoryItem currentStory, int index) {
              // Dùng index để lấy đúng story đang chiếu trong danh sách
              if (index >= 0 && index < widget.stories.length) {
                String storyId = widget.stories[index]['storyId'];
                // Gọi hàm đánh dấu đã xem
                FirestoreMethods().viewStory(storyId, currentUid);
              }
            },
            // ------------------------
            onComplete: () => Navigator.of(context).pop(),
            onVerticalSwipeComplete: (direction) {
              if (direction == Direction.down) Navigator.of(context).pop();
            },
          ),

          // Nút đóng (X)
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
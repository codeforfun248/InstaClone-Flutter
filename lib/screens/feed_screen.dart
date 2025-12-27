import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:insta_clone/screens/add_post_screen.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../widgets/post_card.dart';
import '../models/user.dart' as model;
import '../providers/user_provider.dart';
import '../resources/firestore_methods.dart';
import '../screens/story_screen.dart';
import '../utils/utils.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    model.User? currentUser = Provider.of<UserProvider>(context).getUser;

    return Scaffold(
      backgroundColor: mobileBackgroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackgroundColor,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AddPostScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add, size: 32),
        ),
        centerTitle: true,
        title: Image.asset('assets/imgs/ins_logo.png', height: 50),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite_border, size: 32),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ==========================================
          // PHẦN 1: DANH SÁCH STORIES (Ngang)
          // ==========================================
          SliverToBoxAdapter(
            child: SizedBox(
              height: 135,
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) return const SizedBox();

                  final currentUid = FirebaseAuth.instance.currentUser!.uid;
                  final otherUsers = snapshot.data!.docs
                      .where((doc) => doc['uid'] != currentUid)
                      .toList();

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 1 + otherUsers.length,
                    itemBuilder: (context, index) {
                      // --- VỊ TRÍ ĐẦU TIÊN: CỦA CHÍNH MÌNH ---
                      if (index == 0) {
                        if (currentUser == null) return const SizedBox(width: 80);
                        return StoryWidget(
                          uid: currentUser.uid,
                          username: "Tin của bạn",
                          defaultAvatarUrl: currentUser.photoUrl ?? "",
                          isMe: true,
                        );
                      }

                      // --- CÁC VỊ TRÍ SAU: NGƯỜI KHÁC ---
                      var userDoc = otherUsers[index - 1];
                      return StoryWidget(
                        uid: userDoc['uid'],
                        username: userDoc['username'],
                        defaultAvatarUrl: userDoc['photoUrl'],
                        isMe: false,
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // ==========================================
          // PHẦN 2: DANH SÁCH BÀI VIẾT (Dọc)
          // ==========================================
          StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .orderBy('datePublished', descending: true)
                .snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(50.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              if (snapshot.hasError) {
                // print(snapshot.error); // Debug lỗi nếu cần
                return const SliverToBoxAdapter(child: Center(child: Text("Lỗi tải dữ liệu")));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SliverToBoxAdapter(child: Center(child: Text("Chưa có bài viết nào")));
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final snap = snapshot.data!.docs[index].data();
                    return PostCard(snap: snap);
                  },
                  childCount: snapshot.data!.docs.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// WIDGET STORY (ĐÃ NÂNG CẤP: CHỌN CAMERA HOẶC THƯ VIỆN)
// ==========================================================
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

  // 1. HÀM HIỂN THỊ HỘP THOẠI LỰA CHỌN
  _showOptions(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Tạo tin mới'),
          children: [
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('📷 Chụp ảnh'),
              onPressed: () {
                Navigator.of(context).pop(); // Đóng hộp thoại
                _postStory(parentContext, ImageSource.camera); // Mở Camera
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('🖼️ Chọn từ thư viện'),
              onPressed: () {
                Navigator.of(context).pop(); // Đóng hộp thoại
                _postStory(parentContext, ImageSource.gallery); // Mở Thư viện
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Hủy', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // 2. HÀM XỬ LÝ ẢNH VÀ UPLOAD (Nhận vào nguồn ảnh source)
  void _postStory(BuildContext context, ImageSource source) async {
    try {
      // Gọi hàm pickImage với source được truyền vào
      Uint8List? file = await pickImage(source);

      if (file != null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đang đăng tin...")));
        }

        String res = await FirestoreMethods().uploadStory(
          "", // Description rỗng
          file,
          uid,
          username,
          defaultAvatarUrl,
        );

        if (res == "success") {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng tin thành công!")));
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
          }
        }
      }
    } catch (e) {
      print("Lỗi Story: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final String currentUid = FirebaseAuth.instance.currentUser!.uid;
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
        bool allSeen = false;
        List<Map<String, dynamic>> storiesData = [];

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          hasStory = true;
          storiesData = snapshot.data!.docs.map((e) => e.data() as Map<String, dynamic>).toList();

          allSeen = storiesData.every((story) {
            List viewers = story['viewers'] ?? [];
            return viewers.contains(currentUid);
          });
        }

        return GestureDetector(
          onTap: () {
            // --- LOGIC BẤM VÀO ---
            if (isMe && !hasStory) {
              // Là mình + Chưa có story -> HIỆN HỘP THOẠI CHỌN
              _showOptions(context);
            } else if (hasStory) {
              // Có story -> Xem
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => StoryScreen(stories: storiesData),
              ));
            } else {
              // Là mình nhưng đã có story -> Có thể chọn xem lại hoặc đăng thêm
              if (isMe) {
                // Nếu muốn cho phép đăng thêm story khi đã có story cũ:
                // _showOptions(context);

                // Hiện tại giữ nguyên logic là xem story cũ:
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => StoryScreen(stories: storiesData),
                ));
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // VIỀN STORY
                    Container(
                      width: 76, height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: !hasStory
                            ? Border.all(color: Colors.grey.withOpacity(0.5), width: 1)
                            : allSeen
                            ? Border.all(color: Colors.grey, width: 1.5)
                            : null,
                        gradient: (hasStory && !allSeen)
                            ? const LinearGradient(
                          colors: [Colors.purple, Colors.orange, Colors.red],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                            : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: mobileBackgroundColor,
                          ),
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.grey.shade800,
                            backgroundImage: NetworkImage(defaultAvatarUrl.isNotEmpty
                                ? defaultAvatarUrl
                                : "https://i.stack.imgur.com/l60Hf.png"),
                          ),
                        ),
                      ),
                    ),

                    // NÚT CỘNG (+)
                    if (isMe && !hasStory)
                      Positioned(
                        bottom: 2, right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(BorderSide(color: mobileBackgroundColor, width: 2))),
                          child: const Icon(Icons.add, color: Colors.white, size: 14),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 70,
                  child: Text(
                    username,
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
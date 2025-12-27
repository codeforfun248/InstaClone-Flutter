import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:insta_clone/screens/add_post_screen.dart';
import '../resources/firestore_methods.dart'; // Import để dùng hàm followUser
import '../resources/storage_methods.dart';
import '../utils/colors.dart'; // Đảm bảo import file màu sắc
import '../utils/utils.dart';
import 'settings_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'chat_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  var userData = {};
  int postLen = 0;
  int followers = 0;
  int following = 0;
  bool isFollowing = false; // Biến kiểm tra trạng thái follow
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getData();
  }

  getData() async {
    setState(() {
      isLoading = true;
    });
    try {
      // 1. Lấy thông tin User
      var userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .get();
      userData = userSnap.data()!;

      // 2. Lấy số lượng Followers / Following
      followers = userData['followers'] != null ? userData['followers'].length : 0;
      following = userData['following'] != null ? userData['following'].length : 0;

      // 3. Kiểm tra xem mình có đang follow người này không
      // (Chỉ kiểm tra nếu đây không phải là profile của chính mình)
      String currentUid = FirebaseAuth.instance.currentUser!.uid;
      if (widget.uid != currentUid) {
        isFollowing = (userData['followers'] as List).contains(currentUid);
      }

      // 4. Lấy số lượng bài viết
      var postSnap = await FirebaseFirestore.instance
          .collection('posts')
          .where('uid', isEqualTo: widget.uid)
          .get();
      postLen = postSnap.docs.length;

      setState(() {});
    } catch (e) {
      print("Lỗi lấy dữ liệu: $e");
    }
    setState(() {
      isLoading = false;
    });
  }

  void selectImage(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Đổi ảnh đại diện'),
          children: [
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Chụp ảnh mới'),
              onPressed: () async {
                Navigator.of(context).pop();
                Uint8List? file = await pickImage(ImageSource.camera);
                if (file != null) updateProfileImage(file);
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Chọn từ thư viện'),
              onPressed: () async {
                Navigator.of(context).pop();
                Uint8List? file = await pickImage(ImageSource.gallery);
                if (file != null) updateProfileImage(file);
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text("Hủy"),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      },
    );
  }

  void updateProfileImage(Uint8List file) async {
    setState(() { isLoading = true; });
    try {
      String photoUrl = await StorageMethods().uploadImageToStorage('profilePics', file, false);
      await FirebaseFirestore.instance.collection('users').doc(widget.uid).update({
        'photoUrl': photoUrl,
      });

      UserProvider userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.refreshUser();

      setState(() {
        userData['photoUrl'] = photoUrl;
        isLoading = false;
      });

      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đổi ảnh thành công!")));

    } catch (e) {
      setState(() { isLoading = false; });
      print(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMe = widget.uid == FirebaseAuth.instance.currentUser!.uid;

    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.black,
          centerTitle: true,
          title: Text(userData['username'] ?? 'User'),
          leading: isMe
              ? IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddPostScreen(),
                ),
              );
            },
          )
              : IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          actions: [
            isMe ? IconButton(
                icon: const Icon(Icons.menu), // Icon 3 chấm dọc
                onPressed: () => isMe
                    ? Navigator.of(context).push(MaterialPageRoute(builder: (c) => const SettingsScreen()))
                    : null
            ) : IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => {}),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: isMe ? () => selectImage(context) : null,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.grey,
                                  backgroundImage: NetworkImage(userData['photoUrl'] ?? 'https://i.stack.imgur.com/l60Hf.png'),
                                  radius: 40,
                                ),
                                if (isMe)
                                  Positioned(
                                    bottom: 0, right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                                      child: const Icon(Icons.add, color: Colors.white, size: 15),
                                    ),
                                  )
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                buildStatColumn(postLen, "bài viết"),
                                buildStatColumn(followers, "người theo dõi"),
                                buildStatColumn(following, "đang theo dõi"),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(top: 15),
                        child: Text(userData['fullName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(userData['bio'] ?? '', style: const TextStyle(fontWeight: FontWeight.w400)),
                      ),

                      // --- NÚT ACTION (EDIT / FOLLOW / CHAT) ---
                      Padding(
                        padding: const EdgeInsets.only(top: 15.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // NÚT CHÍNH (Chiếm nhiều diện tích nhất)
                            Expanded(
                              child: isMe
                                  ? FollowButton(
                                text: 'Chỉnh sửa trang cá nhân',
                                backgroundColor: Colors.black,
                                textColor: Colors.white,
                                borderColor: Colors.grey,
                                function: () {},
                              )
                                  : isFollowing
                                  ? FollowButton(
                                text: 'Đang theo dõi',
                                backgroundColor: Colors.white,
                                textColor: Colors.black,
                                borderColor: Colors.grey,
                                function: () async {
                                  // XỬ LÝ UNFOLLOW
                                  await FirestoreMethods().followUser(
                                    FirebaseAuth.instance.currentUser!.uid,
                                    userData['uid'],
                                  );
                                  setState(() {
                                    isFollowing = false;
                                    followers--;
                                  });
                                },
                              )
                                  : FollowButton(
                                text: 'Theo dõi',
                                backgroundColor: Colors.blue,
                                textColor: Colors.white,
                                borderColor: Colors.blue,
                                function: () async {
                                  // XỬ LÝ FOLLOW
                                  await FirestoreMethods().followUser(
                                    FirebaseAuth.instance.currentUser!.uid,
                                    userData['uid'],
                                  );
                                  setState(() {
                                    isFollowing = true;
                                    followers++;
                                  });
                                },
                              ),
                            ),

                            // NẾU KHÔNG PHẢI LÀ MÌNH -> HIỆN THÊM NÚT NHẮN TIN
                            if (!isMe)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: FollowButton(
                                    text: 'Nhắn tin',
                                    backgroundColor: Colors.grey[900]!, // Màu xám tối
                                    textColor: Colors.white,
                                    borderColor: Colors.grey[900]!,
                                    function: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => ChatScreen(
                                            receiverUid: widget.uid,
                                            receiverName: userData['username'],
                                            receiverPhotoUrl: userData['photoUrl'],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ];
          },
          body: Column(
            children: [
              const TabBar(
                indicatorColor: Colors.white,
                indicatorWeight: 1,
                tabs: [
                  Tab(icon: Icon(Icons.grid_on, color: Colors.white)),
                  Tab(icon: Icon(Icons.video_library, color: Colors.white)),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    StreamBuilder(
                      stream: FirebaseFirestore.instance
                          .collection('posts')
                          .where('uid', isEqualTo: widget.uid)
                          .orderBy('datePublished', descending: true)
                          .snapshots(),
                      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return const Center(child: Text("Lỗi tải dữ liệu", style: TextStyle(color: Colors.white)));
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(child: Text("Chưa có bài viết nào", style: TextStyle(color: Colors.white)));
                        }

                        return GridView.builder(
                          itemCount: snapshot.data!.docs.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 2,
                            mainAxisSpacing: 2,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, index) {
                            DocumentSnapshot snap = snapshot.data!.docs[index];
                            return Image.network(
                              snap['postUrl'],
                              fit: BoxFit.cover,
                            );
                          },
                        );
                      },
                    ),
                    const Center(
                      child: Text("Chưa có Reels nào", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Column buildStatColumn(int num, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(num.toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Container(
          margin: const EdgeInsets.only(top: 4),
          child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.grey)),
        ),
      ],
    );
  }
}

// ==========================================
// WIDGET NÚT FOLLOW / EDIT PROFILE
// ==========================================
class FollowButton extends StatelessWidget {
  final Function()? function;
  final Color backgroundColor;
  final Color borderColor;
  final String text;
  final Color textColor;

  const FollowButton({
    super.key,
    required this.backgroundColor,
    required this.borderColor,
    required this.text,
    required this.textColor,
    this.function,
  });


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 2),
      child: TextButton(
        onPressed: function,
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(5),
          ),
          alignment: Alignment.center,
          width: double.infinity, // Cho nút tự giãn theo chiều ngang
          height: 34,
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
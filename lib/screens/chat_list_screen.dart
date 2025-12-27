import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'chat_screen.dart'; // Import màn hình chat chi tiết đã làm ở bước trước
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/user.dart' as model; // Đặt bí danh là 'model'

class ChatListScreen extends StatefulWidget {
  // 1. Nhận UID từ bên ngoài truyền vào
  final String uid;
  const ChatListScreen({super.key, required this.uid});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final model.User? user = Provider.of<UserProvider>(context).getUser;

    // Nếu user chưa load xong (null) thì hiển thị loading tráng lỗi
    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final model.User? currentUser = Provider.of<UserProvider>(context).getUser;
    return Scaffold(
      backgroundColor: Colors.black, // Nền đen giống ảnh
      appBar: AppBar(
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
        centerTitle: true,
        elevation: 0,
        title:  Text(
          user.username, // Thay bằng username lấy từ Provider nếu muốn
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_square, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. THANH TÌM KIẾM
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.grey[900], // Màu xám đậm
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  children: [
                    SizedBox(width: 15),
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 10),
                    Text(
                      "Tìm kiếm hoặc hỏi Meta AI",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    )
                  ],
                ),
              ),
            ),

            // 2. DANH SÁCH NOTES (Hàng ngang)
        SizedBox(
          height: 110,
          child: StreamBuilder(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox(); // Hoặc loading widget

              // 1. LẤY DỮ LIỆU & LỌC DANH SÁCH (Bỏ bản thân ra khỏi list người khác)
              var allUsers = (snapshot.data! as dynamic).docs;
              var otherUsers = allUsers.where((doc) => doc['uid'] != currentUid).toList();

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                // Tổng số item = List người khác + 1 (cho bản thân mình ở đầu)
                itemCount: otherUsers.length + 1,
                itemBuilder: (context, index) {

                  // ====================================================
                  // TRƯỜNG HỢP 1: VỊ TRÍ ĐẦU TIÊN (INDEX 0) -> LÀ MÌNH
                  // ====================================================
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 18),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 38,
                                backgroundColor: Colors.grey,
                                // Avatar của mình
                                backgroundImage: NetworkImage(currentUser?.photoUrl ?? "https://i.stack.imgur.com/l60Hf.png"),
                              ),
                              // Bong bóng Note
                              Positioned(
                                top: -10,
                                right: 0,
                                left: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Text(
                                    "Ghi chú...",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              // Icon dấu cộng
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                      color: Colors.black,
                                      shape: BoxShape.circle
                                  ),
                                  child: const Icon(Icons.add_circle, color: Colors.white, size: 20),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Ghi chú của bạn",
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          )
                        ],
                      ),
                    );
                  }

                  // ====================================================
                  // TRƯỜNG HỢP 2: CÁC VỊ TRÍ SAU -> LÀ NGƯỜI KHÁC
                  // ====================================================
                  // Lưu ý: Phải dùng index - 1 vì index 0 đã là mình rồi
                  var user = otherUsers[index - 1];

                  // BỌC GESTURE DETECTOR ĐỂ BẤM VÀO CHUYỂN TRANG
                  return GestureDetector(
                    onTap: () {
                      // Chuyển sang màn hình chat với user này
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            receiverUid: user['uid'],
                            receiverName: user['username'],
                            receiverPhotoUrl: user['photoUrl'],
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 18),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 38,
                                backgroundImage: NetworkImage(user['photoUrl']),
                              ),
                              // Bong bóng Note giả lập của người khác
                              Positioned(
                                top: -10,
                                right: 0,
                                left: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Text(
                                    "Hi!",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            user['username'],
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

            // 3. TAB LỰA CHỌN (Tin nhắn / Đang chờ)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Tin nhắn", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("Tin nhắn đang chờ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),

            StreamBuilder(
              // 1. Query: Lấy tất cả phòng chat mà 'participants' CÓ CHỨA currentUid
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .where('participants', arrayContains: currentUid)
                  .orderBy('lastMessageTime', descending: true) // Sắp xếp tin mới nhất lên đầu
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("Chưa có tin nhắn nào", style: TextStyle(color: Colors.white)),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var chatDoc = snapshot.data!.docs[index];

                    // 2. Tìm UID của người kia trong mảng participants
                    List participants = chatDoc['participants'];
                    // Lấy ra cái ID nào KHÔNG PHẢI là currentUid
                    String otherUid = participants.firstWhere((id) => id != currentUid, orElse: () => "");

                    // 3. Gọi thêm 1 luồng dữ liệu để lấy Avatar + Tên của người kia
                    return FutureBuilder(
                      future: FirebaseFirestore.instance.collection('users').doc(otherUid).get(),
                      builder: (context, userSnapshot) {
                        if (!userSnapshot.hasData) {
                          // Trong lúc chờ load tên người kia, hiển thị khung xương tạm
                          return const ListTile(title: Text("Đang tải...", style: TextStyle(color: Colors.grey)));
                        }

                        var userData = userSnapshot.data!.data() as Map<String, dynamic>;

                        return ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  receiverUid: userData['uid'],
                                  receiverName: userData['username'],
                                  receiverPhotoUrl: userData['photoUrl'],
                                ),
                              ),
                            );
                          },
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: CircleAvatar(
                            radius: 26,
                            backgroundImage: NetworkImage(userData['photoUrl']),
                          ),
                          title: Text(
                            userData['username'],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                          ),
                          subtitle: Row(
                            children: [

                              // Hiển thị tin nhắn cuối cùng (Lấy từ chatDoc - vỏ ngoài)
                              Expanded(
                                child: Text(
                                  "${chatDoc['lastSenderId'] == currentUid ? "Bạn: " : ""}${chatDoc['lastMessage']}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    // Nếu người gửi cuối không phải là mình -> In đậm (Giả lập chưa đọc)
                                      color: chatDoc['lastSenderId'] != currentUid ? Colors.white : Colors.grey,
                                      fontWeight: chatDoc['lastSenderId'] != currentUid ? FontWeight.bold : FontWeight.normal
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
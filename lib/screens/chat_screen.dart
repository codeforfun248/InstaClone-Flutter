import 'dart:typed_data'; // Cần import để xử lý ảnh
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Cần import để chọn ảnh
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/user.dart' as model;
import '../providers/user_provider.dart';
import '../resources/firestore_methods.dart';
import '../utils/colors.dart';
import '../utils/utils.dart'; // Import hàm pickImage
import 'call_screen.dart';

class ChatScreen extends StatefulWidget {
  final String receiverUid;
  final String receiverName;
  final String receiverPhotoUrl;

  const ChatScreen({
    super.key,
    required this.receiverUid,
    required this.receiverName,
    required this.receiverPhotoUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  // 1. Hàm gửi tin nhắn văn bản (Updated: dùng named parameters)
  void sendMessage(String currentUid, String userPhoto) async {
    if (_messageController.text.isNotEmpty) {
      await FirestoreMethods().sendMessage(
        text: _messageController.text,
        currentUid: currentUid,
        receiverUid: widget.receiverUid,
        currentUserAvatarUrl: userPhoto,
      );
      _messageController.clear();
    }
  }

  // 2. Hàm chọn ảnh và gửi (Mới thêm)
  void _selectAndSendImage(String currentUid, String userPhoto) async {
    Uint8List? file = await pickImage(ImageSource.gallery);
    if (file != null) {
      // Gọi hàm gửi ảnh trong FirestoreMethods
      await FirestoreMethods().sendImageMessage(
        file,
        currentUid,
        widget.receiverUid,
        userPhoto,
      );
    }
  }

  // Hàm hiển thị hộp thoại xóa tin nhắn
  void _showDeleteDialog(BuildContext context, String chatRoomId, String messageId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Gỡ tin nhắn?"),
        content: const Text("Bạn có chắc muốn gỡ tin nhắn này không? Hành động này không thể hoàn tác."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop(); // Đóng hộp thoại trước
              // Gọi hàm xóa từ FirestoreMethods
              await FirestoreMethods().deleteMessage(chatRoomId, messageId);
            },
            child: const Text("Gỡ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model.User? user = Provider.of<UserProvider>(context).getUser;

    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    List<String> ids = [user.uid, widget.receiverUid];
    ids.sort();
    String chatRoomId = ids.join("_");

    return Scaffold(
      backgroundColor: mobileBackgroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackgroundColor,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.receiverPhotoUrl),
              radius: 16,
            ),
            const SizedBox(width: 10),
            Text(widget.receiverName, style: const TextStyle(fontSize: 16)),
          ],
        ),
        // --- ĐÃ SỬA: actions nằm TRONG AppBar ---
        actions: [
          // 1. NÚT GỌI THOẠI (Voice)
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.white),
            onPressed: () {
              List<String> ids = [user.uid, widget.receiverUid];
              ids.sort();
              String chatRoomId = ids.join("_");

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CallPage(
                    callID: chatRoomId,
                    userID: user.uid,
                    userName: user.username,
                    isVideoCall: false, // Gọi tiếng
                  ),
                ),
              );
            },
          ),

          // 2. NÚT GỌI VIDEO
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.white),
            onPressed: () {
              List<String> ids = [user.uid, widget.receiverUid];
              ids.sort();
              String chatRoomId = ids.join("_");

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CallPage(
                    callID: chatRoomId,
                    userID: user.uid,
                    userName: user.username,
                    isVideoCall: true, // Gọi hình
                  ),
                ),
              );
            },
          ),
        ],
        // ----------------------------------------
      ), // <--- Dấu đóng AppBar nằm ở đây mới đúng

      body: Column(
        children: [
          // --- DANH SÁCH TIN NHẮN ---
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(chatRoomId)
                  .collection('messages')
                  .orderBy('datePublished', descending: true)
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Lỗi tải tin nhắn"));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Hãy bắt đầu cuộc trò chuyện!", style: TextStyle(color: Colors.grey)));
                }

                return ListView(
                  reverse: true,
                  children: snapshot.data!.docs.map((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    String messageId = doc.id;
                    bool isMe = data['senderId'] == user.uid;
                    String type = data['type'] ?? 'text';

                    return Container(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: Column(
                        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onLongPress: () {
                              if (isMe) {
                                _showDeleteDialog(context, chatRoomId, messageId);
                              }
                            },
                            child: type == 'text'
                                ? Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                              decoration: BoxDecoration(
                                color: isMe ? Colors.blue : Colors.grey[800],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                data['text'],
                                style: const TextStyle(color: Colors.white, fontSize: 16),
                              ),
                            )
                                : Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              height: 200,
                              width: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.grey.shade800),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.network(
                                  data['text'],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 4, right: 4, left: 4),
                            child: Text(
                              DateFormat.Hm().format((data['datePublished'] as Timestamp).toDate()),
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          )
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          // --- Ô NHẬP TIN NHẮN ---
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: mobileBackgroundColor,
                border: Border(top: BorderSide(color: Colors.grey.shade800)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _selectAndSendImage(user.uid, user.photoUrl ?? ""),
                    icon: const Icon(Icons.image, color: Colors.white, size: 28),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                          hintText: "Nhắn tin...",
                          hintStyle: const TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none
                          ),
                          filled: true,
                          fillColor: Colors.grey[900],
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => sendMessage(user.uid, user.photoUrl ?? ""),
                    icon: const Icon(Icons.send, color: Colors.blue, size: 28),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );;
  }
}
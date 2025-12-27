import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/post.dart';
import 'storage_methods.dart';
import '../models/message.dart'; // Import model vừa tạo
import 'package:uuid/uuid.dart';

class FirestoreMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hàm upload bài viết
  Future<String> uploadPost(
      String description,
      Uint8List file,
      String uid,
      String username,
      String profImage,
      ) async {
    String res = "Some error occurred";
    try {
      // 1. Upload ảnh lên Storage trước, lấy về URL
      String photoUrl = await StorageMethods().uploadImageToStorage('posts', file, true);
      print("ẢNH ĐÃ UP LÊN ĐÂY: $photoUrl"); // <--- Thêm dòng này
      // 2. Tạo ID ngẫu nhiên cho bài viết
      String postId = const Uuid().v1();

      // 3. Tạo đối tượng Post theo khuôn mẫu
      Post post = Post(
        description: description,
        uid: uid,
        username: username,
        postId: postId,
        datePublished: DateTime.now(),
        postUrl: photoUrl,
        profImage: profImage,
        likes: [],
      );

      // 4. Lưu dữ liệu lên Firestore
      await _firestore.collection('posts').doc(postId).set(post.toJson());

      res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }


  // Hàm Like bài viết
  Future<void> likePost(String postId, String uid, List likes) async {
    try {
      // Kiểm tra xem UID đã có trong danh sách likes chưa
      if (likes.contains(uid)) {
        // Nếu có rồi -> Đang like -> Bấm cái nữa là UNLIKE (Xóa khỏi mảng)
        await _firestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayRemove([uid]),
        });
      } else {
        // Nếu chưa có -> Chưa like -> Bấm cái là LIKE (Thêm vào mảng)
        await _firestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayUnion([uid]),
        });
      }
    } catch (e) {
      print("Lỗi like: ${e.toString()}");
    }
  }



  Future<void> followUser(String uid, String followId) async {
    try {
      DocumentSnapshot snap = await _firestore.collection('users').doc(uid).get();
      List following = (snap.data()! as dynamic)['following'];

      if (following.contains(followId)) {
        // TRƯỜNG HỢP 1: ĐÃ FOLLOW -> Bấm cái nữa là UNFOLLOW
        // 1. Xóa followId khỏi danh sách following của mình
        await _firestore.collection('users').doc(uid).update({
          'following': FieldValue.arrayRemove([followId])
        });
        // 2. Xóa uid của mình khỏi danh sách followers của họ
        await _firestore.collection('users').doc(followId).update({
          'followers': FieldValue.arrayRemove([uid])
        });
      } else {
        // TRƯỜNG HỢP 2: CHƯA FOLLOW -> Bấm là FOLLOW
        // 1. Thêm followId vào danh sách following của mình
        await _firestore.collection('users').doc(uid).update({
          'following': FieldValue.arrayUnion([followId])
        });
        // 2. Thêm uid của mình vào danh sách followers của họ
        await _firestore.collection('users').doc(followId).update({
          'followers': FieldValue.arrayUnion([uid])
        });
      }
    } catch (e) {
      print(e.toString());
    }
  }

  Future<String> uploadStory(
      String description,
      Uint8List file,
      String uid,
      String username,
      String photoUrl,
      ) async {
    String res = "Some error occurred";
    try {
      // 1. Upload ảnh lên Storage (Folder 'stories')
      String photoUrl = await StorageMethods().uploadImageToStorage('stories', file, true);

      String storyId = const Uuid().v1(); // Cần import uuid

      // 2. Tạo object Story
      // Lưu ý: datePublished là lúc này
      Map<String, dynamic> storyData = {
        'storyId': storyId,
        'uid': uid,
        'username': username,
        'photoUrl': photoUrl, // Avatar người đăng
        'storyUrl': photoUrl, // Ảnh story
        'description': description,
        'datePublished': DateTime.now(),
        'viewers': [],
      };

      // 3. Lưu vào Firestore
      await _firestore.collection('stories').doc(storyId).set(storyData);
      res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }

  // --- THÊM HÀM NÀY VÀO CUỐI CLASS ---
  Future<void> viewStory(String storyId, String uid) async {
    try {
      await _firestore.collection('stories').doc(storyId).update({
        'viewers': FieldValue.arrayUnion([uid]), // Thêm UID vào danh sách đã xem
      });
    } catch (e) {
      print("Lỗi viewStory: ${e.toString()}");
    }
  }

  // 1. Hàm gửi tin nhắn CHUNG (Xử lý cả Text và Image)
  Future<void> sendMessage({
    required String text,          // Nội dung (Nếu là ảnh thì đây là URL ảnh)
    required String currentUid,    // Người gửi
    required String receiverUid,   // Người nhận
    required String currentUserAvatarUrl, // Avatar người gửi
    String type = 'text',          // Loại tin nhắn: 'text' hoặc 'image'
  }) async {
    try {
      if (text.isNotEmpty) {
        // Tạo Chat Room ID (Sắp xếp để A nhắn B giống B nhắn A)
        List<String> ids = [currentUid, receiverUid];
        ids.sort();
        String chatRoomId = ids.join("_");

        String messageId = const Uuid().v1();

        // Tạo Model Message
        Message message = Message(
          senderId: currentUid,
          receiverId: receiverUid,
          text: text,
          type: type, // Lưu loại tin nhắn
          datePublished: DateTime.now(),
          photoUrl: currentUserAvatarUrl,
        );

        // Lưu vào Sub-collection messages
        await _firestore
            .collection('chats')
            .doc(chatRoomId)
            .collection('messages')
            .doc(messageId)
            .set(message.toJson());

        // Cập nhật thông tin vỏ ngoài (Để hiển thị ở danh sách chat)
        String lastMessageContent = type == 'image' ? '📷 Đã gửi một ảnh' : text;

        await _firestore.collection('chats').doc(chatRoomId).set({
          'participants': [currentUid, receiverUid],
          'lastMessage': lastMessageContent, // Hiển thị "Đã gửi ảnh" nếu là ảnh
          'lastMessageTime': DateTime.now(),
          'lastSenderId': currentUid,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      print("Lỗi gửi tin nhắn: ${e.toString()}");
    }
  }

  // 2. Hàm gửi ẢNH (Upload ảnh -> Lấy URL -> Gọi hàm sendMessage)
  Future<void> sendImageMessage(
      Uint8List file,             // File ảnh gốc
      String currentUid,          // Người gửi
      String receiverUid,         // Người nhận
      String currentUserAvatarUrl // Avatar người gửi
      ) async {
    try {
      // Tính toán lại Chat ID để tạo đường dẫn lưu ảnh cho gọn
      List<String> ids = [currentUid, receiverUid];
      ids.sort();
      String chatRoomId = ids.join("_");

      // 1. Upload ảnh lên Storage
      // Path: chat_images / chatRoomId / randomName
      String photoUrl = await StorageMethods().uploadImageToStorage(
          'chat_images/$chatRoomId',
          file,
          true // Dùng true để tạo tên file ngẫu nhiên (uuid)
      );

      // 2. Gọi hàm gửi tin nhắn với type = 'image'
      await sendMessage(
        text: photoUrl, // Nội dung bây giờ là Link ảnh
        currentUid: currentUid,
        receiverUid: receiverUid,
        currentUserAvatarUrl: currentUserAvatarUrl,
        type: 'image', // Đánh dấu là ảnh
      );
    } catch (e) {
      print("Lỗi gửi ảnh: ${e.toString()}");
    }
  }


  Future<void> deleteMessage(String chatRoomId, String messageId) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      print("Lỗi xóa tin nhắn: ${e.toString()}");
    }
  }

  // 1. HÀM XÓA BÀI VIẾT
  Future<String> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // 2. HÀM CẬP NHẬT (SỬA) CAPTION
  Future<String> updatePost(String postId, String newDescription) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'description': newDescription,
      });
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

}
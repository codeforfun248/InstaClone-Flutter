import 'package:firebase_auth/firebase_auth.dart'; // <--- 1. Thêm import này
import 'package:flutter/material.dart';
import '../screens/feed_screen.dart';
import '../screens/add_post_screen.dart';
import '../screens/profile_screen.dart';

const webScreenSize = 600;

// 2. Xóa chữ 'const' ở khai báo list (nếu có) và trước các Widget
List<Widget> homeScreenItems = [ // Đổi từ final thành List<Widget> để rõ ràng hơn, bỏ 'const' nếu có
  const FeedScreen(),
  const Center(child: Text('Search Screen')),
  const AddPostScreen(),
  const Center(child: Text('Notification Screen')),

  // 3. Sửa dòng này: Bỏ 'const' và thêm 'uid:'
  ProfileScreen(
    uid: FirebaseAuth.instance.currentUser!.uid,
  ),
];
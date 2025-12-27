import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hàm đăng ký user (Đã cập nhật)
  // Trong class AuthMethods
  Future<String> signUpUser({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    String res = "Some error occurred";
    try {
      if (email.isNotEmpty && password.isNotEmpty && username.isNotEmpty && fullName.isNotEmpty) {

        print("1. Bắt đầu tạo User Auth..."); // <--- LOG 1
        // Đăng ký user auth
        UserCredential cred = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        print("2. Tạo User Auth xong! UID: ${cred.user!.uid}"); // <--- LOG 2

        print("3. Bắt đầu lưu vào Firestore..."); // <--- LOG 3
        // Lưu thông tin vào Firestore
        await _firestore.collection('users').doc(cred.user!.uid).set({
          'username': username,
          'uid': cred.user!.uid,
          'email': email,
          'fullName': fullName,
          'bio': '',
          'followers': [],
          'following': [],
          'photoUrl': 'https://i.stack.imgur.com/l60Hf.png', // Nếu chưa có ảnh thì để rỗng
        });
        print("4. Lưu Firestore xong!"); // <--- LOG 4

        res = "success";
      } else {
        res = "Please enter all the fields";
      }
    } catch (err) {
      print("❌ LỖI Ở ĐÂU ĐÓ: ${err.toString()}"); // <--- IN LỖI RA
      res = err.toString();
    }
    return res;
  }

  // Hàm đăng nhập user
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    String res = "Some error occurred";
    try {
      if (email.isNotEmpty && password.isNotEmpty) {
        // Đăng nhập với Firebase Auth
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        res = "success";
      } else {
        res = "Please enter all the fields";
      }
    } catch (err) {
      // Trả về lỗi cụ thể từ Firebase (ví dụ: sai mật khẩu, không tìm thấy email)
      res = err.toString();
    }
    return res;
  }

  // Hàm Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<String> resetPassword({required String email}) async {
    String res = "Có lỗi xảy ra";
    try {
      if (email.isNotEmpty) {
        // Hàm có sẵn của Firebase để gửi email reset
        await _auth.sendPasswordResetEmail(email: email);
        res = "success";
      } else {
        res = "Vui lòng nhập email";
      }
    } catch (err) {
      if (err.toString().contains('user-not-found')) {
        res = "Email này chưa đăng ký tài khoản";
      } else if (err.toString().contains('invalid-email')) {
        res = "Email không hợp lệ";
      } else {
        res = err.toString();
      }
    }
    return res;
  }
}
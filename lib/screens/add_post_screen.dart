import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../resources/firestore_methods.dart';
import '../utils/colors.dart';
import '../utils/utils.dart';
import '../resources/gemini_methods.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  Uint8List? _file; // Biến lưu ảnh đã chọn
  final TextEditingController _descriptionController = TextEditingController();
  bool _isLoading = false; // Biến trạng thái loading khi đang upload
  bool _isGeneratingAI = false;

  // Hàm gọi AI
  void _generateCaptionWithAI() async {
    if (_file == null) return; // _file là biến chứa ảnh bạn đã chụp/chọn

    setState(() {
      _isGeneratingAI = true;
    });

    // Gọi hàm bên file gemini_methods
    String caption = await GeminiMethods().generateCaption(_file!);

    setState(() {
      _descriptionController.text = caption; // Tự động điền vào ô nhập
      _isGeneratingAI = false;
    });
  }


  // Hàm chọn ảnh -> Hiện hộp thoại chọn Chụp ảnh hay Lấy từ thư viện
  _selectImage(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Create a Post'),
          children: [
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Take a photo'),
              onPressed: () async {
                Navigator.of(context).pop();
                Uint8List file = await pickImage(ImageSource.camera);
                setState(() { _file = file; });
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Choose from gallery'),
              onPressed: () async {
                Navigator.of(context).pop();
                Uint8List file = await pickImage(ImageSource.gallery);
                setState(() { _file = file; });
              },
            ),
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  // Hàm đăng bài
  void postImage(String uid, String username, String profImage) async {
    setState(() { _isLoading = true; });

    try {
      String res = await FirestoreMethods().uploadPost(
        _descriptionController.text,
        _file!,
        uid,
        username,
        profImage,
      );

      if (res == "success") {
        setState(() { _isLoading = false; });
        if (context.mounted) showSnackBar('Posted!', context);
        clearImage(); // Xóa ảnh để quay về trạng thái ban đầu
      } else {
        setState(() { _isLoading = false; });
        if (context.mounted) showSnackBar(res, context);
      }
    } catch (e) {
      setState(() { _isLoading = false; });
      showSnackBar(e.toString(), context);
    }
  }

  // Hàm xóa ảnh (Hủy đăng)
  void clearImage() {
    setState(() {
      _file = null;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _descriptionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // --- THÊM DÒNG NÀY VÀO ĐẦU TIÊN CỦA HÀM BUILD ---
    final UserProvider userProvider = Provider.of<UserProvider>(context);
    // 2. Lấy object User ra (Lưu ý dấu ? vì nó có thể null)
    final user = userProvider.getUser;

    // 3. QUAN TRỌNG: Kiểm tra nếu user chưa load xong thì hiện vòng xoay
    // Điều này giúp tránh lỗi null ở bên dưới
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // TRƯỜNG HỢP 1: Chưa chọn ảnh -> Hiện Scaffold có nút Back và nút Upload
    if (_file == null) {
      return Scaffold(
        backgroundColor: mobileBackgroundColor,
        appBar: AppBar(
          backgroundColor: mobileBackgroundColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            // Quay lại màn hình trước đó (ProfileScreen)
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text("Tạo bài viết mới"),
        ),
        body: Center(
          child: IconButton(
            icon: const Icon(Icons.upload, size: 50),
            onPressed: () => _selectImage(context),
          ),
        ),
      );
    }

    // TRƯỜNG HỢP 2: Đã chọn ảnh -> Hiện giao diện soạn bài (Giữ nguyên logic cũ)
    return Scaffold(
      appBar: AppBar(
        backgroundColor: mobileBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          // Nếu đang ở màn hình soạn bài mà bấm back -> Hủy ảnh, quay về trạng thái upload
          onPressed: clearImage,
        ),
        title: const Text('Post to'),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: () => postImage(
              user!.uid,
              user.username,
              user.photoUrl,
            ),
            child: const Text(
              'Post',
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          _isLoading
              ? const LinearProgressIndicator()
              : const Padding(padding: EdgeInsets.only(top: 0)),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(user.photoUrl),
              ),
              SizedBox(width: 10,), // Khoảng cách

              // Phần nhập liệu + Nút AI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Ô nhập liệu cũ của bạn
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        hintText: "Viết chú thích...",
                        border: InputBorder.none,
                      ),
                      maxLines: 8,
                    ),

                    // 2. Nút bấm AI (Thêm mới)
                    Align(
                      alignment: Alignment.centerRight,
                      child: _isGeneratingAI
                          ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)
                      )
                          : TextButton.icon(
                        onPressed: _generateCaptionWithAI,
                        icon: const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 20),
                        label: const Text(
                          "AI Viết hộ",
                          style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.purple.withOpacity(0.1),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              // Ảnh preview bên phải (giữ nguyên code cũ của bạn)
              SizedBox(
                height: 45,
                width: 45,
                child: AspectRatio(
                  aspectRatio: 487 / 451,
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: MemoryImage(_file!),
                        fit: BoxFit.fill,
                        alignment: FractionalOffset.topCenter,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
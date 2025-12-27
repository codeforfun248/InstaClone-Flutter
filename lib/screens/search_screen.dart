import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  bool isShowUsers = false; // Biến kiểm soát: false = ẩn, true = hiện kết quả

  @override
  void dispose() {
    super.dispose();
    searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mobileBackgroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackgroundColor,
        automaticallyImplyLeading: false,
        title: TextFormField(
          controller: searchController,
          decoration: InputDecoration(
            labelText: 'Tìm kiếm người dùng...',
            labelStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[900],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
          ),
          style: const TextStyle(color: Colors.white),
          // Khi nhấn Enter trên bàn phím
          onFieldSubmitted: (String _) {
            setState(() {
              // Nếu ô nhập không rỗng thì mới hiện kết quả
              if (searchController.text.isNotEmpty) {
                isShowUsers = true;
              }
            });
          },
        ),
      ),
      // LOGIC HIỂN THỊ CHÍNH
      body: isShowUsers
          ? FutureBuilder(
        // Lấy toàn bộ user để lọc (Phù hợp cho đồ án/app nhỏ)
        future: FirebaseFirestore.instance.collection('users').get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- LỌC DỮ LIỆU TẠI ĐÂY (CLIENT-SIDE FILTER) ---
          // Tìm xem từ khóa có nằm trong username HOẶC fullName không
          // Chuyển về chữ thường (toLowerCase) để tìm không phân biệt hoa thường
          final String keyword = searchController.text.toLowerCase();

          var searchResults = (snapshot.data! as dynamic).docs.where((doc) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
            String username = data['username'].toString().toLowerCase();

            // Kiểm tra fullName (Nếu ko có field này thì để chuỗi rỗng)
            String fullName = data.containsKey('fullName')
                ? data['fullName'].toString().toLowerCase()
                : "";

            return username.contains(keyword) || fullName.contains(keyword);
          }).toList();
          // ------------------------------------------------

          // Nếu lọc xong mà không có ai
          if (searchResults.isEmpty) {
            return const Center(
              child: Text("Không tìm thấy người dùng nào", style: TextStyle(color: Colors.grey)),
            );
          }

          return ListView.builder(
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              var userSnap = searchResults[index];

              return ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      uid: userSnap['uid'],
                    ),
                  ),
                ),
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(
                    userSnap['photoUrl'] ?? 'https://i.stack.imgur.com/l60Hf.png',
                  ),
                  radius: 16,
                ),
                title: Text(
                  userSnap['username'],
                  style: const TextStyle(color: Colors.white),
                ),
                // Hiển thị thêm tên thật bên dưới để biết tại sao tìm ra
                subtitle: Text(
                  userSnap.data().containsKey('fullName') ? userSnap['fullName'] : "",
                  style: const TextStyle(color: Colors.grey),
                ),
              );
            },
          );
        },
      )
          :
      // KHI CHƯA SEARCH -> HIỂN THỊ MÀN HÌNH TRỐNG (Hoặc icon gợi ý)
      const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 100, color: Colors.grey),
            SizedBox(height: 10),
            Text("Nhập tên để tìm kiếm", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:insta_clone/screens/add_post_screen.dart';
import 'package:insta_clone/screens/chat_list_screen.dart';
import 'package:insta_clone/screens/feed_screen.dart';
import 'package:insta_clone/screens/profile_screen.dart';
import 'package:insta_clone/screens/reels_screen.dart';
import 'package:insta_clone/screens/search_screen.dart';
import '../utils/colors.dart';
import '../utils/global_variables.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MobileScreenLayout extends StatefulWidget {
  const MobileScreenLayout({super.key});

  @override
  State<MobileScreenLayout> createState() => _MobileScreenLayoutState();


}

class _MobileScreenLayoutState extends State<MobileScreenLayout> {
  int _page = 0;
  late PageController pageController;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    addData(); // <--- GỌI HÀM NÀY
  }

  addData() async {
    UserProvider _userProvider = Provider.of<UserProvider>(context, listen: false);
    await _userProvider.refreshUser();
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
  }

  // Hàm xử lý khi chuyển trang bằng cách vuốt hoặc bấm code
  void onPageChanged(int page) {
    setState(() {
      _page = page;
    });
  }

  // Hàm xử lý khi bấm vào icon trên thanh điều hướng
  void navigationTapped(int page) {
    // jumpToPage: Chuyển trang ngay lập tức (không có hiệu ứng trượt) -> Giống Instagram
    pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    // 1. LẤY UID HIỆN TẠI TRỰC TIẾP TRONG BUILD
    // Để đảm bảo luôn lấy UID của người đang đăng nhập
    final String currentUid = FirebaseAuth.instance.currentUser!.uid;

    // 2. KHAI BÁO LIST SCREEN NGAY TẠI ĐÂY (hoặc dùng getter)
    // Mỗi lần user login, widget này build lại, list này sẽ được tạo mới với UID mới
    List<Widget> homeScreenItems = [
      const FeedScreen(),
      const ReelsScreen(),
      ChatListScreen(uid: currentUid),
      const SearchScreen(),// Hoặc màn hình thông báo
      ProfileScreen(uid: currentUid), // <--- FIX: UID luôn tươi mới
    ];
    return Scaffold(
      body: PageView(
        controller: pageController,
        onPageChanged: onPageChanged,
        physics: const NeverScrollableScrollPhysics(), // Không cho vuốt ngang để chuyển tab (Giống Instagram chuẩn)
        children: homeScreenItems,
      ),
      bottomNavigationBar: CupertinoTabBar(
        backgroundColor: mobileBackgroundColor,
        items: [
          // 1. Home
          BottomNavigationBarItem(
            icon: Icon(Icons.home, color: _page == 0 ? primaryColor : secondaryColor),
            label: '',
            backgroundColor: primaryColor,
          ),


          // 4. Reels (Icon phim/video)

          BottomNavigationBarItem(
            icon: Icon(Icons.movie_creation_outlined, color: _page ==1 ? primaryColor : secondaryColor),
            label: '',
            backgroundColor: primaryColor,
          ),
          // 3. Add Post (Box cộng)
          BottomNavigationBarItem(
            icon: Icon(Icons.send_outlined, color: _page == 2 ? primaryColor : secondaryColor),
            label: '',
            backgroundColor: primaryColor,
          ),
          // 2. Search

          BottomNavigationBarItem(
            icon: Icon(Icons.search, color: _page == 3 ? primaryColor : secondaryColor),
            label: '',
            backgroundColor: primaryColor,
          ),
          // 5. Profile
          BottomNavigationBarItem(
            icon: Icon(Icons.person, color: _page == 4 ? primaryColor : secondaryColor),
            label: '',
            backgroundColor: primaryColor,
          ),
        ],
        onTap: navigationTapped,
        currentIndex: _page, // Tab hiện tại đang được chọn
      ),
    );
  }
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Import các file layout vừa tạo
import 'responsive/responsive_layout_screen.dart';
import 'screens/mobile_screen_layout.dart';
import 'screens/web_screen_layout.dart';
import 'screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Insta Clone',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black, // Màu nền đen chủ đạo
      ),
      // XỬ LÝ TRẠNG THÁI ĐĂNG NHẬP TẠI ĐÂY
      home: StreamBuilder(
        // Lắng nghe luồng sự kiện xác thực (Auth State)
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {

          // 1. Nếu kết nối đang hoạt động
          if (snapshot.connectionState == ConnectionState.active) {

            // 2. Nếu có dữ liệu (User đã đăng nhập)
            if (snapshot.hasData) {
              return const ResponsiveLayout(
                mobileScreenLayout: MobileScreenLayout(),
                webScreenLayout: WebScreenLayout(),
              );
            }

            // 3. Nếu có lỗi xảy ra
            else if (snapshot.hasError) {
              return Center(
                child: Text('${snapshot.error}'),
              );
            }
          }

          // 4. Khi đang chờ kiểm tra (Loading...)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            );
          }

          // 5. Nếu chưa đăng nhập -> Trả về màn hình Login
          return const LoginScreen();
        },
      ),
    ),);
  }
}
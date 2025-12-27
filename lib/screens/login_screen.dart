import 'package:flutter/material.dart';
import '../resources/auth_methods.dart';
import '../widgets/text_field_input.dart';
import 'signup_screen.dart'; // Import để chuyển trang
import 'mobile_screen_layout.dart';
import 'web_screen_layout.dart';
import '../responsive/responsive_layout_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _passwordController.dispose();
  }

  void loginUser() async {
    setState(() {
      _isLoading = true;
    });

    // Gọi logic đăng nhập
    String res = await AuthMethods().loginUser(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (res == "success") {
      if (context.mounted) {
        // Hiển thị thông báo
        showSnackBar("Đăng nhập thành công!", context);

        // LỆNH MỚI: Chuyển hướng vào màn hình chính & Xóa các màn hình cũ khỏi bộ nhớ
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const ResponsiveLayout(
              mobileScreenLayout: MobileScreenLayout(),
              webScreenLayout: WebScreenLayout(),
            ),
          ),
        );
      }
    } else {
      if (context.mounted) {
        showSnackBar(res, context);
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  void navigateToSignup() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SignupScreen(),
      ),
    );
  }

  void showSnackBar(String content, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(content)),
    );
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    bool isResetting = false; // Biến local để hiện loading trong dialog

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.grey[900], // Nền tối
              title: const Text("Đặt lại mật khẩu", style: TextStyle(color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Nhập email của bạn, chúng tôi sẽ gửi link để bạn tạo mật khẩu mới.",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: resetEmailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Nhập địa chỉ email",
                      hintStyle: TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (isResetting)
                    const LinearProgressIndicator(),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () async {
                    setStateDialog(() { isResetting = true; }); // Hiện loading

                    // Gọi hàm từ AuthMethods
                    String res = await AuthMethods().resetPassword(
                        email: resetEmailController.text.trim()
                    );

                    setStateDialog(() { isResetting = false; }); // Tắt loading

                    if (res == "success") {
                      if (context.mounted) {
                        Navigator.pop(context); // Đóng dialog
                        showSnackBar("Đã gửi email! Vui lòng kiểm tra hộp thư (cả mục Spam)", context);
                      }
                    } else {
                      // Hiện lỗi ngay trên dialog hoặc snackbar
                      if (context.mounted) showSnackBar(res, context);
                    }
                  },
                  child: const Text("Gửi link", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sử dụng LayoutBuilder để đảm bảo bố cục chuẩn trên các màn hình khác nhau
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(child: Container(), flex: 1),
                      Image.asset(
                        'assets/imgs/Instagram-Logo.png',
                        height: 74,          // Chỉnh kích thước
                      ),
                      // 1. Logo Instagram
                      // Thay vì dùng Text('Instagram'...), bạn dùng:
                      Image.asset(
                        'assets/imgs/ins_logo.png',
                        height: 104,          // Chỉnh kích thước
                      ),
                      const SizedBox(height: 64),

                      // 2. Input: Số điện thoại, username hoặc email
                      TextFieldInput(
                        hintText: 'Email',
                        textInputType: TextInputType.emailAddress,
                        textEditingController: _emailController,
                      ),
                      const SizedBox(height: 12),

                      // 3. Input: Mật khẩu
                      // Lưu ý: Nút "Hiển thị" sẽ cần custom thêm vào widget TextFieldInput.
                      // Hiện tại ta dùng mặc định ẩn mật khẩu.
                      TextFieldInput(
                        hintText: 'Mật khẩu',
                        textInputType: TextInputType.text,
                        isPass: true,
                        textEditingController: _passwordController,
                      ),
                      const SizedBox(height: 24),

                      // 4. Nút Đăng nhập (Màu xanh)
                      InkWell(
                        onTap: loginUser,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: const ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(5)),
                            ),
                            color: Color(0xFF3797EF), // Màu xanh Instagram
                          ),
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator(color: Colors.white))
                              : const Text('Đăng nhập', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 5. Divider "HOẶC"
                      Row(
                        children: [
                          Flexible(child: Divider(color: Colors.grey[800], thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('HOẶC', style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                          Flexible(child: Divider(color: Colors.grey[800], thickness: 1)),
                        ],
                      ),
                      const SizedBox(height: 24),


                      // 7. Quên mật khẩu
                      GestureDetector(
                        onTap: _showForgotPasswordDialog,
                        child: const Text(
                          'Quên mật khẩu?',
                          style: TextStyle(
                            color: Colors.white, // Hoặc màu xanh nhạt tuỳ theme
                            fontSize: 12,
                          ),
                        ),
                      ),

                      Flexible(child: Container(), flex: 1),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),

      // 8. Footer: Bạn chưa có tài khoản?
      bottomNavigationBar: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey[800]!, width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Bạn chưa có tài khoản ư? ", style: TextStyle(color: Colors.grey, fontSize: 12)),
            GestureDetector(
              onTap: navigateToSignup,
              child: const Text(
                "Đăng ký",
                style: TextStyle(color: Color(0xFF3797EF), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
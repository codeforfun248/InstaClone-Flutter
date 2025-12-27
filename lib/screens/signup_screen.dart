import 'package:flutter/material.dart';
import '../widgets/text_field_input.dart';
import '../resources/auth_methods.dart';
import 'login_screen.dart';
// Nếu sau này có file colors.dart thì import vào đây

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController(); // Thêm controller cho Tên đầy đủ
  final TextEditingController _usernameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
  }

  // Hàm xử lý khi ấn nút Sign Up
  void signUpUser() async {
    setState(() {
      _isLoading = true;
    });

    // Gọi hàm với tham số mới
    String res = await AuthMethods().signUpUser(
      email: _emailController.text,
      password: _passwordController.text,
      username: _usernameController.text,
      fullName: _fullNameController.text, // Truyền text từ ô Tên đầy đủ vào đây

    );

    setState(() {
      _isLoading = false;
    });

    if (res != 'success') {
      // Nếu có lỗi thì hiện thông báo (như lỗi email đã tồn tại, pass yếu...)
      if (context.mounted) showSnackBar(res, context);
    } else {
      if (context.mounted) {
        // Đăng ký thành công -> Chuyển về Home (thực tế StreamBuilder ở main.dart sẽ tự chuyển)
        showSnackBar("Đăng ký thành công!", context);
      }
    }
  }

  void showSnackBar(String content, BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(content)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sử dụng LayoutBuilder và SingleChildScrollView để tránh lỗi tràn màn hình khi bàn phím hiện lên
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

                      const SizedBox(height: 12),

                      // 2. Văn bản phụ
                      Text(
                        'Đăng ký để xem ảnh và video từ bạn bè.',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // 4. Dòng phân cách "HOẶC"
                      Row(
                        children: [
                          Flexible(child: Divider(color: Colors.grey[800], thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('HOẶC', style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold)),
                          ),
                          Flexible(child: Divider(color: Colors.grey[800], thickness: 1)),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 5. Các ô nhập liệu
                      TextFieldInput(
                        hintText: 'Email',
                        textInputType: TextInputType.emailAddress,
                        textEditingController: _emailController,
                      ),
                      const SizedBox(height: 12),

                      // Mật khẩu
                      TextFieldInput(
                        hintText: 'Mật khẩu',
                        textInputType: TextInputType.text,
                        isPass: true,
                        textEditingController: _passwordController,
                      ),
                      const SizedBox(height: 12),

                      // Tên đầy đủ (Trường mới)
                      TextFieldInput(
                        hintText: 'Tên đầy đủ',
                        textInputType: TextInputType.text,
                        textEditingController: _fullNameController,
                      ),
                      const SizedBox(height: 12),

                      // Tên người dùng
                      TextFieldInput(
                        hintText: 'Tên người dùng',
                        textInputType: TextInputType.text,
                        textEditingController: _usernameController,
                      ),
                      const SizedBox(height: 24),

                      // 6. Văn bản điều khoản
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                          children: const [
                            TextSpan(text: 'Bằng cách đăng ký, bạn đồng ý với '),
                            TextSpan(text: 'Điều khoản', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                            TextSpan(text: ', '),
                            TextSpan(text: 'Chính sách quyền riêng tư', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                            TextSpan(text: ' và '),
                            TextSpan(text: 'Chính sách cookie', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                            TextSpan(text: ' của chúng tôi.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 7. Nút Đăng ký
                      InkWell(
                        onTap: signUpUser,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: const ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(5)),
                            ),
                            color: Colors.blue,
                          ),
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator(color: Colors.white))
                              : const Text('Đăng ký', style: TextStyle(fontWeight: FontWeight.bold)),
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
      // 8. Footer chuyển sang trang Đăng nhập
      bottomNavigationBar: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey[800]!, width: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Bạn có tài khoản? ", style: TextStyle(color: Colors.grey[500])),
            GestureDetector(
              onTap: () {
                // SỬA ĐOẠN NÀY: Chuyển hướng sang LoginScreen
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                );
              },
              child: const Text(
                "Đăng nhập",
                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
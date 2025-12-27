import 'package:flutter/material.dart';
import '../utils/colors.dart';

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Danh sách dữ liệu giả lập (Mock Data)
    final List<Map<String, dynamic>> reelsData = [
      {
        'videoUrl': 'https://images.unsplash.com/photo-1511175658607-42295a09c2d1?q=80&w=2787&auto=format&fit=crop', // Ảnh nhà thờ giả video
        'username': 'itscthinh',
        'likes': '14k',
        'comments': '76',
        'caption': 'Merry Christmas from Saigon, wrapped in...',
        'song': 'Last Christmas - Wham!',
        'profileImg': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?fit=crop&w=100&h=100',
      },
      {
        'videoUrl': 'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?fit=crop&w=1000&h=1600',
        'username': 'travel_vn',
        'likes': '5.2k',
        'comments': '120',
        'caption': 'Việt Nam đẹp nhất!',
        'song': 'Hello Vietnam - Pham Quynh Anh',
        'profileImg': 'https://images.unsplash.com/photo-1527980965255-d3b416303d12?fit=crop&w=100&h=100',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      // Dùng PageView để vuốt dọc (Axis.vertical) chuyển video
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: reelsData.length,
        itemBuilder: (context, index) {
          final data = reelsData[index];
          return Stack(
            children: [
              // 1. BACKGROUND (VIDEO/ẢNH)
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(data['videoUrl']),
                    fit: BoxFit.cover, // Tràn màn hình
                  ),
                ),
              ),

              // 2. LỚP MỜ ĐEN Ở DƯỚI (Gradient) để chữ dễ đọc
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black54, Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0.0, 0.5],
                  ),
                ),
              ),

              // 3. HEADER (Reels + Camera)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Reels",
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 28),
                      )
                    ],
                  ),
                ),
              ),

              // 4. CỘT TƯƠNG TÁC BÊN PHẢI (Like, Comment, Share)
              Positioned(
                bottom: 40,
                right: 10,
                child: Column(
                  children: [
                    _buildActionButton(Icons.favorite_border, data['likes']),
                    const SizedBox(height: 20),
                    _buildActionButton(Icons.comment_rounded, data['comments']),
                    const SizedBox(height: 20),
                    _buildActionButton(Icons.send_outlined, null),
                    const SizedBox(height: 20),
                    const Icon(Icons.more_horiz, color: Colors.white, size: 28),
                    const SizedBox(height: 20),
                    // Đĩa nhạc xoay (Ảnh nhỏ)
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(5),
                        image: DecorationImage(
                          image: NetworkImage(data['profileImg']),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  ],
                ),
              ),

              // 5. THÔNG TIN USER Ở DƯỚI GÓC TRÁI
              Positioned(
                bottom: 30,
                left: 10,
                right: 60, // Chừa chỗ cho cột nút bên phải
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: NetworkImage(data['profileImg']),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          data['username'],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 10),
                        // Nút Follow
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            "Theo dõi",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data['caption'],
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.music_note, color: Colors.white, size: 14),
                        const SizedBox(width: 5),
                        Text(
                          data['song'],
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Widget con để tạo nút bấm bên phải cho gọn code
  Widget _buildActionButton(IconData icon, String? label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        if (label != null) ...[
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ]
      ],
    );
  }
}
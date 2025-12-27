import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../utils/utils.dart';
import '../models/user.dart' as model;
import '../providers/user_provider.dart';
import '../resources/firestore_methods.dart';

// 1. Chuyển thành StatefulWidget
class PostCard extends StatefulWidget {
  final Map<String, dynamic> snap;
  const PostCard({
    super.key,
    required this.snap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

// 2. Class State chứa Logic và Giao diện
class _PostCardState extends State<PostCard> {

  // --- HÀM HIỆN HỘP THOẠI XÓA/SỬA ---
  _showMoreOptions(BuildContext context, String currentUid) {
    // Trong State, dùng widget.snap để lấy dữ liệu
    bool isMyPost = widget.snap['uid'] == currentUid;

    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Tùy chọn'),
          children: [
            // CHỨC NĂNG 1: XÓA
            if (isMyPost)
              SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('🗑️ Xóa bài viết', style: TextStyle(color: Colors.red)),
                onPressed: () async {
                  Navigator.of(context).pop();
                  String res = await FirestoreMethods().deletePost(widget.snap['postId']);
                  if (context.mounted) {
                    if (res == 'success') {
                      showSnackBar('Đã xóa bài viết', context);
                    } else {
                      showSnackBar(res, context);
                    }
                  }
                },
              ),

            // CHỨC NĂNG 2: SỬA
            if (isMyPost)
              SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('✏️ Chỉnh sửa bài viết'),
                onPressed: () {
                  Navigator.of(context).pop();
                  _showEditDialog(context);
                },
              ),

            // CHỨC NĂNG 3: REPORT
            if (!isMyPost)
              SimpleDialogOption(
                padding: const EdgeInsets.all(20),
                child: const Text('Báo cáo bài viết'),
                onPressed: () {
                  Navigator.of(context).pop();
                  showSnackBar('Đã báo cáo', context);
                },
              ),

            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              child: const Text('Hủy'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  // --- HÀM HIỆN Ô NHẬP LIỆU ĐỂ SỬA ---
  _showEditDialog(BuildContext parentContext) {
    // Dùng widget.snap['description']
    TextEditingController editController = TextEditingController(text: widget.snap['description']);

    showDialog(
      context: parentContext,
      builder: (context) {
        return AlertDialog(
          title: const Text("Chỉnh sửa mô tả"),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(hintText: "Nhập mô tả mới..."),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Hủy"),
            ),
            TextButton(
              onPressed: () async {
                String newDesc = editController.text;
                Navigator.of(context).pop();

                String res = await FirestoreMethods().updatePost(widget.snap['postId'], newDesc);
                if (parentContext.mounted) {
                  if (res == 'success') {
                    showSnackBar('Đã cập nhật bài viết', parentContext);
                  } else {
                    showSnackBar(res, parentContext);
                  }
                }
              },
              child: const Text("Lưu", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final model.User? user = Provider.of<UserProvider>(context).getUser;

    if (user == null) {
      return Container();
    }

    return Container(
      color: mobileBackgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          // 1. HEADER
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16).copyWith(right: 0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  // Dùng widget.snap
                  backgroundImage: NetworkImage(widget.snap['profImage']),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.snap['username'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    _showMoreOptions(context, user.uid);
                  },
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),

          // 2. IMAGE
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            width: double.infinity,
            child: Image.network(
              widget.snap['postUrl'], // Dùng widget.snap
              fit: BoxFit.cover,
            ),
          ),

          // 3. ACTION BAR
          Row(
            children: [
              IconButton(
                onPressed: () async {
                  await FirestoreMethods().likePost(
                    widget.snap['postId'].toString(),
                    user.uid,
                    widget.snap['likes'],
                  );
                },
                icon: widget.snap['likes'].contains(user.uid)
                    ? const Icon(Icons.favorite, color: Colors.red)
                    : const Icon(Icons.favorite_border, color: Colors.white),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.comment_outlined),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.send),
              ),
              const Expanded(
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: IconButton(
                      icon: Icon(Icons.bookmark_border),
                      onPressed: null,
                    ),
                  ))
            ],
          ),

          // 4. DESCRIPTION & COMMENTS
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.snap['likes'].length} likes',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 8),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: primaryColor),
                      children: [
                        TextSpan(
                          text: widget.snap['username'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(
                          text: '  ',
                        ),
                        TextSpan(
                          text: widget.snap['description'],
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: const Text(
                      'View all 200 comments',
                      style: TextStyle(fontSize: 14, color: secondaryColor),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    DateFormat.yMMMd().format(
                      widget.snap['datePublished'].toDate(),
                    ),
                    style: const TextStyle(fontSize: 12, color: secondaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'dart:math';

// Thay thế bằng ID của bạn lấy ở Bước 2
const int yourAppID = 150861015;
const String yourAppSign = "86cdf097c1219327bf1363743db3a38217b933e2aac06af16efa3ae38c08c135";

class CallPage extends StatelessWidget {
  final String callID; // ID cuộc gọi (dùng chung chatRoomId)
  final String userID; // ID người dùng hiện tại
  final String userName; // Tên người dùng hiện tại
  final bool isVideoCall; // True = Video, False = Thoại

  const CallPage({
    super.key,
    required this.callID,
    required this.userID,
    required this.userName,
    this.isVideoCall = true,
  });

  @override
  Widget build(BuildContext context) {
    return ZegoUIKitPrebuiltCall(
      appID: yourAppID,
      appSign: yourAppSign,
      userID: userID,
      userName: userName,
      callID: callID,

      // Cấu hình giao diện (Video Call 1-1)
      config: isVideoCall
          ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
          : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall(),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String senderId;
  final String receiverId;
  final String text;
  final String type;
  final DateTime datePublished;
  final String photoUrl; // Avatar người gửi (để hiển thị cho đẹp)


  const Message({
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.type,
    required this.datePublished,
    required this.photoUrl,
  });

  // Chuyển từ Object sang JSON để lưu lên Firebase
  Map<String, dynamic> toJson() => {
    'senderId': senderId,
    'receiverId': receiverId,
    'text': text,
    "type": type,
    'datePublished': datePublished,
    'photoUrl': photoUrl,

  };

  // Chuyển từ JSON Firebase về Object
  static Message fromSnap(DocumentSnapshot snap) {
    var snapshot = snap.data() as Map<String, dynamic>;

    return Message(
      senderId: snapshot['senderId'],
      receiverId: snapshot['receiverId'],
      text: snapshot['text'],
      type: snapshot['type'] ?? 'text',
      datePublished: (snapshot['datePublished'] as Timestamp).toDate(),
      photoUrl: snapshot['photoUrl'],
    );
  }
}
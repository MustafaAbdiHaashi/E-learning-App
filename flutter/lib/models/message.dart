class Message {
  final String id;
  final MessageUser sender;
  final MessageUser receiver;
  final String content;
  final DateTime createdAt;
  final bool read;

  Message({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.content,
    required this.createdAt,
    required this.read,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['_id'],
      sender: MessageUser.fromJson(json['sender']),
      receiver: MessageUser.fromJson(json['receiver']),
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      read: json['read'] ?? false,
    );
  }
}

class MessageUser {
  final String id;
  final String name;
  final String avatar;

  MessageUser({
    required this.id,
    required this.name,
    required this.avatar,
  });

  factory MessageUser.fromJson(Map<String, dynamic> json) {
    return MessageUser(
      id: json['_id'],
      name: json['name'],
      avatar: json['avatar'] ?? '👤',
    );
  }
}

class Conversation {
  final MessageUser otherUser;
  final String courseId;
  final String courseTitle;
  final String lastMessage;
  final DateTime lastMessageTime;

  Conversation({
    required this.otherUser,
    required this.courseId,
    required this.courseTitle,
    required this.lastMessage,
    required this.lastMessageTime,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      otherUser: MessageUser.fromJson(json['otherUser']),
      courseId: json['course']['_id'],
      courseTitle: json['course']['title'],
      lastMessage: json['lastMessage'],
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
    );
  }
}

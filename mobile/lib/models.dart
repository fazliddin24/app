enum LoveTheme { dark, light }

enum MediaKind { image, video }

class LoveStoryException implements Exception {
  LoveStoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UserAccount {
  UserAccount({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.passwordHash,
    this.avatarMediaId,
    this.theme = LoveTheme.dark,
  });

  final String id;
  String fullName;
  String username;
  String email;
  String passwordHash;
  String? avatarMediaId;
  LoveTheme theme;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'username': username,
        'email': email,
        'passwordHash': passwordHash,
        'avatarMediaId': avatarMediaId,
        'theme': theme.name,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        avatarMediaId: json['avatarMediaId'] as String?,
        theme: json['theme'] == 'light' ? LoveTheme.light : LoveTheme.dark,
      );
}

class Couple {
  Couple({
    required this.id,
    required this.inviteCode,
    required this.nameA,
    required this.nameB,
    required this.startDate,
    required this.createdBy,
    this.photoMediaId,
  });

  final String id;
  final String inviteCode;
  String nameA;
  String nameB;
  String startDate;
  final String createdBy;
  String? photoMediaId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'inviteCode': inviteCode,
        'nameA': nameA,
        'nameB': nameB,
        'startDate': startDate,
        'createdBy': createdBy,
        'photoMediaId': photoMediaId,
      };

  factory Couple.fromJson(Map<String, dynamic> json) => Couple(
        id: json['id'] as String,
        inviteCode: json['inviteCode'] as String,
        nameA: json['nameA'] as String,
        nameB: json['nameB'] as String,
        startDate: json['startDate'] as String,
        createdBy: json['createdBy'] as String,
        photoMediaId: json['photoMediaId'] as String?,
      );
}

class CoupleMember {
  CoupleMember({required this.coupleId, required this.userId});

  final String coupleId;
  final String userId;

  Map<String, dynamic> toJson() => {'coupleId': coupleId, 'userId': userId};

  factory CoupleMember.fromJson(Map<String, dynamic> json) => CoupleMember(
        coupleId: json['coupleId'] as String,
        userId: json['userId'] as String,
      );
}

class MediaRecord {
  MediaRecord({
    required this.id,
    required this.ownerId,
    required this.mime,
    required this.kind,
    required this.fileName,
    this.coupleId,
  });

  final String id;
  final String ownerId;
  final String? coupleId;
  final String mime;
  final MediaKind kind;
  final String fileName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'coupleId': coupleId,
        'mime': mime,
        'kind': kind.name,
        'fileName': fileName,
      };

  factory MediaRecord.fromJson(Map<String, dynamic> json) => MediaRecord(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String,
        coupleId: json['coupleId'] as String?,
        mime: json['mime'] as String,
        kind: json['kind'] == 'video' ? MediaKind.video : MediaKind.image,
        fileName: json['fileName'] as String,
      );
}

class MemoryItem {
  MemoryItem({
    required this.id,
    required this.coupleId,
    required this.authorId,
    required this.title,
    required this.mediaId,
    required this.createdAt,
  });

  final String id;
  final String coupleId;
  final String authorId;
  String title;
  final String mediaId;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'coupleId': coupleId,
        'authorId': authorId,
        'title': title,
        'mediaId': mediaId,
        'createdAt': createdAt,
      };

  factory MemoryItem.fromJson(Map<String, dynamic> json) => MemoryItem(
        id: json['id'] as String,
        coupleId: json['coupleId'] as String,
        authorId: json['authorId'] as String,
        title: json['title'] as String,
        mediaId: json['mediaId'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class MemoryComment {
  MemoryComment({
    required this.id,
    required this.memoryId,
    required this.authorId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String memoryId;
  final String authorId;
  final String body;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'memoryId': memoryId,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt,
      };

  factory MemoryComment.fromJson(Map<String, dynamic> json) => MemoryComment(
        id: json['id'] as String,
        memoryId: json['memoryId'] as String,
        authorId: json['authorId'] as String,
        body: json['body'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class FilmRoom {
  FilmRoom({
    required this.id,
    required this.coupleId,
    required this.code,
    required this.createdBy,
    this.videoUrl,
    this.videoMediaId,
    this.playing = false,
    this.currentTime = 0,
  });

  final String id;
  final String coupleId;
  final String code;
  final String createdBy;
  String? videoUrl;
  String? videoMediaId;
  bool playing;
  double currentTime;

  Map<String, dynamic> toJson() => {
        'id': id,
        'coupleId': coupleId,
        'code': code,
        'createdBy': createdBy,
        'videoUrl': videoUrl,
        'videoMediaId': videoMediaId,
        'playing': playing,
        'currentTime': currentTime,
      };

  factory FilmRoom.fromJson(Map<String, dynamic> json) => FilmRoom(
        id: json['id'] as String,
        coupleId: json['coupleId'] as String,
        code: json['code'] as String,
        createdBy: json['createdBy'] as String,
        videoUrl: json['videoUrl'] as String?,
        videoMediaId: json['videoMediaId'] as String?,
        playing: json['playing'] as bool? ?? false,
        currentTime: (json['currentTime'] as num?)?.toDouble() ?? 0,
      );
}

class RoomMember {
  RoomMember({required this.roomId, required this.userId});

  final String roomId;
  final String userId;

  Map<String, dynamic> toJson() => {'roomId': roomId, 'userId': userId};

  factory RoomMember.fromJson(Map<String, dynamic> json) => RoomMember(
        roomId: json['roomId'] as String,
        userId: json['userId'] as String,
      );
}

class RoomMessage {
  RoomMessage({
    required this.id,
    required this.roomId,
    required this.authorId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String roomId;
  final String authorId;
  final String body;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'roomId': roomId,
        'authorId': authorId,
        'body': body,
        'createdAt': createdAt,
      };

  factory RoomMessage.fromJson(Map<String, dynamic> json) => RoomMessage(
        id: json['id'] as String,
        roomId: json['roomId'] as String,
        authorId: json['authorId'] as String,
        body: json['body'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class MemoryCard {
  MemoryCard({
    required this.memory,
    required this.kind,
    required this.authorName,
    required this.commentCount,
  });

  final MemoryItem memory;
  final MediaKind kind;
  final String authorName;
  final int commentCount;
}

class CoupleView {
  CoupleView({
    required this.couple,
    required this.members,
  });

  final Couple couple;
  final List<UserAccount> members;

  int get memberCount => members.length;
}

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'format.dart';
import 'models.dart';

const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const appVersion = '1.0.0';

class LoveStoryStore {
  LoveStoryStore._({this.root});

  final Directory? root;
  final _uuid = const Uuid();
  final _random = Random.secure();
  final Map<String, Uint8List> _memoryMedia = {};

  List<UserAccount> users = [];
  List<Couple> couples = [];
  List<CoupleMember> coupleMembers = [];
  List<MediaRecord> media = [];
  List<MemoryItem> memories = [];
  List<MemoryComment> comments = [];
  List<FilmRoom> rooms = [];
  List<RoomMember> roomMembers = [];
  List<RoomMessage> roomMessages = [];
  String? sessionUserId;
  LoveTheme guestTheme = LoveTheme.dark;

  static Future<LoveStoryStore> open() async {
    final root = Directory('${(await _storageRoot()).path}/lovestory');
    await root.create(recursive: true);
    await Directory('${root.path}/media').create(recursive: true);
    final store = LoveStoryStore._(root: root);
    await store.load();
    return store;
  }

  static Future<Directory> _storageRoot() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      try {
        return await getApplicationSupportDirectory();
      } catch (_) {
        final home = Platform.environment['HOME'] ?? Directory.systemTemp.path;
        return Directory('$home/.local/share');
      }
    }
  }

  factory LoveStoryStore.memory() => LoveStoryStore._();

  UserAccount? get currentUser {
    final id = sessionUserId;
    if (id == null) return null;
    return userById(id);
  }

  CoupleView? get currentCouple {
    final user = currentUser;
    if (user == null) return null;
    return coupleForUser(user.id);
  }

  UserAccount? userById(String id) {
    for (final user in users) {
      if (user.id == id) return user;
    }
    return null;
  }

  MediaRecord? mediaById(String? id) {
    if (id == null) return null;
    for (final item in media) {
      if (item.id == id) return item;
    }
    return null;
  }

  CoupleView? coupleForUser(String userId) {
    for (final member in coupleMembers) {
      if (member.userId != userId) continue;
      Couple? couple;
      for (final item in couples) {
        if (item.id == member.coupleId) couple = item;
      }
      if (couple == null) continue;
      final members = coupleMembers
          .where((m) => m.coupleId == couple!.id)
          .map((m) => userById(m.userId))
          .whereType<UserAccount>()
          .toList();
      return CoupleView(couple: couple, members: members);
    }
    return null;
  }

  Future<void> load() async {
    final dir = root;
    if (dir == null) return;
    final file = File('${dir.path}/state.json');
    if (!await file.exists()) return;
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    users = _list(json['users'], UserAccount.fromJson);
    couples = _list(json['couples'], Couple.fromJson);
    coupleMembers = _list(json['coupleMembers'], CoupleMember.fromJson);
    media = _list(json['media'], MediaRecord.fromJson);
    memories = _list(json['memories'], MemoryItem.fromJson);
    comments = _list(json['comments'], MemoryComment.fromJson);
    rooms = _list(json['rooms'], FilmRoom.fromJson);
    roomMembers = _list(json['roomMembers'], RoomMember.fromJson);
    roomMessages = _list(json['roomMessages'], RoomMessage.fromJson);
    sessionUserId = json['sessionUserId'] as String?;
    guestTheme = json['guestTheme'] == 'light' ? LoveTheme.light : LoveTheme.dark;
  }

  Future<void> persist() async {
    final dir = root;
    if (dir == null) return;
    final file = File('${dir.path}/state.json');
    await file.writeAsString(jsonEncode({
      'users': users.map((e) => e.toJson()).toList(),
      'couples': couples.map((e) => e.toJson()).toList(),
      'coupleMembers': coupleMembers.map((e) => e.toJson()).toList(),
      'media': media.map((e) => e.toJson()).toList(),
      'memories': memories.map((e) => e.toJson()).toList(),
      'comments': comments.map((e) => e.toJson()).toList(),
      'rooms': rooms.map((e) => e.toJson()).toList(),
      'roomMembers': roomMembers.map((e) => e.toJson()).toList(),
      'roomMessages': roomMessages.map((e) => e.toJson()).toList(),
      'sessionUserId': sessionUserId,
      'guestTheme': guestTheme.name,
    }));
  }

  Future<UserAccount> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final name = fullName.trim();
    final userName = username.trim().toLowerCase();
    final mail = email.trim().toLowerCase();
    if (name.length < 2) {
      throw LoveStoryException("To'liq ismingizni kiriting");
    }
    if (!isUsername(userName)) {
      throw LoveStoryException(
        "Username 3-24 ta harf, raqam yoki nuqta bo'lishi kerak",
      );
    }
    if (!isEmail(mail)) {
      throw LoveStoryException("Email manzilini to'g'ri kiriting");
    }
    if (password.length < 6) {
      throw LoveStoryException("Parol kamida 6 ta belgidan iborat bo'lsin");
    }
    final taken = users.any((u) => u.username == userName || u.email == mail);
    if (taken) {
      throw LoveStoryException('Bu username yoki email allaqachon band');
    }
    final user = UserAccount(
      id: _uuid.v4(),
      fullName: name,
      username: userName,
      email: mail,
      passwordHash: hashPassword(password),
      theme: guestTheme,
    );
    users.add(user);
    sessionUserId = user.id;
    await persist();
    return user;
  }

  Future<UserAccount> login({
    required String login,
    required String password,
  }) async {
    final key = login.trim().toLowerCase();
    if (key.isEmpty || password.length < 6) {
      throw LoveStoryException('Username yoki email va parolni kiriting');
    }
    UserAccount? user;
    for (final item in users) {
      if (item.username == key || item.email == key) user = item;
    }
    if (user == null || !verifyPassword(password, user.passwordHash)) {
      throw LoveStoryException("Login yoki parol noto'g'ri");
    }
    sessionUserId = user.id;
    guestTheme = user.theme;
    await persist();
    return user;
  }

  Future<void> logout() async {
    sessionUserId = null;
    await persist();
  }

  Future<Couple> createCouple({
    required String nameA,
    required String nameB,
    required String startDate,
  }) async {
    final user = _requireUser();
    if (coupleForUser(user.id) != null) {
      throw LoveStoryException('Siz allaqachon juftlikdasiz');
    }
    final a = nameA.trim();
    final b = nameB.trim();
    if (a.isEmpty || b.isEmpty) {
      throw LoveStoryException('Ikkala ismni ham kiriting');
    }
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(startDate) ||
        DateTime.tryParse(startDate) == null) {
      throw LoveStoryException('Birgalikdagi sanani tanlang');
    }
    var invite = makeCode();
    for (var i = 0; i < 6; i++) {
      if (!couples.any((c) => c.inviteCode == invite)) break;
      invite = makeCode();
    }
    final couple = Couple(
      id: _uuid.v4(),
      inviteCode: invite,
      nameA: a,
      nameB: b,
      startDate: startDate,
      createdBy: user.id,
    );
    couples.add(couple);
    coupleMembers.add(CoupleMember(coupleId: couple.id, userId: user.id));
    await persist();
    return couple;
  }

  Future<Couple> joinCouple(String inviteCode) async {
    final user = _requireUser();
    if (coupleForUser(user.id) != null) {
      throw LoveStoryException('Siz allaqachon juftlikdasiz');
    }
    final code = inviteCode.trim().toUpperCase();
    if (code.length < 4) {
      throw LoveStoryException('Taklif kodini kiriting');
    }
    Couple? couple;
    for (final item in couples) {
      if (item.inviteCode == code) couple = item;
    }
    if (couple == null) {
      throw LoveStoryException('Bunday taklif kodi topilmadi');
    }
    final count = coupleMembers.where((m) => m.coupleId == couple!.id).length;
    if (count >= 2) {
      throw LoveStoryException("Bu juftlik allaqachon to'liq");
    }
    coupleMembers.add(CoupleMember(coupleId: couple.id, userId: user.id));
    await persist();
    return couple;
  }

  Future<void> setCouplePhoto(Uint8List bytes, String fileName) async {
    final user = _requireUser();
    final couple = _requireCouple();
    final mediaItem = await saveMedia(
      bytes: bytes,
      fileName: fileName,
      ownerId: user.id,
      coupleId: couple.couple.id,
    );
    couple.couple.photoMediaId = mediaItem.id;
    await persist();
  }

  Future<void> clearCouplePhoto() async {
    final couple = _requireCouple();
    couple.couple.photoMediaId = null;
    await persist();
  }

  Future<MemoryItem> addMemory({
    required Uint8List bytes,
    required String fileName,
    String? title,
  }) async {
    final user = _requireUser();
    final couple = _requireCouple();
    final mediaItem = await saveMedia(
      bytes: bytes,
      fileName: fileName,
      ownerId: user.id,
      coupleId: couple.couple.id,
    );
    final memory = MemoryItem(
      id: _uuid.v4(),
      coupleId: couple.couple.id,
      authorId: user.id,
      title: (title ?? fileName.replaceAll(RegExp(r'\.[^.]+$'), '')).trim().isEmpty
          ? 'Yangi xotira'
          : (title ?? fileName.replaceAll(RegExp(r'\.[^.]+$'), '')).trim(),
      mediaId: mediaItem.id,
      createdAt: DateTime.now().toIso8601String(),
    );
    memories.add(memory);
    await persist();
    return memory;
  }

  List<MemoryCard> memoriesForCurrentCouple() {
    final couple = currentCouple;
    if (couple == null) return [];
    final items = memories.where((m) => m.coupleId == couple.couple.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items.map((memory) {
      final mediaItem = mediaById(memory.mediaId);
      final author = userById(memory.authorId);
      final count = comments.where((c) => c.memoryId == memory.id).length;
      return MemoryCard(
        memory: memory,
        kind: mediaItem?.kind ?? MediaKind.image,
        authorName: author?.fullName ?? 'LoveStory',
        commentCount: count,
      );
    }).toList();
  }

  MemoryItem? memoryById(String id) {
    for (final memory in memories) {
      if (memory.id == id) return memory;
    }
    return null;
  }

  List<MemoryComment> commentsFor(String memoryId) {
    final items = comments.where((c) => c.memoryId == memoryId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> addComment(String memoryId, String body) async {
    final user = _requireUser();
    _requireCouple();
    final text = body.trim();
    if (text.isEmpty) return;
    if (memoryById(memoryId) == null) {
      throw LoveStoryException('Xotira topilmadi');
    }
    comments.add(MemoryComment(
      id: _uuid.v4(),
      memoryId: memoryId,
      authorId: user.id,
      body: text,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await persist();
  }

  Future<FilmRoom> createRoom() async {
    final user = _requireUser();
    final couple = _requireCouple();
    var code = makeCode();
    for (var i = 0; i < 6; i++) {
      if (!rooms.any((r) => r.code == code)) break;
      code = makeCode();
    }
    final room = FilmRoom(
      id: _uuid.v4(),
      coupleId: couple.couple.id,
      code: code,
      createdBy: user.id,
    );
    rooms.add(room);
    roomMembers.add(RoomMember(roomId: room.id, userId: user.id));
    await persist();
    return room;
  }

  Future<FilmRoom> joinRoom(String code) async {
    final user = _requireUser();
    final couple = _requireCouple();
    final cleaned = code.trim().toUpperCase();
    if (cleaned.length < 4) {
      throw LoveStoryException('Xona kodini kiriting');
    }
    FilmRoom? room;
    for (final item in rooms) {
      if (item.code == cleaned) room = item;
    }
    if (room == null || room.coupleId != couple.couple.id) {
      throw LoveStoryException('Xona topilmadi');
    }
    final already = roomMembers.any(
      (m) => m.roomId == room!.id && m.userId == user.id,
    );
    if (!already) {
      roomMembers.add(RoomMember(roomId: room.id, userId: user.id));
      await persist();
    }
    return room;
  }

  FilmRoom? roomByCode(String code) {
    for (final room in rooms) {
      if (room.code == code) return room;
    }
    return null;
  }

  List<UserAccount> roomPartners(FilmRoom room) {
    return roomMembers
        .where((m) => m.roomId == room.id)
        .map((m) => userById(m.userId))
        .whereType<UserAccount>()
        .toList();
  }

  List<RoomMessage> messagesFor(String roomId) {
    final items = roomMessages.where((m) => m.roomId == roomId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> setRoomVideoUrl(String code, String url) async {
    _requireUser();
    final room = roomByCode(code);
    if (room == null) throw LoveStoryException('Xona topilmadi');
    final cleaned = url.trim();
    if (!isHttpUrl(cleaned)) {
      throw LoveStoryException("To'g'ri video havolasini kiriting");
    }
    room.videoUrl = cleaned;
    room.videoMediaId = null;
    await persist();
  }

  Future<void> setRoomVideoFile(
    String code,
    Uint8List bytes,
    String fileName,
  ) async {
    final user = _requireUser();
    final couple = _requireCouple();
    final room = roomByCode(code);
    if (room == null) throw LoveStoryException('Xona topilmadi');
    final mediaItem = await saveMedia(
      bytes: bytes,
      fileName: fileName,
      ownerId: user.id,
      coupleId: couple.couple.id,
    );
    room.videoMediaId = mediaItem.id;
    room.videoUrl = null;
    await persist();
  }

  Future<void> addRoomMessage(String code, String body) async {
    final user = _requireUser();
    final room = roomByCode(code);
    if (room == null) throw LoveStoryException('Xona topilmadi');
    final text = body.trim();
    if (text.isEmpty) return;
    roomMessages.add(RoomMessage(
      id: _uuid.v4(),
      roomId: room.id,
      authorId: user.id,
      body: text,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await persist();
  }

  Future<void> updateProfile({
    String? fullName,
    String? username,
    String? email,
    LoveTheme? theme,
  }) async {
    final user = _requireUser();
    if (fullName != null) {
      final name = fullName.trim();
      if (name.length < 2) throw LoveStoryException('Ismni kiriting');
      user.fullName = name;
    }
    if (username != null) {
      final value = username.trim().toLowerCase();
      if (!isUsername(value)) {
        throw LoveStoryException(
          "Username 3-24 ta harf, raqam yoki nuqta bo'lishi kerak",
        );
      }
      if (users.any((u) => u.username == value && u.id != user.id)) {
        throw LoveStoryException('Bu username band');
      }
      user.username = value;
    }
    if (email != null) {
      final value = email.trim().toLowerCase();
      if (!isEmail(value)) {
        throw LoveStoryException("Email manzilini to'g'ri kiriting");
      }
      if (users.any((u) => u.email == value && u.id != user.id)) {
        throw LoveStoryException('Bu email band');
      }
      user.email = value;
    }
    if (theme != null) {
      user.theme = theme;
      guestTheme = theme;
    }
    await persist();
  }

  Future<void> changePassword({
    required String current,
    required String next,
    required String repeat,
  }) async {
    final user = _requireUser();
    if (next.length < 6) {
      throw LoveStoryException("Yangi parol kamida 6 ta belgidan iborat bo'lsin");
    }
    if (next != repeat) {
      throw LoveStoryException('Yangi parollar mos kelmadi');
    }
    if (!verifyPassword(current, user.passwordHash)) {
      throw LoveStoryException("Joriy parol noto'g'ri");
    }
    user.passwordHash = hashPassword(next);
    await persist();
  }

  Future<void> setAvatar(Uint8List bytes, String fileName) async {
    final user = _requireUser();
    final mediaItem = await saveMedia(
      bytes: bytes,
      fileName: fileName,
      ownerId: user.id,
    );
    user.avatarMediaId = mediaItem.id;
    await persist();
  }

  Future<void> setGuestTheme(LoveTheme theme) async {
    guestTheme = theme;
    final user = currentUser;
    if (user != null) user.theme = theme;
    await persist();
  }

  Future<MediaRecord> saveMedia({
    required Uint8List bytes,
    required String fileName,
    required String ownerId,
    String? coupleId,
  }) async {
    if (bytes.isEmpty) {
      throw LoveStoryException('Rasm yoki video tanlang');
    }
    final id = _uuid.v4();
    final mime = mimeForName(fileName);
    final kind = mime.startsWith('video/') ? MediaKind.video : MediaKind.image;
    final record = MediaRecord(
      id: id,
      ownerId: ownerId,
      coupleId: coupleId,
      mime: mime,
      kind: kind,
      fileName: fileName,
    );
    media.add(record);
    final dir = root;
    if (dir != null) {
      final file = File('${dir.path}/media/$id');
      await file.writeAsBytes(bytes, flush: true);
    } else {
      _memoryMedia[id] = bytes;
    }
    return record;
  }

  Future<Uint8List?> mediaBytes(String? id) async {
    if (id == null) return null;
    if (_memoryMedia.containsKey(id)) return _memoryMedia[id];
    final dir = root;
    if (dir == null) return null;
    final file = File('${dir.path}/media/$id');
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  String? mediaPath(String? id) {
    if (id == null || root == null) return null;
    return '${root!.path}/media/$id';
  }

  String makeCode([int length = 6]) {
    return List.generate(
      length,
      (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
    ).join();
  }

  UserAccount _requireUser() {
    final user = currentUser;
    if (user == null) throw LoveStoryException('Avval kiring');
    return user;
  }

  CoupleView _requireCouple() {
    final couple = currentCouple;
    if (couple == null) throw LoveStoryException('Avval juftlik yarating');
    return couple;
  }

  List<T> _list<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) parse,
  ) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((item) => parse(Map<String, dynamic>.from(item)))
        .toList();
  }
}

String hashPassword(String password) {
  final saltBytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
  final salt = base64UrlEncode(saltBytes);
  final hash = sha256.convert(utf8.encode('$salt:$password')).toString();
  return '$salt:$hash';
}

bool verifyPassword(String password, String stored) {
  final parts = stored.split(':');
  if (parts.length != 2) return false;
  final hash = sha256.convert(utf8.encode('${parts[0]}:$password')).toString();
  return hash == parts[1];
}

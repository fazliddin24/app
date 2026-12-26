import 'package:flutter/foundation.dart';

import 'models.dart';
import 'store.dart';

class LoveStoryController extends ChangeNotifier {
  LoveStoryController(this.store);

  final LoveStoryStore store;
  bool booting = true;
  String? error;

  UserAccount? get user => store.currentUser;
  CoupleView? get couple => store.currentCouple;
  LoveTheme get theme => user?.theme ?? store.guestTheme;

  Future<void> boot() async {
    booting = true;
    notifyListeners();
    await store.load();
    booting = false;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    error = null;
    try {
      await action();
    } on LoveStoryException catch (err) {
      error = err.message;
      notifyListeners();
      rethrow;
    }
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) {
    return _run(() async {
      await store.register(
        fullName: fullName,
        username: username,
        email: email,
        password: password,
      );
    });
  }

  Future<void> login({required String login, required String password}) {
    return _run(() async {
      await store.login(login: login, password: password);
    });
  }

  Future<void> logout() {
    return _run(store.logout);
  }

  Future<Couple> createCouple({
    required String nameA,
    required String nameB,
    required String startDate,
  }) async {
    late Couple couple;
    await _run(() async {
      couple = await store.createCouple(
        nameA: nameA,
        nameB: nameB,
        startDate: startDate,
      );
    });
    return couple;
  }

  Future<void> joinCouple(String inviteCode) {
    return _run(() async {
      await store.joinCouple(inviteCode);
    });
  }

  Future<void> setTheme(LoveTheme theme) {
    return _run(() => store.setGuestTheme(theme));
  }

  Future<void> addMemory(Uint8List bytes, String fileName) {
    return _run(() async {
      await store.addMemory(bytes: bytes, fileName: fileName);
    });
  }

  Future<void> addComment(String memoryId, String body) {
    return _run(() => store.addComment(memoryId, body));
  }

  Future<FilmRoom> createRoom() async {
    late FilmRoom room;
    await _run(() async {
      room = await store.createRoom();
    });
    return room;
  }

  Future<FilmRoom> joinRoom(String code) async {
    late FilmRoom room;
    await _run(() async {
      room = await store.joinRoom(code);
    });
    return room;
  }

  Future<void> refresh() async {
    await store.load();
    notifyListeners();
  }
}

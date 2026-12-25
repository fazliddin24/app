import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lovestory/models.dart';
import 'package:lovestory/store.dart';

void main() {
  late LoveStoryStore store;

  setUp(() {
    store = LoveStoryStore.memory();
  });

  test('registers, creates a couple, and lets a partner join', () async {
    await store.register(
      fullName: 'Laylo Karimova',
      username: 'laylo_test',
      email: 'laylo@example.com',
      password: 'secret1',
    );
    final couple = await store.createCouple(
      nameA: 'Laylo',
      nameB: 'Aziz',
      startDate: '2026-12-07',
    );
    expect(store.currentCouple?.memberCount, 1);
    expect(couple.inviteCode.length, 6);

    await store.logout();
    await store.register(
      fullName: 'Aziz Rahimov',
      username: 'aziz_test',
      email: 'aziz@example.com',
      password: 'secret1',
    );
    await store.joinCouple(couple.inviteCode);
    expect(store.currentCouple?.memberCount, 2);
    expect(store.currentCouple?.couple.nameA, 'Laylo');
  });

  test('stores memories, comments, rooms, and profile locally', () async {
    await store.register(
      fullName: 'Laylo Karimova',
      username: 'laylo_test',
      email: 'laylo@example.com',
      password: 'secret1',
    );
    await store.createCouple(nameA: 'Laylo', nameB: 'Aziz', startDate: '2026-12-07');

    final memory = await store.addMemory(
      bytes: Uint8List.fromList([1, 2, 3, 4]),
      fileName: 'sunset.jpg',
    );
    await store.addComment(memory.id, 'Mehrli izoh');
    expect(store.memoriesForCurrentCouple().single.commentCount, 1);

    final room = await store.createRoom();
    await store.addRoomMessage(room.code, 'Salom');
    await store.setRoomVideoUrl(room.code, 'https://example.com/film.mp4');
    expect(store.messagesFor(room.id).single.body, 'Salom');
    expect(store.roomByCode(room.code)?.videoUrl, 'https://example.com/film.mp4');

    await store.updateProfile(fullName: 'Laylo A.', theme: LoveTheme.light);
    expect(store.currentUser?.fullName, 'Laylo A.');
    expect(store.currentUser?.theme, LoveTheme.light);

    await store.changePassword(current: 'secret1', next: 'secret2', repeat: 'secret2');
    await store.logout();
    await store.login(login: 'laylo_test', password: 'secret2');
    expect(store.currentUser?.username, 'laylo_test');
  });

  test('rejects a bad login', () async {
    await store.register(
      fullName: 'Laylo Karimova',
      username: 'laylo_test',
      email: 'laylo@example.com',
      password: 'secret1',
    );
    await store.logout();
    expect(
      () => store.login(login: 'laylo_test', password: 'wrongpw'),
      throwsA(isA<LoveStoryException>()),
    );
  });
}

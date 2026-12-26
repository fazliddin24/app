import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../controller.dart';
import '../format.dart';
import '../models.dart';
import '../pick.dart';
import '../scenery.dart';
import '../theme.dart';
import '../widgets.dart';

class FilmScreen extends StatefulWidget {
  const FilmScreen({super.key});

  @override
  State<FilmScreen> createState() => _FilmScreenState();
}

class _FilmScreenState extends State<FilmScreen> {
  String? code;
  bool joining = false;
  String error = '';
  final joinCode = TextEditingController();

  @override
  void dispose() {
    joinCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (code != null) {
      return FilmRoomScreen(code: code!, onLeave: () => setState(() => code = null));
    }
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
      children: [
        Text('A LITTLE DATE NIGHT', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
        const SizedBox(height: 8),
        Text('Birga kino ♡', style: LoveFonts.serif(size: 38, color: palette.ink)),
        const SizedBox(height: 16),
        const FilmArt(),
        const SizedBox(height: 16),
        PinkButton(
          label: 'Xona yaratish',
          onPressed: () async {
            try {
              final room = await controller.createRoom();
              setState(() => code = room.code);
            } on LoveStoryException catch (err) {
              setState(() => error = err.message);
            }
          },
        ),
        const SizedBox(height: 8),
        GhostButton(
          label: "Xonaga qo'shilish",
          onPressed: () => setState(() => joining = !joining),
        ),
        if (joining) ...[
          const SizedBox(height: 12),
          LoveCard(
            child: Column(
              children: [
                LoveField(label: 'Xona kodi', controller: joinCode),
                PinkButton(
                  label: 'Kirish',
                  onPressed: () async {
                    try {
                      final room = await controller.joinRoom(joinCode.text);
                      setState(() => code = room.code);
                    } on LoveStoryException catch (err) {
                      setState(() => error = err.message);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
        ErrorText(error),
        const SizedBox(height: 16),
        LoveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BIRGA TOMOSHA', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
              const SizedBox(height: 8),
              Text(
                "Xona yarating, kodni juftingizga yuboring va bitta videoni birga oching. Chat orqali yozishingiz mumkin.",
                style: LoveFonts.sans(color: palette.muted, height: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                "Bu versiyada xona, video va chat shu qurilmada saqlanadi. Boshqa telefon bilan sinxronlash uchun keyinroq server kerak.",
                style: LoveFonts.sans(size: 13, color: palette.muted, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FilmRoomScreen extends StatefulWidget {
  const FilmRoomScreen({super.key, required this.code, required this.onLeave});

  final String code;
  final VoidCallback onLeave;

  @override
  State<FilmRoomScreen> createState() => _FilmRoomScreenState();
}

class _FilmRoomScreenState extends State<FilmRoomScreen> {
  final url = TextEditingController();
  final chat = TextEditingController();
  String error = '';
  VideoPlayerController? player;
  String? loadedKey;

  @override
  void dispose() {
    url.dispose();
    chat.dispose();
    player?.dispose();
    super.dispose();
  }

  Future<void> _ensurePlayer(LoveStoryController controller, FilmRoom room) async {
    final key = room.videoMediaId ?? room.videoUrl ?? '';
    if (key == loadedKey) return;
    loadedKey = key;
    await player?.dispose();
    player = null;
    try {
      if (room.videoMediaId != null) {
        final path = controller.store.mediaPath(room.videoMediaId);
        if (path != null) {
          player = VideoPlayerController.file(File(path));
        }
      } else if (room.videoUrl != null && youtubeId(room.videoUrl!) == null) {
        player = VideoPlayerController.networkUrl(Uri.parse(room.videoUrl!));
      }
      await player?.initialize();
    } catch (_) {
      player = null;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    final room = controller.store.roomByCode(widget.code);
    if (room == null) {
      return Text('Xona topilmadi', style: LoveFonts.sans(color: palette.muted));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ensurePlayer(controller, room);
    });
    final members = controller.store.roomPartners(room);
    final waiting = members.length < 2;
    final partner = members.where((m) => m.id != controller.user?.id).firstOrNull;
    final messages = controller.store.messagesFor(room.id);
    final yt = room.videoUrl == null ? null : youtubeId(room.videoUrl!);

    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GhostButton(label: '← Chiqish', onPressed: widget.onLeave),
        ),
        const SizedBox(height: 12),
        Text('XONA KODI', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: palette.cardSolid, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Expanded(
                child: Text(room.code, style: LoveFonts.serif(size: 34, color: palette.ink).copyWith(letterSpacing: 4)),
              ),
              TextButton(
                onPressed: () => Clipboard.setData(ClipboardData(text: room.code)),
                child: Text('Nusxa', style: LoveFonts.sans(color: palette.pink)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          waiting ? 'Juftingizni kutyapmiz...' : '${partner?.fullName ?? 'Juftingiz'} xonada ♡',
          style: LoveFonts.sans(color: palette.muted),
        ),
        const SizedBox(height: 12),
        if (player != null && player!.value.isInitialized)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: player!.value.aspectRatio == 0 ? 16 / 9 : player!.value.aspectRatio,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  VideoPlayer(player!),
                  VideoProgressIndicator(player!, allowScrubbing: true),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        player!.value.isPlaying ? player!.pause() : player!.play();
                      });
                    },
                    icon: Icon(
                      player!.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (yt != null)
          GhostButton(
            label: 'YouTube videosini ochish',
            onPressed: () => launchUrl(
              Uri.parse('https://www.youtube.com/watch?v=$yt'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        const SizedBox(height: 12),
        LoveField(
          label: "To'g'ridan-to'g'ri video havolasini kiriting",
          controller: url,
          hint: 'Video havolasi',
        ),
        PinkButton(
          label: 'Yuklash',
          onPressed: () async {
            try {
              await controller.store.setRoomVideoUrl(widget.code, url.text);
              loadedKey = null;
              await controller.refresh();
            } on LoveStoryException catch (err) {
              setState(() => error = err.message);
            }
          },
        ),
        const SizedBox(height: 8),
        GhostButton(
          label: 'Telefondan video tanlash',
          onPressed: () async {
            try {
              final picked = await pickVideo();
              if (picked == null) return;
              await controller.store.setRoomVideoFile(widget.code, picked.bytes, picked.name);
              loadedKey = null;
              await controller.refresh();
            } on LoveStoryException catch (err) {
              setState(() => error = err.message);
            }
          },
        ),
        ErrorText(error),
        const SizedBox(height: 16),
        LoveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Chat ♡', style: LoveFonts.serif(size: 24, color: palette.ink)),
              const SizedBox(height: 8),
              ...messages.map((message) {
                final mine = message.authorId == controller.user?.id;
                final name = controller.store.userById(message.authorId)?.fullName ?? '';
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: mine ? LinearGradient(colors: [palette.pink2, palette.pinkDeep]) : null,
                      color: mine ? null : palette.input,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: LoveFonts.sans(size: 11, color: mine ? Colors.white70 : palette.muted)),
                        Text(message.body, style: LoveFonts.sans(color: mine ? Colors.white : palette.ink)),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: chat,
                      style: LoveFonts.sans(color: palette.ink),
                      decoration: const InputDecoration(hintText: 'Birinchi xabarni yozing ♡'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () async {
                      await controller.store.addRoomMessage(widget.code, chat.text);
                      chat.clear();
                      await controller.refresh();
                    },
                    style: IconButton.styleFrom(backgroundColor: palette.pink),
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

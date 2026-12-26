import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../controller.dart';
import '../format.dart';
import '../models.dart';
import '../pick.dart';
import '../theme.dart';
import '../widgets.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  String? openId;
  bool busy = false;
  String error = '';
  final Map<String, Uint8List?> thumbs = {};
  String thumbsKey = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureThumbs(LoveScope.of(context));
  }

  Future<void> _ensureThumbs(LoveStoryController controller) async {
    final items = controller.store.memoriesForCurrentCouple();
    final key = items.map((e) => e.memory.mediaId).join(',');
    if (key == thumbsKey) return;
    thumbsKey = key;
    for (final card in items) {
      thumbs[card.memory.mediaId] ??= await controller.store.mediaBytes(card.memory.mediaId);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    if (openId != null) {
      return MemoryDetailScreen(
        id: openId!,
        onBack: () => setState(() => openId = null),
      );
    }
    final palette = paletteOf(context);
    final items = controller.store.memoriesForCurrentCouple();

    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
      children: [
        Text('THE LITTLE THINGS MATTER', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
        const SizedBox(height: 8),
        Text('Bizning xotiralar ♡', style: LoveFonts.serif(size: 38, color: palette.ink)),
        const SizedBox(height: 4),
        Text('Har bir surat - bir hikoya.', style: LoveFonts.sans(color: palette.muted)),
        const SizedBox(height: 16),
        PinkButton(
          label: "Xotira qo'shish",
          busy: busy,
          onPressed: () async {
            setState(() {
              busy = true;
              error = '';
            });
            try {
              final picked = await pickMemoryMedia();
              if (picked != null) {
                await controller.addMemory(picked.bytes, picked.name);
              }
            } on LoveStoryException catch (err) {
              setState(() => error = err.message);
            } finally {
              if (mounted) setState(() => busy = false);
            }
          },
        ),
        ErrorText(error),
        const SizedBox(height: 16),
        if (items.isEmpty)
          LoveCard(
            child: Text(
              "Hali xotira yo'q. Birinchi suratni qo'shing ♡",
              textAlign: TextAlign.center,
              style: LoveFonts.sans(color: palette.muted),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return _MemoryTile(
                card: item,
                bytes: thumbs[item.memory.mediaId],
                onOpen: () => setState(() => openId = item.memory.id),
                onShare: () => _shareMemory(context, item, thumbs[item.memory.mediaId]),
              );
            },
          ),
      ],
    );
  }

  Future<void> _shareMemory(BuildContext context, MemoryCard item, Uint8List? bytes) {
    return showLoveSheet(
      context: context,
      child: ShareSheetBody(
        text: '${item.memory.title} — ${formatUzDate(item.memory.createdAt)} · ${item.authorName}',
        preview: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: paletteOf(context).input,
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MemoryThumb(bytes: bytes, kind: item.kind, title: item.memory.title, height: 140),
              ),
              const SizedBox(height: 8),
              Text(formatUzDate(item.memory.createdAt), style: LoveFonts.sans(color: paletteOf(context).muted)),
              Text(item.memory.title, style: LoveFonts.serif(size: 22, color: paletteOf(context).ink)),
              Text(item.authorName, style: LoveFonts.sans(color: paletteOf(context).muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryTile extends StatelessWidget {
  const _MemoryTile({
    required this.card,
    required this.bytes,
    required this.onOpen,
    required this.onShare,
  });

  final MemoryCard card;
  final Uint8List? bytes;
  final VoidCallback onOpen;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MemoryThumb(bytes: bytes, kind: card.kind, title: card.memory.title, height: 220),
            if (card.kind == MediaKind.video)
              const Center(child: Icon(Icons.play_circle_fill, color: Color(0xE6FF4FA3), size: 46)),
            Positioned(
              left: 8,
              top: 8,
              child: _Chip(label: '↗', onTap: onShare),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: _Chip(label: '💬 ${card.commentCount}'),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xD10A040E)],
                  ),
                ),
                child: Text(card.memory.title, style: LoveFonts.sans(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x800C0610),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: LoveFonts.sans(size: 12, color: Colors.white)),
      ),
    );
  }
}

class MemoryDetailScreen extends StatefulWidget {
  const MemoryDetailScreen({super.key, required this.id, required this.onBack});

  final String id;
  final VoidCallback onBack;

  @override
  State<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends State<MemoryDetailScreen> {
  final comment = TextEditingController();
  Uint8List? bytes;
  bool loaded = false;
  static const emojis = ['♡', '😍', '🥰', '😊', '😔', '✨', '🌸', '💌'];

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load(LoveScope.of(context));
  }

  Future<void> _load(LoveStoryController controller) async {
    if (loaded) return;
    loaded = true;
    final memory = controller.store.memoryById(widget.id);
    if (memory == null) return;
    bytes = await controller.store.mediaBytes(memory.mediaId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    final memory = controller.store.memoryById(widget.id);
    if (memory == null) {
      return Text('Xotira topilmadi', style: LoveFonts.sans(color: palette.muted));
    }
    final media = controller.store.mediaById(memory.mediaId);
    final author = controller.store.userById(memory.authorId);
    final comments = controller.store.commentsFor(memory.id);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: GhostButton(label: '← Orqaga', onPressed: widget.onBack),
            ),
            const SizedBox(height: 12),
            Text(memory.title, style: LoveFonts.serif(size: 32, color: palette.ink)),
            Text(
              '${formatUzDate(memory.createdAt)} · ${author?.fullName ?? ''}',
              style: LoveFonts.sans(color: palette.muted),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _openViewer(context, media?.kind ?? MediaKind.image, memory.title),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: media?.kind == MediaKind.video
                    ? _VideoBox(path: controller.store.mediaPath(memory.mediaId), bytes: bytes)
                    : MemoryThumb(bytes: bytes, kind: MediaKind.image, title: memory.title, height: 240),
              ),
            ),
            const SizedBox(height: 18),
            Text('IZOHLAR - ${comments.length}', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.2)),
            ...comments.map((item) {
              final name = controller.store.userById(item.authorId)?.fullName ?? '';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: LoveFonts.sans(weight: FontWeight.w700, color: palette.ink)),
                    Text(item.body, style: LoveFonts.sans(color: palette.ink)),
                    Divider(color: palette.line),
                  ],
                ),
              );
            }),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: comment,
                    style: LoveFonts.sans(color: palette.ink),
                    decoration: const InputDecoration(hintText: 'Mehrli izoh...'),
                    onSubmitted: (_) => _send(controller),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _send(controller),
                  style: IconButton.styleFrom(backgroundColor: palette.pink),
                  icon: const Icon(Icons.send, color: Colors.white, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: emojis
                  .map(
                    (emoji) => ActionChip(
                      label: Text(emoji),
                      onPressed: () => setState(() => comment.text += emoji),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openViewer(BuildContext context, MediaKind kind, String title) async {
    final controller = LoveScope.of(context);
    final memory = controller.store.memoryById(widget.id);
    await showGeneralDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: 'Yopish',
      barrierColor: const Color(0xFF000000),
      pageBuilder: (context, _, _) {
        return SafeArea(
          child: Stack(
            children: [
              Center(
                child: kind == MediaKind.video
                    ? _VideoBox(path: controller.store.mediaPath(memory?.mediaId), bytes: bytes)
                    : (bytes == null
                        ? Text(title, style: LoveFonts.sans(color: Colors.white))
                        : InteractiveViewer(child: Image.memory(bytes!, fit: BoxFit.contain))),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _send(LoveStoryController controller) async {
    await controller.addComment(widget.id, comment.text);
    comment.clear();
  }
}

class _VideoBox extends StatefulWidget {
  const _VideoBox({required this.path, required this.bytes});
  final String? path;
  final Uint8List? bytes;

  @override
  State<_VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<_VideoBox> {
  VideoPlayerController? controller;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final path = widget.path;
    if (path == null) return;
    try {
      final next = VideoPlayerController.file(File(path));
      await next.initialize();
      if (!mounted) {
        await next.dispose();
        return;
      }
      setState(() => controller = next);
    } catch (_) {
      // Linux or unsupported codecs still show a poster.
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = controller;
    if (player == null || !player.value.isInitialized) {
      return Container(
        height: 240,
        color: const Color(0xFF0C0610),
        alignment: Alignment.center,
        child: const Icon(Icons.play_circle_fill, color: Color(0xFFFF4FA3), size: 56),
      );
    }
    return AspectRatio(
      aspectRatio: player.value.aspectRatio == 0 ? 16 / 9 : player.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(player),
          IconButton(
            onPressed: () {
              setState(() {
                player.value.isPlaying ? player.pause() : player.play();
              });
            },
            icon: Icon(
              player.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
              color: Colors.white,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }
}

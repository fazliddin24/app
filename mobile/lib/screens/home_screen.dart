import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import '../format.dart';
import '../models.dart';
import '../pick.dart';
import '../scenery.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool how = false;
  Uint8List? photo;
  Uint8List? avatarA;
  Uint8List? avatarB;
  String? loadedKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMedia(LoveScope.of(context));
  }

  Future<void> _loadMedia(LoveStoryController controller) async {
    final couple = controller.couple;
    if (couple == null) return;
    final me = couple.members.where((m) => m.id == controller.user?.id).firstOrNull ??
        (couple.members.isEmpty ? null : couple.members.first);
    final partner = couple.members.where((m) => m.id != controller.user?.id).firstOrNull;
    final key = '${couple.couple.photoMediaId}|${me?.avatarMediaId}|${partner?.avatarMediaId}';
    if (key == loadedKey) return;
    loadedKey = key;
    photo = await controller.store.mediaBytes(couple.couple.photoMediaId);
    avatarA = await controller.store.mediaBytes(me?.avatarMediaId);
    avatarB = await controller.store.mediaBytes(partner?.avatarMediaId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    final user = controller.user!;
    final couple = controller.couple!;
    final days = daysTogether(couple.couple.startDate);

    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
      children: [
        Row(
          children: [
            Text('♥', style: LoveFonts.serif(size: 28, color: palette.pink)),
            const SizedBox(width: 8),
            Text('LoveStory', style: LoveFonts.serif(size: 30, color: palette.ink)),
            const SizedBox(width: 8),
            Text('♥', style: LoveFonts.serif(size: 28, color: palette.pink)),
          ],
        ),
        const SizedBox(height: 16),
        Text('Salom, ${firstName(user.fullName)}! ♡', style: LoveFonts.serif(size: 38, color: palette.ink)),
        const SizedBox(height: 4),
        Text('🔒 Faqat sizlar uchun', style: LoveFonts.sans(color: palette.muted)),
        const SizedBox(height: 16),
        LoveCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoveAvatar(name: couple.couple.nameA, bytes: avatarA),
                  Container(
                    width: 34,
                    height: 34,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [palette.pink, palette.pinkDeep]),
                    ),
                    child: const Center(child: Text('♥', style: TextStyle(color: Colors.white))),
                  ),
                  LoveAvatar(name: couple.couple.nameB, bytes: avatarB),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${couple.couple.nameA} & ${couple.couple.nameB}',
                style: LoveFonts.script(size: 36, color: palette.ink),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (photo != null)
                        Image.memory(photo!, fit: BoxFit.cover)
                      else
                        const DefaultScenery(),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x11000000), Color(0x880C0610)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: _RoundIcon(
                          icon: Icons.ios_share,
                          onTap: () => _share(context, couple, days),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: _RoundIcon(
                          icon: Icons.photo_camera_outlined,
                          onTap: () => _photoSheet(context, controller),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ShaderMask(
                shaderCallback: (rect) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: controller.theme == LoveTheme.light
                      ? [const Color(0xFF5A2340), palette.pinkDeep]
                      : [Colors.white, palette.pink2],
                ).createShader(rect),
                child: Text(
                  '$days',
                  style: LoveFonts.serif(size: 64, color: Colors.white),
                ),
              ),
              Text('kundan beri birgasiz', style: LoveFonts.sans(color: palette.ink)),
              const SizedBox(height: 4),
              Text(
                'Birgalikdagi sana: ${formatUzDate(couple.couple.startDate)}',
                style: LoveFonts.sans(color: palette.muted),
              ),
            ],
          ),
        ),
        if (couple.memberCount < 2) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: palette.input,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Juftingiz uchun kod: ${couple.couple.inviteCode}',
                    style: LoveFonts.sans(color: palette.ink),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: couple.couple.inviteCode));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kod nusxalandi')),
                      );
                    }
                  },
                  child: Text('Nusxa', style: LoveFonts.sans(color: palette.pink)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        LoveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bizning hikoyamiz', style: LoveFonts.serif(size: 24, color: palette.ink)),
              const SizedBox(height: 8),
              Text(
                'Avvalgi xotiralarimiz shu yerda saqlanadi.',
                style: LoveFonts.sans(color: palette.muted, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LoveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LOVESTORY', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
              const SizedBox(height: 6),
              Text('Ikkingiz uchun bir makon', style: LoveFonts.serif(size: 24, color: palette.ink)),
              const SizedBox(height: 8),
              Text(
                'Kunlaringiz, suratlaringiz va birga tomosha qiladigan kinolaringiz shu yerda, faqat ikkalangiz uchun.',
                style: LoveFonts.sans(color: palette.muted, height: 1.5),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() => how = !how),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text('Qanday foydalaniladi?', style: LoveFonts.sans(color: palette.ink))),
                      Text(how ? '▴' : '▾', style: LoveFonts.sans(color: palette.muted)),
                    ],
                  ),
                ),
              ),
              if (how)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "Xotira qo'shing, Film Roomda xona oching va juftingizni kod bilan taklif qiling. Profil orqali ism, mavzu va parolni yangilang.",
                    style: LoveFonts.sans(color: palette.muted, height: 1.5),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _share(BuildContext context, CoupleView couple, int days) {
    return showLoveSheet(
      context: context,
      child: ShareSheetBody(
        text: '${couple.couple.nameA} & ${couple.couple.nameB} — $days kundan beri birgamiz ♡',
        preview: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF3A1844), Color(0xFF1A0D22)]),
          ),
          child: Column(
            children: [
              Text(
                '${couple.couple.nameA} & ${couple.couple.nameB}',
                style: LoveFonts.script(size: 32, color: Colors.white),
              ),
              Text('$days', style: LoveFonts.serif(size: 42, color: Colors.white)),
              Text('kundan beri birgasiz', style: LoveFonts.sans(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _photoSheet(BuildContext context, LoveStoryController controller) {
    return showLoveSheet(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Juftlik surati', style: LoveFonts.serif(size: 26, color: paletteOf(context).ink)),
          const SizedBox(height: 12),
          PinkButton(
            label: 'Juftlik suratini almashtirish',
            onPressed: () async {
              try {
                final picked = await pickImage();
                if (picked == null) return;
                await controller.store.setCouplePhoto(picked.bytes, picked.name);
                loadedKey = null;
                await controller.refresh();
                if (context.mounted) Navigator.pop(context);
              } on LoveStoryException catch (err) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err.message)));
                }
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Bu karta shu qurilmada yangilanadi.',
            textAlign: TextAlign.center,
            style: LoveFonts.sans(size: 13, color: paletteOf(context).muted),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: 'Standart manzarani qaytarish',
            onPressed: () async {
              await controller.store.clearCouplePhoto();
              loadedKey = null;
              photo = null;
              await controller.refresh();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x73120816),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}

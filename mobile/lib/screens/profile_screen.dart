import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import '../format.dart';
import '../models.dart';
import '../pick.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? avatar;
  String? loadedAvatarId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load(LoveScope.of(context));
  }

  Future<void> _load(LoveStoryController controller) async {
    final id = controller.user?.avatarMediaId;
    if (id == loadedAvatarId) return;
    loadedAvatarId = id;
    avatar = await controller.store.mediaBytes(id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    final user = controller.user!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
      children: [
        Center(
          child: GestureDetector(
            onTap: () async {
              final picked = await pickImage();
              if (picked == null) return;
              await controller.store.setAvatar(picked.bytes, picked.name);
              loadedAvatarId = null;
              avatar = picked.bytes;
              await controller.refresh();
            },
            child: LoveAvatar(name: user.fullName, bytes: avatar, size: 86),
          ),
        ),
        const SizedBox(height: 10),
        Text(firstName(user.fullName), textAlign: TextAlign.center, style: LoveFonts.serif(size: 36, color: palette.ink)),
        const SizedBox(height: 16),
        LoveCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              _row(context, 'Ism', user.fullName, () => _edit(context, 'Ismni o\'zgartirish', user.fullName, (value) {
                    return controller.store.updateProfile(fullName: value);
                  })),
              _row(context, 'Username', user.username, () => _edit(context, 'Username', user.username, (value) {
                    return controller.store.updateProfile(username: value);
                  })),
              _row(context, 'Email', user.email, () => _edit(context, 'Email', user.email, (value) {
                    return controller.store.updateProfile(email: value);
                  })),
              _row(context, 'Parol', '••••••', () => _password(context, controller), last: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LoveCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("KO'RINISH", style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      label: 'Kunduzgi',
                      active: controller.theme == LoveTheme.light,
                      onPressed: () => controller.setTheme(LoveTheme.light),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GhostButton(
                      label: 'Tungi',
                      active: controller.theme == LoveTheme.dark,
                      onPressed: () => controller.setTheme(LoveTheme.dark),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GhostButton(
          label: 'Yangilanishni tekshirish',
          onPressed: () {
            showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: palette.cardSolid,
                title: Text('Yangilanish', style: LoveFonts.serif(size: 26, color: palette.ink)),
                content: Text(
                  'LoveStory $appVersion — ilova yangilangan.',
                  style: LoveFonts.sans(color: const Color(0xFF7DDEA0)),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Yopish', style: LoveFonts.sans(color: palette.pink)),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        PinkButton(label: 'Chiqish', onPressed: () => controller.logout()),
        const SizedBox(height: 16),
        Text(
          "Hisob, juftlik, xotiralar, izohlar, profil va mavzu shu qurilmada saqlanadi. Umumiy server hali ulanmagan.",
          textAlign: TextAlign.center,
          style: LoveFonts.sans(size: 12, color: palette.muted, height: 1.4),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value, VoidCallback onTap, {bool last = false}) {
    final palette = paletteOf(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: palette.line)),
        ),
        child: Row(
          children: [
            Text(label, style: LoveFonts.sans(color: palette.ink)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(value, textAlign: TextAlign.right, style: LoveFonts.sans(color: palette.muted)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    String title,
    String initial,
    Future<void> Function(String value) save,
  ) async {
    final field = TextEditingController(text: initial);
    var error = '';
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            final palette = paletteOf(context);
            return AlertDialog(
              backgroundColor: palette.cardSolid,
              title: Text(title, style: LoveFonts.serif(size: 24, color: palette.ink)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: field, style: LoveFonts.sans(color: palette.ink)),
                  ErrorText(error),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    try {
                      final controller = LoveScope.of(context);
                      await save(field.text);
                      await controller.refresh();
                      if (context.mounted) Navigator.pop(context);
                    } on LoveStoryException catch (err) {
                      setModal(() => error = err.message);
                    }
                  },
                  child: Text('Saqlash', style: LoveFonts.sans(color: palette.pink)),
                ),
              ],
            );
          },
        );
      },
    );
    field.dispose();
  }

  Future<void> _password(BuildContext context, LoveStoryController controller) async {
    final current = TextEditingController();
    final next = TextEditingController();
    final repeat = TextEditingController();
    var error = '';
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModal) {
            final palette = paletteOf(context);
            return AlertDialog(
              backgroundColor: palette.cardSolid,
              title: Text("Parolni o'zgartirish", style: LoveFonts.serif(size: 24, color: palette.ink)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: current, obscureText: true, decoration: const InputDecoration(labelText: 'Joriy parol')),
                  TextField(controller: next, obscureText: true, decoration: const InputDecoration(labelText: 'Yangi parol')),
                  TextField(controller: repeat, obscureText: true, decoration: const InputDecoration(labelText: 'Takrorlang')),
                  ErrorText(error),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    try {
                      await controller.store.changePassword(
                        current: current.text,
                        next: next.text,
                        repeat: repeat.text,
                      );
                      if (context.mounted) Navigator.pop(context);
                    } on LoveStoryException catch (err) {
                      setModal(() => error = err.message);
                    }
                  },
                  child: Text('Saqlash', style: LoveFonts.sans(color: palette.pink)),
                ),
              ],
            );
          },
        );
      },
    );
    current.dispose();
    next.dispose();
    repeat.dispose();
  }
}

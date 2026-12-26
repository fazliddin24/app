import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'controller.dart';
import 'format.dart';
import 'models.dart';
import 'theme.dart';

class LoveScope extends InheritedNotifier<LoveStoryController> {
  const LoveScope({
    super.key,
    required LoveStoryController controller,
    required super.child,
  }) : super(notifier: controller);

  static LoveStoryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LoveScope>();
    assert(scope != null, 'LoveScope topilmadi');
    return scope!.notifier!;
  }
}

LovePalette paletteOf(BuildContext context) {
  return LovePalette.of(LoveScope.of(context).theme);
}

class LoveCard extends StatelessWidget {
  const LoveCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: palette.shadow, blurRadius: 28, offset: const Offset(0, 16)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: palette.line),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class PinkButton extends StatelessWidget {
  const PinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: palette.pinkDeep.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: busy ? null : onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(colors: [palette.pink2, palette.pinkDeep]),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  busy ? 'Kuting...' : label,
                  textAlign: TextAlign.center,
                  style: LoveFonts.sans(size: 16, weight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.active = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: active ? palette.pink : palette.input,
          foregroundColor: active ? Colors.white : palette.ink,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: StadiumBorder(side: BorderSide(color: active ? Colors.transparent : palette.line)),
        ),
        child: Text(label, style: LoveFonts.sans(weight: FontWeight.w700, color: active ? Colors.white : palette.ink)),
      ),
    );
  }
}

class LoveField extends StatelessWidget {
  const LoveField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: LoveFonts.sans(size: 13, color: palette.muted)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            onSubmitted: onSubmitted,
            style: LoveFonts.sans(color: palette.ink),
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: suffix,
            ),
          ),
        ],
      ),
    );
  }
}

class LoveTabs extends StatelessWidget {
  const LoveTabs({
    super.key,
    required this.left,
    required this.right,
    required this.leftActive,
    required this.onLeft,
    required this.onRight,
  });

  final String left;
  final String right;
  final bool leftActive;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    Widget tab(String label, bool active, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: active
                  ? LinearGradient(colors: [palette.pink2, palette.pinkDeep])
                  : null,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: LoveFonts.sans(
                weight: FontWeight.w700,
                color: active ? Colors.white : palette.muted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: palette.input,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(children: [tab(left, leftActive, onLeft), tab(right, !leftActive, onRight)]),
    );
  }
}

class LoveAvatar extends StatelessWidget {
  const LoveAvatar({
    super.key,
    required this.name,
    this.bytes,
    this.size = 58,
  });

  final String name;
  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
        gradient: const LinearGradient(colors: [Color(0xFFFF4FA3), Color(0xFF7B5CFF)]),
      ),
      clipBehavior: Clip.antiAlias,
      child: bytes != null
          ? Image.memory(bytes!, fit: BoxFit.cover)
          : Center(
              child: Text(
                initials(name),
                style: LoveFonts.sans(
                  size: size * 0.32,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
    );
  }
}

class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(message, style: LoveFonts.sans(size: 14, color: const Color(0xFFFF8AA8))),
    );
  }
}

Future<void> showLoveSheet({
  required BuildContext context,
  required Widget child,
}) {
  final palette = paletteOf(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.cardSolid,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(16, 18, 16, 28 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(child: child),
    ),
  );
}

class ShareSheetBody extends StatefulWidget {
  const ShareSheetBody({
    super.key,
    required this.text,
    required this.preview,
  });

  final String text;
  final Widget preview;

  @override
  State<ShareSheetBody> createState() => _ShareSheetBodyState();
}

class _ShareSheetBodyState extends State<ShareSheetBody> {
  String toast = '';

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ulashish', style: LoveFonts.serif(size: 26, color: palette.ink)),
        const SizedBox(height: 12),
        widget.preview,
        const SizedBox(height: 14),
        PinkButton(
          label: 'Telegram',
          onPressed: () async {
            final uri = Uri.parse(
              'https://t.me/share/url?text=${Uri.encodeComponent(widget.text)}',
            );
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
        ),
        const SizedBox(height: 8),
        GhostButton(
          label: 'Instagram Stories',
          onPressed: () async {
            try {
              await SharePlus.instance.share(ShareParams(text: widget.text, title: 'LoveStory'));
            } catch (_) {
              await Clipboard.setData(ClipboardData(text: widget.text));
              if (mounted) {
                setState(() => toast = 'Matn nusxalandi. Instagram Stories uchun joylashtiring.');
              }
            }
          },
        ),
        if (toast.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(toast, textAlign: TextAlign.center, style: LoveFonts.sans(color: const Color(0xFF7DDEA0))),
          ),
      ],
    );
  }
}

class MemoryThumb extends StatelessWidget {
  const MemoryThumb({
    super.key,
    required this.bytes,
    required this.kind,
    required this.title,
    this.height = 190,
  });

  final Uint8List? bytes;
  final MediaKind kind;
  final String title;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (bytes == null) {
      return Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Text(title, textAlign: TextAlign.center, style: LoveFonts.sans(color: Colors.white)),
      );
    }
    if (kind == MediaKind.video) {
      return Container(
        height: height,
        color: const Color(0xFF1A1024),
        alignment: Alignment.center,
        child: const Icon(Icons.play_circle_fill, color: Color(0xFFFF4FA3), size: 48),
      );
    }
    return Image.memory(bytes!, height: height, width: double.infinity, fit: BoxFit.cover);
  }
}

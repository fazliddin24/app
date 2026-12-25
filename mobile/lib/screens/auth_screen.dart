import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool showPassword = false;
  bool busy = false;
  String error = '';
  final login = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();
  final username = TextEditingController();
  final email = TextEditingController();

  @override
  void dispose() {
    login.dispose();
    password.dispose();
    fullName.dispose();
    username.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final controller = LoveScope.of(context);
    setState(() {
      busy = true;
      error = '';
    });
    try {
      if (register) {
        await controller.register(
          fullName: fullName.text,
          username: username.text,
          email: email.text,
          password: password.text,
        );
      } else {
        await controller.login(login: login.text, password: password.text);
      }
    } on LoveStoryException catch (err) {
      setState(() => error = err.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
      children: [
        Text('WELCOME TO LOVESTORY', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
        const SizedBox(height: 8),
        Text('Bu hikoya sizniki.', style: LoveFonts.serif(size: 40, color: palette.ink)),
        const SizedBox(height: 6),
        Text(
          'Kirish yoki yangi hisob yaratish orqali boshlang.',
          style: LoveFonts.sans(color: palette.muted),
        ),
        const SizedBox(height: 18),
        LoveCard(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          child: Column(
            children: [
              LoveTabs(
                left: 'Kirish',
                right: "Ro'yxatdan o'tish",
                leftActive: !register,
                onLeft: () => setState(() => register = false),
                onRight: () => setState(() => register = true),
              ),
              const SizedBox(height: 16),
              if (register) ...[
                LoveField(label: "To'liq ismingiz", controller: fullName, hint: 'Fazliddin Aminov'),
                LoveField(label: 'Username', controller: username, hint: 'fazliddin'),
                LoveField(label: 'Email manzil', controller: email, hint: 'siz@email.com', keyboardType: TextInputType.emailAddress),
              ] else
                LoveField(label: 'Username yoki email', controller: login),
              LoveField(
                label: 'Parol',
                controller: password,
                hint: 'Kamida 6 ta belgi',
                obscure: !showPassword,
                suffix: IconButton(
                  onPressed: () => setState(() => showPassword = !showPassword),
                  icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility, color: palette.muted),
                ),
              ),
              ErrorText(error),
              PinkButton(
                label: register ? 'Hisob yaratish ♡' : 'Kirish ♡',
                busy: busy,
                onPressed: submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CoupleSetupScreen extends StatefulWidget {
  const CoupleSetupScreen({super.key});

  @override
  State<CoupleSetupScreen> createState() => _CoupleSetupScreenState();
}

class _CoupleSetupScreenState extends State<CoupleSetupScreen> {
  bool join = false;
  String error = '';
  String invite = '';
  DateTime startDate = DateTime.now();
  final nameA = TextEditingController();
  final nameB = TextEditingController();
  final inviteCode = TextEditingController();
  bool primed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (primed) return;
    primed = true;
    final user = LoveScope.of(context).user;
    if (user != null && nameA.text.isEmpty) {
      nameA.text = user.fullName.split(' ').first;
    }
  }

  @override
  void dispose() {
    nameA.dispose();
    nameB.dispose();
    inviteCode.dispose();
    super.dispose();
  }

  Future<void> create() async {
    final controller = LoveScope.of(context);
    setState(() => error = '');
    try {
      final couple = await controller.createCouple(
        nameA: nameA.text,
        nameB: nameB.text,
        startDate:
            '${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
      );
      if (mounted) setState(() => invite = couple.inviteCode);
    } on LoveStoryException catch (err) {
      setState(() => error = err.message);
    }
  }

  Future<void> joinCouple() async {
    final controller = LoveScope.of(context);
    setState(() => error = '');
    try {
      await controller.joinCouple(inviteCode.text);
    } on LoveStoryException catch (err) {
      setState(() => error = err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = LoveScope.of(context);
    final palette = paletteOf(context);
    final user = controller.user!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
      children: [
        Text('LOVESTORY', style: LoveFonts.sans(size: 11, weight: FontWeight.w700, color: palette.pink, letterSpacing: 2.4)),
        const SizedBox(height: 8),
        Text('Salom, ${user.fullName.split(' ').first}!', style: LoveFonts.serif(size: 40, color: palette.ink)),
        const SizedBox(height: 6),
        Text("Juftlikni yarating yoki taklif kodi bilan qo'shiling.", style: LoveFonts.sans(color: palette.muted)),
        const SizedBox(height: 8),
        Text(
          "Bu versiyada hisoblar va juftlik shu qurilmada saqlanadi. Ikkinchi odam shu telefonda o'z hisobi bilan kod orqali qo'shilishi mumkin.",
          style: LoveFonts.sans(size: 13, color: palette.muted, height: 1.4),
        ),
        const SizedBox(height: 18),
        LoveCard(
          child: Column(
            children: [
              LoveTabs(
                left: 'Yaratish',
                right: "Qo'shilish",
                leftActive: !join,
                onLeft: () => setState(() => join = false),
                onRight: () => setState(() => join = true),
              ),
              const SizedBox(height: 16),
              if (!join) ...[
                LoveField(label: 'Sizning ismingiz', controller: nameA),
                LoveField(label: 'Juftingiz ismi', controller: nameB),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Birgalikdagi sana', style: LoveFonts.sans(size: 13, color: palette.muted)),
                ),
                const SizedBox(height: 6),
                GhostButton(
                  label:
                      '${startDate.day.toString().padLeft(2, '0')}.${startDate.month.toString().padLeft(2, '0')}.${startDate.year}',
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: startDate,
                      firstDate: DateTime(1970),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => startDate = picked);
                  },
                ),
                const SizedBox(height: 12),
                ErrorText(error),
                PinkButton(label: 'Juftlik yaratish ♡', onPressed: create),
              ] else ...[
                LoveField(label: 'Taklif kodi', controller: inviteCode, hint: 'ABC123'),
                ErrorText(error),
                PinkButton(label: "Qo'shilish ♡", onPressed: joinCouple),
              ],
              if (invite.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('Taklif kodi: $invite', style: LoveFonts.sans(color: const Color(0xFF7DDEA0))),
                ),
              const SizedBox(height: 12),
              GhostButton(label: 'Chiqish', onPressed: () => controller.logout()),
            ],
          ),
        ),
      ],
    );
  }
}

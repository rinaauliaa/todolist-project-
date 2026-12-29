import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/services/auth_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/widgets/common/custom_button.dart';
import 'package:todolist_flutter/widgets/common/custom_text_field.dart';
import 'package:todolist_flutter/screens/todo/home_screen.dart';

import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool obscure = true, loading = false;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message('Email dan kata sandi wajib diisi.');
      return;
    }
    setState(() => loading = true);
    try {
      await AuthService().login(email.text.trim(), password.text);
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) => showErrorMessage(context, text);
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: body());
  }

  Widget body() => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: 224),
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.deepRose],
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 250;
                    return Stack(
                      children: [
                        Positioned(
                          right: -44,
                          top: -62,
                          child: _DecorativeCircle(
                            size: 164,
                            color: AppColors.pastelPink.withValues(alpha: .45),
                          ),
                        ),
                        Positioned(
                          right: 20,
                          bottom: -64,
                          child: _DecorativeCircle(
                            size: 136,
                            color: AppColors.pastelPink.withValues(alpha: .55),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.pastelPink,
                                            borderRadius: BorderRadius.circular(
                                              11,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            color: AppColors.deepRose,
                                            size: 23,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Flexible(
                                          child: Text(
                                            'PINKTASK',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.background,
                                              fontSize: compact ? 11 : 13,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: compact ? 1.2 : 2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: compact ? 74 : 92,
                                  child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.topRight,
                                    child: _TaskIllustration(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Beri ruang untuk\nhari yang lebih baik.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 23 : 27,
                                height: 1.12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Langkah kecil, tertata dengan indah.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .76),
                                fontSize: compact ? 12 : 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: AppColors.pastelPink.withValues(alpha: .7),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkText.withValues(alpha: .07),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat Datang Kembali',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Masuk untuk melanjutkan aktivitasmu.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 26),
                    CustomTextField(
                      controller: email,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.mutedRose,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: password,
                      label: 'Kata Sandi',
                      obscureText: obscure,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.mutedRose,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        color: AppColors.secondaryText,
                        icon: Icon(
                          obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    CustomButton(
                      label: 'Masuk',
                      onPressed: submit,
                      loading: loading,
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(text: 'Belum punya akun? '),
                              TextSpan(
                                text: 'Daftar',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 7,
                    runSpacing: 4,
                    children: [
                      const Icon(
                        Icons.spa_outlined,
                        color: AppColors.pastelPink,
                        size: 16,
                      ),
                      Text(
                        'Cara yang lebih tenang untuk mengatur harianmu',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.darkText.withValues(alpha: .65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _TaskIllustration extends StatelessWidget {
  const _TaskIllustration();

  @override
  Widget build(BuildContext context) => Container(
    width: 106,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: AppColors.darkText.withValues(alpha: .16),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'PROGRES',
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 7,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .5,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              '75%',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: const LinearProgressIndicator(
            value: .75,
            minHeight: 4,
            color: AppColors.primary,
            backgroundColor: AppColors.softPink,
          ),
        ),
        const SizedBox(height: 8),
        const _TaskIllustrationRow(checked: true, lineColor: AppColors.primary),
        const SizedBox(height: 6),
        const _TaskIllustrationRow(
          checked: false,
          lineColor: AppColors.mutedRose,
        ),
        const SizedBox(height: 6),
        const _TaskIllustrationRow(
          checked: false,
          lineColor: AppColors.pastelPink,
        ),
      ],
    ),
  );
}

class _TaskIllustrationRow extends StatelessWidget {
  const _TaskIllustrationRow({required this.checked, required this.lineColor});

  final bool checked;
  final Color lineColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        checked ? Icons.check_circle_rounded : Icons.circle_outlined,
        size: 13,
        color: checked ? AppColors.primary : AppColors.mutedRose,
      ),
      const SizedBox(width: 6),
      Container(
        width: checked ? 38 : 46,
        height: 4,
        decoration: BoxDecoration(
          color: lineColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    ],
  );
}

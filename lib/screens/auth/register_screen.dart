import 'package:material_ui/material_ui.dart';

import 'package:todolist_flutter/config/app_colors.dart';
import 'package:todolist_flutter/services/auth_service.dart';
import 'package:todolist_flutter/utils/app_feedback.dart';
import 'package:todolist_flutter/widgets/common/custom_button.dart';
import 'package:todolist_flutter/widgets/common/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool obscure = true, loading = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.isEmpty) {
      message('Semua kolom wajib diisi.');
      return;
    }
    setState(() => loading = true);
    try {
      await AuthService().register(
        name.text.trim(),
        email.text.trim(),
        password.text,
      );
      if (mounted) {
        showSuccessMessage(context, 'Registrasi berhasil. Silakan masuk.');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) => showErrorMessage(context, text);

  Widget brandHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.deepRose],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                brandName(),
                const SizedBox(height: 20),
                headerTitle(),
                const SizedBox(height: 8),
                headerSubtitle(),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.pastelPink.withValues(alpha: .45),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: AppColors.background,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget brandName() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.pastelPink,
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppColors.deepRose,
            size: 23,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'PINKTASK',
          style: TextStyle(
            color: AppColors.background,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget headerTitle() {
    return const Text(
      'Mulai hari yang\nlebih teratur.',
      style: TextStyle(
        color: Colors.white,
        fontSize: 26,
        height: 1.12,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget headerSubtitle() {
    return Text(
      'Satu akun untuk semua tugasmu.',
      style: TextStyle(
        color: Colors.white.withValues(alpha: .76),
        fontSize: 13,
      ),
    );
  }

  Widget registerForm() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.pastelPink.withValues(alpha: .7)),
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
          formTitle(),
          const SizedBox(height: 5),
          formSubtitle(),
          const SizedBox(height: 26),
          nameField(),
          const SizedBox(height: 16),
          emailField(),
          const SizedBox(height: 16),
          passwordField(),
          const SizedBox(height: 26),
          CustomButton(label: 'Daftar', onPressed: submit, loading: loading),
          const SizedBox(height: 10),
          loginButton(),
        ],
      ),
    );
  }

  Widget formTitle() {
    return const Text(
      'Buat Akun',
      style: TextStyle(
        color: AppColors.darkText,
        fontSize: 25,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget formSubtitle() {
    return const Text(
      'Lengkapi data berikut untuk memulai.',
      style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
    );
  }

  Widget nameField() {
    return CustomTextField(
      controller: name,
      label: 'Nama',
      prefixIcon: const Icon(
        Icons.person_outline_rounded,
        color: AppColors.mutedRose,
        size: 20,
      ),
    );
  }

  Widget emailField() {
    return CustomTextField(
      controller: email,
      label: 'Email',
      keyboardType: TextInputType.emailAddress,
      prefixIcon: const Icon(
        Icons.mail_outline_rounded,
        color: AppColors.mutedRose,
        size: 20,
      ),
    );
  }

  Widget passwordField() {
    return CustomTextField(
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
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    );
  }

  Widget loginButton() {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: RichText(
          text: const TextSpan(
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
            children: [
              TextSpan(text: 'Sudah punya akun? '),
              TextSpan(
                text: 'Masuk',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget body() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                brandHeader(),
                const SizedBox(height: 22),
                registerForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: body());
  }
}

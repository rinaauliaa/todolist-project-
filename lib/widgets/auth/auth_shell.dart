import 'package:material_ui/material_ui.dart';

const authPink = Color(0xFFD45D85);
const authTextPink = Color(0xFFA83C63);

class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.fields,
    required this.buttonText,
    required this.onSubmit,
    required this.footer,
    this.loading = false,
  });
  final String title, buttonText;
  final List<Widget> fields;
  final VoidCallback? onSubmit;
  final Widget footer;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: body());
  }

  Widget body() => Stack(
    children: [
      SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const _IllustrationHeader(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 22, 26, 20),
                      child: Column(
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF382A31),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...fields,
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: onSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: authPink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              child: loading
                                  ? const SizedBox(
                                      width: 21,
                                      height: 21,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      buttonText,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 19),
                          footer,
                          const SizedBox(height: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFFE4C4D2),
                            size: 25,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    this.password = false,
    this.visible = false,
    this.onVisibilityChanged,
    this.keyboardType,
  });
  final TextEditingController controller;
  final String label;
  final bool password, visible;
  final VoidCallback? onVisibilityChanged;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: password && !visible,
      style: const TextStyle(fontSize: 13, color: Color(0xFF382A31)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: authTextPink),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.only(bottom: 7),
        isDense: true,
        suffixIcon: password
            ? IconButton(
                icon: Icon(
                  visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 19,
                  color: authTextPink,
                ),
                onPressed: onVisibilityChanged,
              )
            : null,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFF0D3DE)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: authPink, width: 1.5),
        ),
      ),
    ),
  );
}

class _IllustrationHeader extends StatelessWidget {
  const _IllustrationHeader();
  @override
  Widget build(BuildContext context) => ClipRRect(
    child: SizedBox(
      height: 204,
      width: double.infinity,
      child: CustomPaint(painter: _HeaderPainter()),
    ),
  );
}

class _HeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF8D7E3),
    );
    final cloud = Paint()..color = const Color(0xFFFFF7FA);
    final path = Path()
      ..moveTo(0, 160)
      ..quadraticBezierTo(45, 145, 78, 164)
      ..quadraticBezierTo(123, 130, 155, 165)
      ..quadraticBezierTo(190, 178, size.width, 143)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, cloud);
    _balloon(canvas, const Offset(66, 54), 42, const Color(0xFFE58AA8), 1);
    _balloon(canvas, const Offset(158, 104), 28, const Color(0xFFF3B8CC), .75);
  }

  void _balloon(
    Canvas c,
    Offset center,
    double radius,
    Color color,
    double opacity,
  ) {
    final p = Paint()..color = color.withValues(alpha: opacity);
    final shape = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..cubicTo(
        center.dx - radius * 1.5,
        center.dy - radius * .8,
        center.dx - radius * .8,
        center.dy + radius * .8,
        center.dx,
        center.dy + radius,
      )
      ..cubicTo(
        center.dx + radius * .8,
        center.dy + radius * .8,
        center.dx + radius * 1.5,
        center.dy - radius * .8,
        center.dx,
        center.dy - radius,
      )
      ..close();
    c.drawPath(shape, p);
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * .2;
    c.drawArc(
      Rect.fromCircle(center: center, radius: radius * .8),
      -1.8,
      2.9,
      false,
      stripe,
    );
    c.drawLine(
      Offset(center.dx, center.dy + radius),
      Offset(center.dx, center.dy + radius + 20),
      p..strokeWidth = 1,
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius + 22),
        width: radius * .34,
        height: radius * .24,
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

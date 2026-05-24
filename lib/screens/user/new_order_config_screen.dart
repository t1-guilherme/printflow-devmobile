import 'package:flutter/material.dart';
import 'new_order_review_screen.dart';

class NewOrderConfigScreen extends StatefulWidget {
  final String fileName;
  const NewOrderConfigScreen({super.key, required this.fileName});

  @override
  State<NewOrderConfigScreen> createState() => _NewOrderConfigScreenState();
}

class _NewOrderConfigScreenState extends State<NewOrderConfigScreen> {
  String _colorType = "Preto e Branco";
  String _sides = "Sim";
  int _copies = 1;
  String _finishing = "Sem acabamento";

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB);
    final Color cardColor = isDark ? const Color(0xFF161B22) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    const Color primaryBlue = Color(0xFF0055FF);
    const Color primaryYellow = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: textColor),
        title: Column(
          children: [
            Text("Configuração",
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            const Text("Passo 2 de 3",
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
              child: CustomPaint(painter: WavePainter(isDark: isDark))),
          Column(
            children: [
              _buildProgressIndicator(isDark, primaryBlue),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle("Tipo de Impressão"),
                      _toggleButtons(
                          ["Preto e Branco", "Colorido"],
                          _colorType,
                          (val) => setState(() => _colorType = val),
                          isDark,
                          primaryBlue,
                          cardColor),
                      const SizedBox(height: 25),
                      _sectionTitle("Frente e Verso"),
                      _toggleButtons(
                          ["Sim", "Não"],
                          _sides,
                          (val) => setState(() => _sides = val),
                          isDark,
                          primaryBlue,
                          cardColor),
                      const SizedBox(height: 25),
                      _sectionTitle("Quantidade de Cópias"),
                      _counter(isDark, textColor, cardColor),
                      const SizedBox(height: 25),
                      _sectionTitle("Acabamento"),
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            _finishingOption(
                                "Sem acabamento", textColor, primaryBlue),
                            const Divider(height: 1, indent: 20, endIndent: 20),
                            _finishingOption(
                                "Grampeado", textColor, primaryBlue),
                            const Divider(height: 1, indent: 20, endIndent: 20),
                            _finishingOption("Encadernado (Espiral)", textColor,
                                primaryBlue),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
              _footerButtons(textColor, primaryYellow, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(bool isDark, Color primaryBlue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: primaryBlue, size: 28),
          _line(true, isDark, primaryBlue),
          _dot(true, "2", primaryBlue),
          _line(false, isDark, primaryBlue),
          _dot(false, "3", primaryBlue),
        ],
      ),
    );
  }

  Widget _dot(bool active, String text, Color primaryBlue) => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
            color: active ? primaryBlue : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
                color: active ? primaryBlue : Colors.grey.shade400, width: 2)),
        child: Center(
            child: Text(text,
                style: TextStyle(
                    color: active ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 12))),
      );

  Widget _line(bool active, bool isDark, Color primaryBlue) => Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      color: active
          ? primaryBlue
          : (isDark ? Colors.white10 : Colors.grey.shade300));

  Widget _sectionTitle(String title) => Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 12),
      child: Text(title.toUpperCase(),
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontSize: 11,
              letterSpacing: 0.5)));

  Widget _toggleButtons(
          List<String> options,
          String current,
          Function(String) onTap,
          bool isDark,
          Color primaryBlue,
          Color cardColor) =>
      Row(
        children: options.map((opt) {
          bool selected = current == opt;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(opt),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: selected ? primaryBlue : cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: selected
                          ? primaryBlue
                          : (isDark ? Colors.white10 : Colors.grey.shade200)),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                              color: primaryBlue.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4))
                        ]
                      : [],
                ),
                child: Center(
                    child: Text(opt,
                        style: TextStyle(
                            color: selected
                                ? Colors.white
                                : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: FontWeight.bold))),
              ),
            ),
          );
        }).toList(),
      );

  Widget _counter(bool isDark, Color textColor, Color cardColor) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: cardColor,
            border: Border.all(
                color: isDark ? Colors.white10 : Colors.grey.shade200),
            borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
                onPressed: () => setState(() => _copies > 1 ? _copies-- : null),
                icon: Icon(Icons.remove_circle_outline,
                    color: _copies > 1 ? Colors.redAccent : Colors.grey)),
            Text("$_copies ${(_copies > 1 ? 'cópias' : 'cópia')}",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor)),
            IconButton(
                onPressed: () => setState(() => _copies++),
                icon: const Icon(Icons.add_circle_outline,
                    color: Color(0xFF0055FF))),
          ],
        ),
      );

  Widget _finishingOption(String title, Color textColor, Color primaryBlue) =>
      RadioListTile(
        title: Text(title,
            style: TextStyle(
                color: textColor, fontSize: 15, fontWeight: FontWeight.w500)),
        value: title,
        groupValue: _finishing,
        onChanged: (val) => setState(() => _finishing = val.toString()),
        activeColor: primaryBlue,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      );

  Widget _footerButtons(Color textColor, Color primaryYellow, bool isDark) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
        child: Row(
          children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: BorderSide(
                            color:
                                isDark ? Colors.white10 : Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    child: Text("Voltar",
                        style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontWeight: FontWeight.bold)))),
            const SizedBox(width: 15),
            Expanded(
                child: ElevatedButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NewOrderReviewScreen(
                                fileName: widget.fileName,
                                colorType: _colorType,
                                sides: _sides,
                                copies: _copies,
                                finishing: _finishing))),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    child: const Text("Próximo",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)))),
          ],
        ),
      );
}

class WavePainter extends CustomPainter {
  final bool isDark;
  WavePainter({required this.isDark});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color =
        isDark ? Colors.white.withOpacity(0.02) : Colors.grey.shade100;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.75,
          size.width * 0.5, size.height * 0.85)
      ..quadraticBezierTo(
          size.width * 0.8, size.height * 0.95, size.width, size.height * 0.8)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

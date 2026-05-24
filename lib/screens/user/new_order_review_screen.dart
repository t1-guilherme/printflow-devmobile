import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/order_model.dart';
import '../../models/database_service.dart';

class NewOrderReviewScreen extends StatefulWidget {
  final String fileName;
  final String colorType;
  final String sides;
  final int copies;
  final String finishing;

  const NewOrderReviewScreen({
    super.key,
    required this.fileName,
    required this.colorType,
    required this.sides,
    required this.copies,
    required this.finishing,
  });

  @override
  State<NewOrderReviewScreen> createState() => _NewOrderReviewScreenState();
}

class _NewOrderReviewScreenState extends State<NewOrderReviewScreen> {
  bool _isLoading = false;

  Future<void> _enviarPedido() async {
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw "Usuário não autenticado.";

      final novoPedido = OrderModel(
        userId: user.uid,
        fileName: widget.fileName,
        colorType: widget.colorType,
        sides: widget.sides,
        copies: widget.copies,
        finishing: widget.finishing,
        status: 'Pendente',
        createdAt: DateTime.now(),
      );

      await DatabaseService().createOrder(novoPedido);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Pedido enviado com sucesso!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB);
    final Color cardColor = isDark ? const Color(0xFF161B22) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    const Color primaryBlue = Color(0xFF0055FF);
    const Color primaryYellow = Color(0xFFFFC107);

    double unitPrice = widget.colorType.contains("Colorido") ? 0.50 : 0.15;
    double totalValue = widget.copies * unitPrice;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: BackButton(color: textColor),
        title: Column(
          children: [
            Text("Revisão",
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            const Text("Passo 3 de 3",
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
              child: CustomPaint(painter: WavePainter(isDark: isDark))),
          Column(
            children: [
              _buildProgressHeader(isDark, primaryBlue),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Resumo do Arquivo",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.grey.shade100),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 10)
                                ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.picture_as_pdf,
                                  color: Colors.red, size: 28),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                widget.fileName,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: textColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      _rowInfo(
                          "Tipo de Impressão", widget.colorType, textColor),
                      _rowInfo("Frente e Verso", widget.sides, textColor),
                      _rowInfo(
                          "Total de Cópias", "${widget.copies}", textColor),
                      _rowInfo(
                          "Tipo de Acabamento", widget.finishing, textColor),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Divider(height: 1),
                      ),
                      Text("Estimativa de Valores",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 15),
                      _estBox(
                          "Total a pagar",
                          "R\$ ${totalValue.toStringAsFixed(2)}",
                          cardColor,
                          primaryBlue,
                          isPrice: true),
                      _estBox(
                          "Tempo de espera", "~ 30 min", cardColor, textColor),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt,
                              color: Colors.green.shade400, size: 16),
                          const SizedBox(width: 5),
                          const Text("Fila de impressão baixa",
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              _buildFooter(context, textColor, primaryYellow, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader(bool isDark, Color primaryBlue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: primaryBlue, size: 28),
          _line(true, isDark, primaryBlue),
          Icon(Icons.check_circle, color: primaryBlue, size: 28),
          _line(true, isDark, primaryBlue),
          _dot(true, "3", primaryBlue),
        ],
      ),
    );
  }

  Widget _dot(bool active, String text, Color primaryBlue) => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
            color: active ? primaryBlue : Colors.transparent,
            shape: BoxShape.circle),
        child: Center(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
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

  Widget _rowInfo(String label, String value, Color textColor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    fontSize: 14)),
          ],
        ),
      );

  Widget _estBox(String label, String value, Color cardColor, Color valueColor,
          {bool isPrice = false}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: valueColor.withOpacity(0.1))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: isPrice ? valueColor.withOpacity(0.8) : Colors.grey,
                    fontWeight: isPrice ? FontWeight.bold : FontWeight.normal)),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: valueColor)),
          ],
        ),
      );

  Widget _buildFooter(BuildContext context, Color textColor,
          Color primaryYellow, bool isDark) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(25, 10, 25, 40),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  side: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("Voltar",
                    style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _enviarPedido,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryYellow,
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.black87))
                    : const Text("Enviar Pedido",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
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

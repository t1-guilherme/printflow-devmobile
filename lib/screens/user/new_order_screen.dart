import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'new_order_config_screen.dart';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  PlatformFile? _selectedFile;

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png'],
      );
      if (result != null) setState(() => _selectedFile = result.files.first);
    } catch (e) {
      debugPrint("Erro ao selecionar ficheiro: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Padrão de cores do Login/Registro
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
            Text("Novo Pedido",
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            const Text("Passo 1 de 3",
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Mantendo o padrão de ondas do fundo
          Positioned.fill(
              child: CustomPaint(painter: WavePainter(isDark: isDark))),

          Column(
            children: [
              _buildProgressIndicator(1, isDark, primaryBlue),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // Container de Upload Estilizado
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 45, horizontal: 20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.grey.shade200),
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  )
                                ],
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.cloud_upload_outlined,
                                size: 70, color: primaryBlue),
                            const SizedBox(height: 20),
                            Text("Envie seu arquivo",
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: textColor)),
                            const SizedBox(height: 8),
                            const Text("PDF, DOC, JPG ou PNG",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 14)),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: 200,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _pickFile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15)),
                                ),
                                child: const Text("Explorar",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Preview do Arquivo Selecionado
                      if (_selectedFile != null)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color:
                                isDark ? const Color(0xFF1C2128) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: primaryBlue.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.insert_drive_file,
                                  color: Colors.redAccent, size: 30),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_selectedFile!.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                        "${(_selectedFile!.size / 1024).toStringAsFixed(1)} KB",
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                              ),
                              IconButton(
                                  onPressed: () =>
                                      setState(() => _selectedFile = null),
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.grey)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Botão de Próximo
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    onPressed: _selectedFile == null
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => NewOrderConfigScreen(
                                    fileName: _selectedFile!.name))),
                    child: const Text("Próximo",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(int step, bool isDark, Color primaryBlue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _dot(true, "1", primaryBlue),
          _line(false, isDark, primaryBlue),
          _dot(false, "2", primaryBlue),
          _line(false, isDark, primaryBlue),
          _dot(false, "3", primaryBlue),
        ],
      ),
    );
  }

  Widget _dot(bool active, String text, Color primaryBlue) => Container(
        width: 32,
        height: 32,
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
                    fontSize: 13))),
      );

  Widget _line(bool active, bool isDark, Color primaryBlue) => Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      color: active
          ? primaryBlue
          : (isDark ? Colors.white10 : Colors.grey.shade300));
}

// Reutilizando o WavePainter para consistência visual
class WavePainter extends CustomPainter {
  final bool isDark;
  WavePainter({required this.isDark});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color =
        isDark ? Colors.white.withOpacity(0.03) : Colors.grey.shade100;
    final path1 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.80,
          size.width * 0.5, size.height * 0.88)
      ..quadraticBezierTo(
          size.width * 0.75, size.height * 0.95, size.width, size.height * 0.85)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path1, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

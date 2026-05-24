import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../models/database_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _acceptTerms = false;

  // --- ALTERADO DE "Geral" PARA "Departamento" ---
  final List<String> _departments = [
    "Administração",
    "Financeiro",
    "Comercial",
    "Logística",
    "Produção",
    "TI / Suporte",
    "Recursos Humanos",
    "Departamento" // <--- Mudado aqui
  ];
  String _selectedDepartment =
      "Departamento"; // <--- Valor padrão inicial mudado aqui

  String? _validatePassword(String value) {
    if (value.length < 8) return "Mínimo 8 caracteres";
    if (!RegExp(r'^(?=.*[A-Z])').hasMatch(value))
      return "Falta uma letra maiúscula";
    if (!RegExp(r'^(?=.*[a-z])').hasMatch(value))
      return "Falta uma letra minúscula";
    if (!RegExp(r'^(?=.*[0-9])').hasMatch(value)) return "Falta um número";
    if (!RegExp(r'^(?=.*?[!@#\$&*~])').hasMatch(value))
      return "Falta um caractere especial";
    return null;
  }

  Future<void> _handleRegister() async {
    final passwordError = _validatePassword(_passwordController.text);
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      _showStyledMessage("Preencha todos os campos", isError: true);
      return;
    }

    // Opcional: Se você não quiser deixar a pessoa cadastrar com a palavra genérica "Departamento"
    if (_selectedDepartment == "Departamento") {
      _showStyledMessage("Por favor, selecione um departamento válido",
          isError: true);
      return;
    }

    if (passwordError != null) {
      _showStyledMessage(passwordError, isError: true);
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showStyledMessage("As senhas não coincidem", isError: true);
      return;
    }
    if (!_acceptTerms) {
      _showStyledMessage("Você deve aceitar os termos de uso", isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      User? user = userCredential.user;
      if (user != null) {
        UserModel novoUsuario = UserModel(
          uid: user.uid,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          department: _selectedDepartment,
        );
        await DatabaseService().saveUserData(novoUsuario);
      }
      _showStyledMessage("Conta criada com sucesso!");
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showStyledMessage("Erro ao cadastrar: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showStyledMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF0055FF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB);
    final Color inputFillColor =
        isDark ? const Color(0xFF161B22) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          Positioned.fill(
              child: CustomPaint(painter: WavePainter(isDark: isDark))),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      _buildLogo(isDark),
                      const SizedBox(height: 25),
                      Text("Crie sua conta",
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 8),
                      const Text("Preencha os dados abaixo",
                          style: TextStyle(fontSize: 15, color: Colors.grey)),
                      const SizedBox(height: 35),
                      _buildField(_nameController, "Nome Completo",
                          Icons.badge_outlined, false, isDark, inputFillColor),
                      const SizedBox(height: 15),
                      _buildDropdownField(isDark, inputFillColor, textColor),
                      const SizedBox(height: 15),
                      _buildField(_emailController, "E-mail",
                          Icons.email_outlined, false, isDark, inputFillColor),
                      const SizedBox(height: 15),
                      _buildField(
                          _passwordController,
                          "Senha Forte",
                          Icons.lock_open_rounded,
                          true,
                          isDark,
                          inputFillColor),
                      const SizedBox(height: 15),
                      _buildField(_confirmPasswordController, "Confirmar Senha",
                          Icons.lock_outline, true, isDark, inputFillColor),
                      const SizedBox(height: 10),
                      Theme(
                        data: ThemeData(unselectedWidgetColor: Colors.grey),
                        child: CheckboxListTile(
                          value: _acceptTerms,
                          onChanged: (val) =>
                              setState(() => _acceptTerms = val!),
                          title: const Text(
                              "Aceito os Termos e Condições de Uso",
                              style:
                                  TextStyle(fontSize: 13, color: Colors.grey)),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: const Color(0xFF0055FF),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildPrimaryButton(),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Já tem uma conta?",
                              style: TextStyle(color: Colors.grey)),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Fazer Login",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0055FF))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(bool isDark) {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : Colors.white,
        shape: BoxShape.circle,
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: const Offset(0, 5))
              ],
      ),
      child: ClipOval(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.print, size: 50, color: Color(0xFF0055FF)),
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String hint,
      IconData icon, bool isPass, bool isDark, Color fill) {
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPass ? _obscurePassword : false,
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.grey[400]),
          suffixIcon: isPass
              ? IconButton(
                  icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey[400]),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        ),
      ),
    );
  }

  Widget _buildDropdownField(bool isDark, Color fill, Color textColor) {
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedDepartment,
        dropdownColor: fill,
        isExpanded: true,
        icon: Padding(
          padding: const EdgeInsets.only(right: 4.0),
          child: Icon(Icons.arrow_drop_down_rounded,
              color: Colors.grey[400], size: 30),
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon:
              Icon(Icons.corporate_fare_outlined, color: Colors.grey[400]),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        ),
        selectedItemBuilder: (BuildContext context) {
          return _departments.map<Widget>((String item) {
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                item,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                ),
              ),
            );
          }).toList();
        },
        items: _departments.map((String dept) {
          return DropdownMenuItem<String>(
            value: dept,
            child: Text(
              dept,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            setState(() {
              _selectedDepartment = newValue;
            });
          }
        },
      ),
    );
  }

  Widget _buildPrimaryButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFC107),
          foregroundColor: Colors.black87,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    color: Colors.black, strokeWidth: 2))
            : const Text("Cadastrar",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final bool isDark;
  WavePainter({required this.isDark});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color =
        isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200;
    final path1 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.75,
          size.width * 0.5, size.height * 0.85)
      ..quadraticBezierTo(
          size.width * 0.75, size.height * 0.95, size.width, size.height * 0.82)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path1, paint);
    paint.color = const Color(0xFFFFC107).withOpacity(isDark ? 0.7 : 0.9);
    final path2 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.94)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.78,
          size.width * 0.8, size.height * 0.92)
      ..quadraticBezierTo(
          size.width * 0.92, size.height * 0.96, size.width, size.height * 0.88)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path2, paint);
    paint.color = const Color(0xFF0055FF);
    final path3 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.98)
      ..quadraticBezierTo(
          size.width * 0.15, size.height * 0.94, size.width * 0.3, size.height)
      ..close();
    canvas.drawPath(path3, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

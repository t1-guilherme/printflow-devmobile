import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers para capturar o texto dos campos
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  // --- LÓGICA DE LOGIN POR E-MAIL E SENHA (TRATAMENTO DE ERROS ATUALIZADO) ---
  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showStyledMessage("Preencha e-mail e senha para entrar", isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Autenticação real no Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      _showStyledMessage("Bem-vindo(a)!");

      // TODO: Adicione a navegação para sua Home aqui:
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
    } on FirebaseAuthException catch (e) {
      String errorMsg = "Erro ao realizar login";

      // Tratamento abrangente para versões antigas e novas do Firebase Auth
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        errorMsg = "E-mail não cadastrado ou dados incorretos.";
      } else if (e.code == 'wrong-password') {
        errorMsg = "Senha incorreta.";
      } else if (e.code == 'invalid-email') {
        errorMsg = "Formato de e-mail inválido.";
      } else if (e.code == 'user-disabled') {
        errorMsg = "Este usuário foi desativado.";
      } else if (e.code == 'too-many-requests') {
        errorMsg = "Muitas tentativas falhas. Tente novamente mais tarde.";
      }

      _showStyledMessage(errorMsg, isError: true);
    } catch (e) {
      _showStyledMessage("Erro inesperado: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- LÓGICA DE LOGIN COM GOOGLE ---
  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);
    try {
      await _googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      _showStyledMessage("Login com Google realizado!");
    } catch (e) {
      _showStyledMessage("Erro Google: Verifique as chaves SHA-1 no Firebase.",
          isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showStyledMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF0055FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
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
    const Color primaryBtnColor = Color(0xFFFFC107);
    final Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Ondas do fundo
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
                      const SizedBox(height: 40),
                      _buildLogo(isDark),
                      const SizedBox(height: 35),

                      Text("Bem-vindo(a) à",
                          style: TextStyle(
                              fontSize: 18,
                              color: isDark ? Colors.white70 : Colors.black54)),
                      const SizedBox(height: 4),
                      Text("Central de Cópias",
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 8),
                      const Text("Faça login para continuar",
                          style: TextStyle(fontSize: 15, color: Colors.grey)),

                      const SizedBox(height: 45),

                      // Campos de Input com Controllers vinculados
                      _buildInputField(_emailController, "E-mail ou matrícula",
                          Icons.person_outline, false, isDark, inputFillColor),
                      const SizedBox(height: 20),
                      _buildInputField(_passwordController, "Senha",
                          Icons.lock_outline, true, isDark, inputFillColor),

                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text("Esqueceu sua senha?",
                              style: TextStyle(
                                  color: Color(0xFF0055FF),
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Botão Entrar com a função corrigida
                      _buildPrimaryButton(primaryBtnColor),

                      const SizedBox(height: 25),

                      // Divisor "ou" estilizado
                      Row(
                        children: [
                          Expanded(
                              child: Divider(
                                  color: isDark
                                      ? Colors.white10
                                      : Colors.grey.shade300,
                                  thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text("ou",
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 14)),
                          ),
                          Expanded(
                              child: Divider(
                                  color: isDark
                                      ? Colors.white10
                                      : Colors.grey.shade300,
                                  thickness: 1)),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // Botão Google
                      _buildGoogleButton(isDark, inputFillColor),

                      const SizedBox(height: 35),

                      const Text("Primeiro acesso?",
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 5),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const RegisterScreen())),
                        child: const Text("Faça seu cadastro",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0055FF),
                                fontSize: 16)),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(bool isDark) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : Colors.white,
        shape: BoxShape.circle,
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5))
              ],
      ),
      child: ClipOval(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.print_rounded,
                size: 55,
                color: Color(0xFF0055FF)),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint,
      IconData icon, bool isPass, bool isDark, Color fill) {
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller, // VÍNCULO IMPORTANTE PARA O LOGIN FUNCIONAR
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

  Widget _buildPrimaryButton(Color color) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin, // FUNÇÃO DE LOGIN AQUI
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.black87,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.black)
            : const Text("Entrar",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildGoogleButton(bool isDark, Color fill) {
    return OutlinedButton.icon(
      onPressed: _isLoading ? null : _handleGoogleLogin,
      icon: Image.asset('assets/images/google_logo.png', height: 22),
      label: Text("Entrar com Google",
          style: TextStyle(
              color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 58),
        backgroundColor: fill,
        side: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../models/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  String userName = "Carregando...";
  String userDept = "Departamento";
  bool _isLoading = true;

  // --- MESMA LISTA DO CADASTRO PARA MANTER PADRÃO ---
  final List<String> _departments = [
    "Administração",
    "Financeiro",
    "Comercial",
    "Logística",
    "Produção",
    "TI / Suporte",
    "Recursos Humanos",
    "Departamento"
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      try {
        UserModel? userData = await DatabaseService().getUserData();
        if (mounted) {
          setState(() {
            if (userData != null) {
              userName = userData.name;
              userDept = userData.department;
            }
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
        debugPrint("Erro ao buscar dados: $e");
      }
    }
  }

  // --- FUNÇÃO AUXILIAR PARA SINALIZAÇÕES (SNACKBAR) ---
  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // --- FUNÇÃO AUXILIAR PARA REAUTENTICAÇÃO (USADA APENAS NA SENHA AGORA) ---
  Future<bool> _reauthenticate(String currentPassword) async {
    try {
      if (user != null && user!.email != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: user!.email!,
          password: currentPassword,
        );
        await user!.reauthenticateWithCredential(credential);
        return true;
      }
      return false;
    } catch (e) {
      _showSnackBar("Senha atual incorreta.", Colors.redAccent);
      return false;
    }
  }

  // --- MODAL PARA ALTERAR EMAIL (APENAS COM VALIDAÇÕES DE EMAIL) ---
  void _showChangeEmailDialog(Color cardColor, Color textColor, bool isDark) {
    final oldEmailController = TextEditingController(text: user?.email);
    final newEmailController = TextEditingController();
    final confirmEmailController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Alterar E-mail",
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. E-MAIL ANTIGO (TRAVADO APENAS PARA LEITURA)
                TextField(
                  controller: oldEmailController,
                  readOnly: true,
                  style: TextStyle(
                      color: textColor.withOpacity(0.6), fontSize: 16),
                  decoration: const InputDecoration(
                    labelText: "Seu e-mail antigo",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon:
                        Icon(Icons.mail_lock_outlined, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 15),

                // 2. NOVO E-MAIL
                TextField(
                  controller: newEmailController,
                  style: TextStyle(color: textColor, fontSize: 16),
                  decoration: const InputDecoration(
                    labelText: "Digite seu novo e-mail",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.mail_outline, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 15),

                // 3. CONFIRME O NOVO E-MAIL
                TextField(
                  controller: confirmEmailController,
                  style: TextStyle(color: textColor, fontSize: 16),
                  decoration: const InputDecoration(
                    labelText: "Confirme seu novo e-mail",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.mark_email_read_outlined,
                        color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child:
                  const Text("Cancelar", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0055FF)),
              onPressed: isSaving
                  ? null
                  : () async {
                      final oldEmail = oldEmailController.text.trim();
                      final newEmail = newEmailController.text.trim();
                      final confirmEmail = confirmEmailController.text.trim();

                      if (newEmail.isEmpty || confirmEmail.isEmpty) {
                        _showSnackBar("Por favor, preencha todos os campos.",
                            Colors.orange);
                        return;
                      }

                      if (newEmail == oldEmail) {
                        _showSnackBar(
                            "O novo e-mail não pode ser igual ao antigo.",
                            Colors.orange);
                        return;
                      }

                      if (newEmail != confirmEmail) {
                        _showSnackBar(
                            "Os novos e-mails digitados não coincidem.",
                            Colors.redAccent);
                        return;
                      }

                      setDialogState(() => isSaving = true);

                      try {
                        // 1. Atualiza no Firebase Auth
                        await user!.verifyBeforeUpdateEmail(newEmail);

                        // 2. Sincroniza e altera na coleção do Firestore
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user!.uid)
                            .update({'email': newEmail});

                        _showSnackBar(
                            "E-mail alterado! Verifique a nova caixa de entrada para validar.",
                            Colors.green);
                        if (context.mounted) Navigator.pop(context);
                        setState(() {});
                      } catch (e) {
                        _showSnackBar(
                            "Erro ao atualizar e-mail: $e", Colors.redAccent);
                      } finally {
                        if (mounted) setDialogState(() => isSaving = false);
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text("Salvar",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- MODAL PARA ALTERAR SENHA ---
  void _showChangePasswordDialog(
      Color cardColor, Color textColor, bool isDark) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Alterar Senha",
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                style: TextStyle(color: textColor, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: "Senha Atual",
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon:
                      Icon(Icons.lock_open_outlined, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                style: TextStyle(color: textColor, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: "Nova Senha (mín. 6 caracteres)",
                  labelStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.lock_outline, color: Colors.grey),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child:
                  const Text("Cancelar", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0055FF)),
              onPressed: isSaving
                  ? null
                  : () async {
                      final currentPwd = currentPasswordController.text.trim();
                      final newPwd = newPasswordController.text.trim();

                      if (currentPwd.isEmpty || newPwd.isEmpty) return;
                      if (newPwd.length < 6) {
                        _showSnackBar(
                            "A nova senha deve ter no mínimo 6 dígitos.",
                            Colors.orange);
                        return;
                      }

                      setDialogState(() => isSaving = true);

                      bool authOk = await _reauthenticate(currentPwd);
                      if (authOk) {
                        try {
                          await user!.updatePassword(newPwd);
                          _showSnackBar(
                              "Senha atualizada com sucesso!", Colors.green);
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          _showSnackBar(
                              "Erro ao atualizar senha.", Colors.redAccent);
                        }
                      }
                      setDialogState(() => isSaving = false);
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text("Confirmar",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- MODAL DE EDIÇÃO COM DROPDOWN (NOME E DEPARTAMENTO) ---
  void _showEditDialog(Color cardColor, Color textColor, bool isDark) {
    final nameController = TextEditingController(text: userName);
    String selectedDeptInDialog =
        _departments.contains(userDept) ? userDept : "Departamento";
    bool isSavingLocal = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Editar Perfil",
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: TextStyle(color: textColor, fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Nome Completo",
                  labelStyle: const TextStyle(color: Colors.grey),
                  prefixIcon:
                      const Icon(Icons.badge_outlined, color: Colors.grey),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                          color:
                              isDark ? Colors.white10 : Colors.grey.shade300)),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade300))),
                child: DropdownButtonFormField<String>(
                  value: selectedDeptInDialog,
                  dropdownColor: cardColor,
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down_rounded,
                      color: Colors.grey[400], size: 30),
                  style: TextStyle(color: textColor, fontSize: 16),
                  decoration: const InputDecoration(
                    labelText: "Setor / Departamento",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon:
                        Icon(Icons.corporate_fare_outlined, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return _departments.map<Widget>((String item) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item,
                          style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.normal),
                        ),
                      );
                    }).toList();
                  },
                  items: _departments.map((String dept) {
                    return DropdownMenuItem<String>(
                      value: dept,
                      child: Text(dept,
                          style:
                              const TextStyle(fontWeight: FontWeight.normal)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setDialogState(() => selectedDeptInDialog = newValue);
                    }
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSavingLocal ? null : () => Navigator.pop(context),
              child:
                  const Text("Cancelar", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0055FF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isSavingLocal
                  ? null
                  : () async {
                      if (nameController.text.trim().isEmpty) return;

                      setDialogState(() => isSavingLocal = true);
                      try {
                        UserModel updatedUser = UserModel(
                          uid: user!.uid,
                          name: nameController.text.trim(),
                          email: user!.email ?? '',
                          department: selectedDeptInDialog,
                        );

                        await DatabaseService().saveUserData(updatedUser);

                        setState(() {
                          userName = updatedUser.name;
                          userDept = updatedUser.department;
                        });

                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        debugPrint("Erro ao atualizar: $e");
                      } finally {
                        if (mounted)
                          setDialogState(() => isSavingLocal = false);
                      }
                    },
              child: isSavingLocal
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text("Salvar",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB);
    final Color cardColor = isDark ? const Color(0xFF161B22) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color primaryBlue = const Color(0xFF0055FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Meu Perfil",
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
              child: CustomPaint(painter: WavePainter(isDark: isDark))),
          _isLoading
              ? Center(child: CircularProgressIndicator(color: primaryBlue))
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () =>
                            _showEditDialog(cardColor, textColor, isDark),
                        child: _buildAvatar(primaryBlue),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        userName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          userDept.toUpperCase(),
                          style: TextStyle(
                              color: primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(height: 40),
                      _buildMenuSection("CONTA"),
                      _buildMenuItem(
                        icon: Icons.mail_outline_rounded,
                        title: user?.email ?? "E-mail não disponível",
                        cardColor: cardColor,
                        textColor: textColor,
                        isDark: isDark,
                        onTap: () => _showChangeEmailDialog(
                            cardColor, textColor, isDark),
                      ),
                      _buildMenuItem(
                        icon: Icons.person_outline_rounded,
                        title: "Editar Dados Pessoais",
                        cardColor: cardColor,
                        textColor: textColor,
                        isDark: isDark,
                        onTap: () =>
                            _showEditDialog(cardColor, textColor, isDark),
                      ),
                      const SizedBox(height: 25),
                      _buildMenuSection("SEGURANÇA"),
                      _buildMenuItem(
                        icon: Icons.lock_outline_rounded,
                        title: "Alterar Senha",
                        cardColor: cardColor,
                        textColor: textColor,
                        isDark: isDark,
                        onTap: () => _showChangePasswordDialog(
                            cardColor, textColor, isDark),
                      ),
                      const SizedBox(height: 40),
                      _buildLogoutButton(context, isDark),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildAvatar(Color primaryBlue) {
    return Center(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: primaryBlue.withOpacity(0.5), width: 2)),
            child: CircleAvatar(
              radius: 55,
              backgroundColor: const Color(0xFF1F2937),
              child: Icon(Icons.person_rounded, size: 60, color: primaryBlue),
            ),
          ),
          Positioned(
            bottom: 5,
            right: 5,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFC107),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0D1117), width: 2)),
              child:
                  const Icon(Icons.edit_rounded, size: 16, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 5, bottom: 12),
        child: Text(title,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.1)),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color cardColor,
    required Color textColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade100)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(icon, color: const Color(0xFF0055FF), size: 22),
        title: Text(title,
            style: TextStyle(
                color: textColor, fontSize: 15, fontWeight: FontWeight.w600)),
        trailing: Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: Colors.grey.shade600),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, bool isDark) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: OutlinedButton(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (context.mounted)
            Navigator.of(context).pushReplacementNamed('/login');
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
            SizedBox(width: 10),
            Text('Sair da Conta',
                style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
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

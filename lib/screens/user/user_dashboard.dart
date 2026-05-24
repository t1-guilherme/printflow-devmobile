import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math'
    as math; // <--- CORREÇÃO 1: Importação necessária para o math.min
import 'new_order_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _currentIndex = 0;
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  String _getFirstName(String fullName) {
    if (fullName.isEmpty) return "Usuário";
    return fullName.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> pages = [
      _buildHomeContent(context, isDark),
      const MyOrdersScreen(),
      const Center(child: Text("Favoritos")),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D1117) : const Color(0xFFF8F9FB),
      extendBody: true,
      bottomNavigationBar: _buildBottomNav(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewOrderScreen()),
          );
        },
        backgroundColor: const Color(0xFF0055FF),
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: pages[_currentIndex],
    );
  }

  Widget _buildHomeContent(BuildContext context, bool isDark) {
    if (_currentUid == null) {
      return const Center(child: Text("Usuário não autenticado"));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUid)
          .snapshots(),
      builder: (context, userSnapshot) {
        // --- CORREÇÃO 2: Mudado de .running para ConnectionState.active ---
        if (userSnapshot.connectionState == ConnectionState.active &&
            !userSnapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0055FF)));
        }

        String name = "Usuário";
        String dept = "Departamento";

        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          final data = userSnapshot.data!.data() as Map<String, dynamic>;
          name = data['name'] ?? "Usuário";
          dept = data['department'] ?? "Geral";
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, _getFirstName(name), dept),
                const SizedBox(height: 35),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('userId', isEqualTo: _currentUid)
                      .orderBy('createdAt', descending: true)
                      .limit(1)
                      .snapshots(),
                  builder: (context, orderSnapshot) {
                    return _buildLastOrderCard(context, orderSnapshot);
                  },
                ),
                const SizedBox(height: 25),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('userId', isEqualTo: _currentUid)
                      .snapshots(),
                  builder: (context, allOrdersSnapshot) {
                    int totalCopiasGastas = 0;
                    int cotaMaximaFixa = 2000;

                    if (allOrdersSnapshot.hasData) {
                      for (var doc in allOrdersSnapshot.data!.docs) {
                        final orderData = doc.data() as Map<String, dynamic>;
                        totalCopiasGastas += (orderData['copies'] ?? 0) as int;
                      }
                    }

                    double percentual = totalCopiasGastas / cotaMaximaFixa;
                    if (percentual > 1.0) percentual = 1.0;

                    return _buildQuotaCard(
                        dept, totalCopiasGastas, cotaMaximaFixa, percentual);
                  },
                ),
                const SizedBox(height: 25),
                _buildEstimateCard(context, "Fila baixa", "30 a 40 min"),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, String name, String dept) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Olá, $name!",
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87)),
            Text(dept,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
          ],
        ),
        const Icon(Icons.notifications_none_rounded,
            size: 30, color: Color(0xFF0055FF)),
      ],
    );
  }

  Widget _buildLastOrderCard(
      BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161B22) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            "Nenhum pedido realizado ainda.",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    final doc = snapshot.data!.docs.first;
    final order = doc.data() as Map<String, dynamic>;

    // --- CORREÇÃO 3: Mudado para math.min com 'm' minúsculo ---
    String orderIdText =
        doc.id.substring(0, math.min(doc.id.length, 5)).toUpperCase();
    String status = order['status'] ?? "Pendente";
    int copies = order['copies'] ?? 0;
    String printType = order['printType'] ?? "Preto e Branco";

    Color statusColor = const Color(0xFFFFC107);
    if (status == "Pronto para retirada" || status == "Concluído") {
      statusColor = const Color(0xFF4CAF50);
    } else if (status == "Cancelado") {
      statusColor = Colors.redAccent;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Último pedido",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("#$orderIdText",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              _statusBadge(status, statusColor),
            ],
          ),
          const SizedBox(height: 8),
          Text("$copies cópias • $printType",
              style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 4),
          // --- CORREÇÃO 4: Ajustado a propriedade para fontStyle: FontStyle.italic ---
          Text(
            "Atualizado em tempo real",
            style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
                fontStyle: FontStyle.italic),
          ),
          const Divider(height: 30),
          Center(
            child: TextButton(
              onPressed: () {
                setState(() => _currentIndex = 1);
              },
              child: const Text("Ver detalhes",
                  style: TextStyle(
                      color: Color(0xFF0055FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildQuotaCard(String dept, int used, int total, double percent) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: const Color(0xFF002266),
          borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Saldo da cota",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          Text(dept,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("$used / $total páginas",
                  style: const TextStyle(color: Colors.white, fontSize: 15)),
              Text("${(percent * 100).toInt()}%",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFFFC107)),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimateCard(BuildContext context, String status, String time) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242114) : const Color(0xFFFFF9E6),
          borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Estimativa de prazo",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 4),
          Text(status, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
          const SizedBox(height: 8),
          Text("Pronto em até $time",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      elevation: 20,
      color: isDark ? const Color(0xFF161B22) : Colors.white,
      child: SizedBox(
        height: 65,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_filled, "Início", _currentIndex == 0, 0),
            _navItem(
                Icons.description_outlined, "Pedidos", _currentIndex == 1, 1),
            const SizedBox(width: 45),
            _navItem(
                Icons.favorite_outline, "Favoritos", _currentIndex == 2, 2),
            _navItem(Icons.person_outline, "Perfil", _currentIndex == 3, 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool active, int index) {
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: active ? const Color(0xFF0055FF) : Colors.grey, size: 26),
          Text(label,
              style: TextStyle(
                  color: active ? const Color(0xFF0055FF) : Colors.grey,
                  fontSize: 11)),
        ],
      ),
    );
  }
}

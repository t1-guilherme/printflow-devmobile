import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'order_model.dart';
import 'user_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createOrder(OrderModel order) async {
    try {
      await _db.collection('orders').add(order.toMap());
    } catch (e) {
      throw Exception("Erro ao criar pedido: $e");
    }
  }

  Stream<List<OrderModel>> get myOrders {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _db
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromDocument(doc)).toList();
    });
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      await _db
          .collection('orders')
          .doc(orderId)
          .update({'status': 'Cancelado'});
    } catch (e) {
      throw Exception("Erro ao cancelar pedido: $e");
    }
  }

  Future<void> saveUserData(UserModel user) async {
    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw Exception("Erro ao salvar dados do usuário: $e");
    }
  }

  Future<UserModel?> getUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception("Erro ao buscar dados do usuário: $e");
    }
  }

  Future<void> deleteUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _db.collection('users').doc(user.uid).delete();
    } catch (e) {
      throw Exception("Erro ao deletar conta do usuário: $e");
    }
  }
}

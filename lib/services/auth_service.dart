import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // No Registro, salvamos se é user ou admin
  Future<void> registerUser(
      String email, String password, String name, String dept) async {
    UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);

    await _db.collection('users').doc(res.user!.uid).set({
      'name': name,
      'dept': dept,
      'role': 'user', // Por padrão, todo cadastro via app é usuário
      'uid': res.user!.uid,
    });
  }

  // No Login, verificamos para onde enviar o usuário
  Future<String> getUserRole(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    return doc.get('role'); // retorna 'admin' ou 'user'
  }
}

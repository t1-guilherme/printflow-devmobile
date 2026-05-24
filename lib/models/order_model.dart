import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String? id;
  final String userId;
  final String fileName;
  final String colorType;
  final String sides;
  final int copies;
  final String finishing;
  final String status;
  final DateTime createdAt;

  OrderModel({
    this.id,
    required this.userId,
    required this.fileName,
    required this.colorType,
    required this.sides,
    required this.copies,
    required this.finishing,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fileName': fileName,
      'colorType': colorType,
      'sides': sides,
      'copies': copies,
      'finishing': finishing,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory OrderModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      fileName: data['fileName'] ?? '',
      colorType: data['colorType'] ?? '',
      sides: data['sides'] ?? '',
      copies: data['copies'] ?? 1,
      finishing: data['finishing'] ?? '',
      status: data['status'] ?? 'Pendente',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

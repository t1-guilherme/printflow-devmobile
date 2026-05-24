class PrintRequest {
  final String? id;
  final String userId;
  final String userName;
  final String department;
  final String fileName;
  final String fileUrl;
  final int copies;
  final bool isColor;
  final String status; // 'pendente', 'aprovado', 'recusado', 'concluido'
  final DateTime createdAt;

  PrintRequest({
    this.id,
    required this.userId,
    required this.userName,
    required this.department,
    required this.fileName,
    required this.fileUrl,
    required this.copies,
    required this.isColor,
    required this.status,
    required this.createdAt,
  });

  // Converte para JSON para mandar ao Firebase
  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'department': department,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'copies': copies,
        'isColor': isColor,
        'status': status,
        'createdAt': createdAt,
      };
}

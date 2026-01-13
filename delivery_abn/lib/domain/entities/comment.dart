import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final String id;
  final String requestId;
  final String comment;
  final String userId;
  final String userName;
  final String? status;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.requestId,
    required this.comment,
    required this.userId,
    required this.userName,
    this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, requestId, comment, userId, userName, status, createdAt];
}


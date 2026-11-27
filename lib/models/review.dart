class Review {
  final String id;
  final String matchId;
  final String reviewerId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.matchId,
    required this.reviewerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

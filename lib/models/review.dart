class Review {
  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final int daysAgo;

  const Review({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.daysAgo,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        authorName: json['authorName'] as String,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        daysAgo: json['daysAgo'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'daysAgo': daysAgo,
      };
}

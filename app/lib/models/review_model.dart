class Review {
  final String name;
  final double rating;
  final String comment;
  final String profilePicUrl;

  Review({
    required this.name,
    required this.rating,
    required this.comment,
    required this.profilePicUrl,
  });

  // Dummy data factories
  factory Review.dummy1() {
    return Review(
      name: 'Murtaza',
      rating: 5,
      comment: 'Passionate educator dedicated to nurturing bright minds. Personalized teaching tailored to each student\'s needs.',
      profilePicUrl: 'https://placehold.co/80x80/EEEEEE/343A40?text=M',
    );
  }

  factory Review.dummy2() {
    return Review(
      name: 'Shabaz Hafiz',
      rating: 4,
      comment: 'Personalized teaching tailored to each student\'s needs. Let\'s embark on a rewarding learning journey together!',
      profilePicUrl: 'https://placehold.co/80x80/EEEEEE/343A40?text=S',
    );
  }
}
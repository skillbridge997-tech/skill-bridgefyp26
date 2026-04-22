// A dummy model for the tutor profile
class Tutor {
  final String id;
  final String name;
  final String location;
  final String mode;
  final String bio;
  final String profilePicUrl;
  final List<String> subjects;
  final String hourlyFee;
  final String responseTime;
  final String sessionsCompleted;
  final FeeStructure fees;
  final List<Review> reviews;

  Tutor({
    required this.id,
    required this.name,
    required this.location,
    required this.mode,
    required this.bio,
    required this.profilePicUrl,
    required this.subjects,
    required this.hourlyFee,
    required this.responseTime,
    required this.sessionsCompleted,
    required this.fees,
    required this.reviews,
  });

  // --- DUMMY DATA ---
  // We use a factory constructor to provide dummy data
  factory Tutor.dummy() {
    return Tutor(
      id: 't1_muskan_ahmed',
      name: 'Muskan Ahmed',
      location: 'Karachi',
      mode: 'Online',
      bio: 'Passionate educator dedicated to nurturing bright minds. Personalized teaching tailored to each student\'s needs. Let\'s embark on a rewarding learning journey together!',
      profilePicUrl: 'https://placehold.co/100x100/EBF8FF/007BFF?text=MA', // Placeholder
      subjects: ['Math', 'English'],
      hourlyFee: '350',
      responseTime: '5 hr',
      sessionsCompleted: '15+',
      fees: FeeStructure(offline: '350', online: '250', package: '9,999'),
      reviews: [
        Review.dummy1(),
        Review.dummy2(),
      ],
    );
  }
}

class FeeStructure {
  final String offline;
  final String online;
  final String package; // 3 month package

  FeeStructure({required this.offline, required this.online, required this.package});
}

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
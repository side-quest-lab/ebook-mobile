import '../../domain/entities/entities.dart';

/// Mock data for static UI development
class MockData {
  MockData._();

  // ============================================
  // CURRENT USER
  // ============================================

  static User get currentUser => User(
    id: 'user-1',
    name: 'Alex Chen',
    email: 'alex.chen@example.com',
    avatarUrl: 'https://i.pravatar.cc/150?u=alex',
    tier: MembershipTier.premium,
    joinDate: DateTime.now().subtract(const Duration(days: 365)),
    favoriteGenres: const ['Fiction', 'Science', 'Technology'],
    booksRead: 47,
    currentStreak: 12,
    totalReadingTime: const Duration(hours: 234),
  );

  // ============================================
  // FEATURED BOOKS
  // ============================================

  static const List<Book> featuredBooks = [
    Book(
      id: 'book-1',
      title: 'Atomic Habits',
      author: 'James Clear',
      coverUrl: 'https://covers.openlibrary.org/b/id/10958382-L.jpg',
      rating: 4.8,
      ratingCount: 12453,
      formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
      categories: ['Self-Improvement', 'Psychology'],
      pageCount: 320,
      pdfUrl: 'assets/samples/pdfs/atomic_habits_sample.pdf',
      duration: Duration(hours: 5, minutes: 35),
      narrator: 'James Clear',
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_1.wav',
      shelfLocation: 'A-12',
      availableCopies: 3,
      totalCopies: 5,
      description:
          'An easy and proven way to build good habits and break bad ones. Learn how tiny changes can lead to remarkable results.',
      summary:
          'Atomic Habits offers a proven framework for improving every day. James Clear reveals practical strategies to form good habits, break bad ones, and master the tiny behaviors that lead to remarkable results.',
      keyPoints: [
        'Small habits compound over time into remarkable results',
        'Focus on systems rather than goals for lasting change',
        'Make good habits obvious, attractive, easy, and satisfying',
        'Identity-based habits are the most powerful for transformation',
        'Environment design is crucial for behavior change',
      ],
    ),
    Book(
      id: 'book-2',
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      coverUrl: 'https://covers.openlibrary.org/b/id/10381466-L.jpg',
      rating: 4.7,
      ratingCount: 8932,
      formats: [BookFormat.pdf, BookFormat.audiobook],
      categories: ['Finance', 'Psychology'],
      pageCount: 256,
      pdfUrl: 'assets/samples/pdfs/psychology_of_money_sample.pdf',
      duration: Duration(hours: 5, minutes: 48),
      narrator: 'Chris Hill',
      audioUrl: 'assets/samples/audio/psychology_of_money_chapter_1.wav',
      description: 'Timeless lessons on wealth, greed, and happiness.',
    ),
    Book(
      id: 'book-3',
      title: 'Project Hail Mary',
      author: 'Andy Weir',
      coverUrl: 'https://covers.openlibrary.org/b/id/10523479-L.jpg',
      rating: 4.9,
      ratingCount: 15678,
      formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
      categories: ['Science Fiction', 'Adventure'],
      pageCount: 496,
      pdfUrl: 'assets/samples/pdfs/project_hail_mary_sample.pdf',
      duration: Duration(hours: 16, minutes: 10),
      narrator: 'Ray Porter',
      shelfLocation: 'B-7',
      availableCopies: 1,
      totalCopies: 3,
      description:
          'A lone astronaut must save the earth from disaster in this incredible new science-based thriller from the author of The Martian.',
    ),
    Book(
      id: 'book-4',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      coverUrl: 'https://covers.openlibrary.org/b/id/8407522-L.jpg',
      rating: 4.6,
      ratingCount: 23456,
      formats: [BookFormat.physical, BookFormat.pdf],
      categories: ['History', 'Science'],
      pageCount: 464,
      pdfUrl: 'assets/samples/pdfs/sapiens_sample.pdf',
      shelfLocation: 'C-3',
      availableCopies: 2,
      totalCopies: 4,
      description:
          'A brief history of humankind, exploring how Homo sapiens came to dominate the world.',
    ),
    Book(
      id: 'book-5',
      title: 'The Midnight Library',
      author: 'Matt Haig',
      coverUrl: 'https://covers.openlibrary.org/b/id/10389354-L.jpg',
      rating: 4.5,
      ratingCount: 18765,
      formats: [BookFormat.physical, BookFormat.audiobook],
      categories: ['Fiction', 'Fantasy'],
      pageCount: 304,
      duration: Duration(hours: 8, minutes: 50),
      narrator: 'Carey Mulligan',
      shelfLocation: 'D-15',
      availableCopies: 0,
      totalCopies: 2,
      status: BookStatus.reserved,
      description:
          'Between life and death there is a library, and within that library, the shelves go on forever.',
    ),
  ];

  // ============================================
  // CONTINUE READING
  // ============================================

  static List<Book> get continueReading => [
    Book(
      id: 'book-1',
      title: 'Atomic Habits',
      author: 'James Clear',
      coverUrl: 'https://covers.openlibrary.org/b/id/10958382-L.jpg',
      rating: 4.8,
      formats: const [BookFormat.pdf],
      pdfUrl: 'assets/samples/pdfs/atomic_habits_sample.pdf',
      status: BookStatus.reading,
      readingProgress: 0.45,
      dueDate: DateTime.now().add(const Duration(days: 14)),
    ),
    Book(
      id: 'book-6',
      title: 'Deep Work',
      author: 'Cal Newport',
      coverUrl: 'https://covers.openlibrary.org/b/id/8091016-L.jpg',
      rating: 4.6,
      formats: const [BookFormat.physical, BookFormat.pdf],
      pdfUrl: 'assets/samples/pdfs/deep_work_sample.pdf',
      status: BookStatus.borrowed,
      readingProgress: 0.72,
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
    Book(
      id: 'book-3',
      title: 'Project Hail Mary',
      author: 'Andy Weir',
      coverUrl: 'https://covers.openlibrary.org/b/id/10523479-L.jpg',
      rating: 4.9,
      formats: const [BookFormat.audiobook],
      audioUrl: 'assets/samples/audio/deep_work_chapter_1.wav',
      status: BookStatus.reading,
      readingProgress: 0.23,
    ),
  ];

  // ============================================
  // TRENDING BOOKS
  // ============================================

  static const List<Book> trendingBooks = [
    Book(
      id: 'book-7',
      title: 'Fourth Wing',
      author: 'Rebecca Yarros',
      coverUrl: 'https://covers.openlibrary.org/b/id/14315224-L.jpg',
      rating: 4.7,
      ratingCount: 45678,
      formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
      categories: ['Fantasy', 'Romance'],
    ),
    Book(
      id: 'book-8',
      title: 'Tomorrow, and Tomorrow, and Tomorrow',
      author: 'Gabrielle Zevin',
      coverUrl: 'https://covers.openlibrary.org/b/id/12887024-L.jpg',
      rating: 4.4,
      ratingCount: 12345,
      formats: [BookFormat.pdf, BookFormat.audiobook],
      categories: ['Fiction', 'Literary Fiction'],
    ),
    Book(
      id: 'book-9',
      title: 'Lessons in Chemistry',
      author: 'Bonnie Garmus',
      coverUrl: 'https://covers.openlibrary.org/b/id/12648492-L.jpg',
      rating: 4.5,
      ratingCount: 34567,
      formats: [BookFormat.physical, BookFormat.pdf],
      categories: ['Fiction', 'Historical Fiction'],
    ),
  ];

  // ============================================
  // CATEGORIES
  // ============================================

  static const List<Category> categories = [
    Category(id: 'cat-1', name: 'Fiction', icon: '📚', bookCount: 1234),
    Category(id: 'cat-2', name: 'Non-Fiction', icon: '📖', bookCount: 987),
    Category(id: 'cat-3', name: 'Science', icon: '🔬', bookCount: 456),
    Category(id: 'cat-4', name: 'Technology', icon: '💻', bookCount: 678),
    Category(id: 'cat-5', name: 'Business', icon: '💼', bookCount: 543),
    Category(id: 'cat-6', name: 'Self-Help', icon: '🌱', bookCount: 789),
    Category(id: 'cat-7', name: 'History', icon: '🏛️', bookCount: 432),
    Category(id: 'cat-8', name: 'Biography', icon: '👤', bookCount: 321),
    Category(id: 'cat-9', name: 'Fantasy', icon: '🐉', bookCount: 876),
    Category(id: 'cat-10', name: 'Mystery', icon: '🔍', bookCount: 654),
  ];

  // ============================================
  // CHAPTERS (for audiobook)
  // ============================================

  static const List<Chapter> atomicHabitsChapters = [
    Chapter(
      id: 'ch-1',
      title: 'Introduction: My Story',
      number: 1,
      duration: Duration(seconds: 15),
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_1.wav',
    ),
    Chapter(
      id: 'ch-2',
      title: 'The Surprising Power of Atomic Habits',
      number: 2,
      duration: Duration(seconds: 15),
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_2.wav',
    ),
    Chapter(
      id: 'ch-3',
      title: 'How Your Habits Shape Your Identity',
      number: 3,
      duration: Duration(seconds: 15),
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_3.wav',
    ),
    Chapter(
      id: 'ch-4',
      title: 'How to Build Better Habits in 4 Simple Steps',
      number: 4,
      duration: Duration(seconds: 15),
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_4.wav',
    ),
    Chapter(
      id: 'ch-5',
      title: 'The Man Who Didn\'t Look Right',
      number: 5,
      duration: Duration(seconds: 15),
      audioUrl: 'assets/samples/audio/atomic_habits_chapter_5.wav',
    ),
    Chapter(
      id: 'ch-6',
      title: 'The Best Way to Start a New Habit',
      number: 6,
      duration: Duration(seconds: 15),
    ),
    Chapter(
      id: 'ch-7',
      title: 'Motivation Is Overrated',
      number: 7,
      duration: Duration(seconds: 15),
    ),
    Chapter(
      id: 'ch-8',
      title: 'The Secret to Self-Control',
      number: 8,
      duration: Duration(seconds: 15),
    ),
  ];

  // ============================================
  // REVIEWS
  // ============================================

  static List<Review> get sampleReviews => [
    Review(
      id: 'rev-1',
      userName: 'Sarah M.',
      userAvatar: 'https://i.pravatar.cc/100?u=sarah',
      rating: 5.0,
      content:
          'This book completely changed my approach to building habits. The concept of making small, 1% improvements daily is so powerful and achievable.',
      date: DateTime.now().subtract(const Duration(days: 5)),
      helpfulCount: 234,
    ),
    Review(
      id: 'rev-2',
      userName: 'Michael R.',
      userAvatar: 'https://i.pravatar.cc/100?u=michael',
      rating: 4.5,
      content:
          'Great practical advice backed by science. I especially loved the chapter on environment design.',
      date: DateTime.now().subtract(const Duration(days: 12)),
      helpfulCount: 156,
    ),
    Review(
      id: 'rev-3',
      userName: 'Emily K.',
      rating: 4.0,
      content:
          'Solid book with actionable insights. Some parts felt a bit repetitive, but overall very helpful.',
      date: DateTime.now().subtract(const Duration(days: 30)),
      helpfulCount: 87,
    ),
  ];

  // ============================================
  // NOTIFICATIONS
  // ============================================

  static List<AppNotification> get notifications => [
    AppNotification(
      id: 'notif-1',
      title: 'Book Due Soon',
      message:
          '"Deep Work" is due in 3 days. Return or renew to avoid late fees.',
      type: NotificationType.reminder,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      imageUrl: 'https://covers.openlibrary.org/b/id/8091016-L.jpg',
    ),
    AppNotification(
      id: 'notif-2',
      title: 'New Arrival',
      message:
          '"Fourth Wing" by Rebecca Yarros is now available in all formats!',
      type: NotificationType.newBook,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      imageUrl: 'https://covers.openlibrary.org/b/id/14315224-L.jpg',
    ),
    AppNotification(
      id: 'notif-3',
      title: 'Recommended for You',
      message:
          'Based on your reading history, you might enjoy "The Midnight Library".',
      type: NotificationType.recommendation,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AppNotification(
      id: 'notif-4',
      title: '🎉 Achievement Unlocked!',
      message: 'You\'ve completed your 10-day reading streak! Keep it up!',
      type: NotificationType.achievement,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  // ============================================
  // READING STATS (Last 7 days)
  // ============================================

  static List<ReadingStat> get weeklyStats {
    final now = DateTime.now();
    return [
      ReadingStat(
        date: now.subtract(const Duration(days: 6)),
        pagesRead: 45,
        readingTime: const Duration(hours: 1, minutes: 30),
      ),
      ReadingStat(
        date: now.subtract(const Duration(days: 5)),
        pagesRead: 32,
        readingTime: const Duration(hours: 1),
      ),
      ReadingStat(
        date: now.subtract(const Duration(days: 4)),
        pagesRead: 78,
        readingTime: const Duration(hours: 2, minutes: 15),
      ),
      ReadingStat(
        date: now.subtract(const Duration(days: 3)),
        pagesRead: 0,
        readingTime: Duration.zero,
      ),
      ReadingStat(
        date: now.subtract(const Duration(days: 2)),
        pagesRead: 56,
        readingTime: const Duration(hours: 1, minutes: 45),
      ),
      ReadingStat(
        date: now.subtract(const Duration(days: 1)),
        pagesRead: 89,
        readingTime: const Duration(hours: 2, minutes: 30),
      ),
      ReadingStat(
        date: now,
        pagesRead: 34,
        readingTime: const Duration(hours: 1, minutes: 10),
      ),
    ];
  }

  // ============================================
  // BANNERS
  // ============================================

  static const List<Map<String, String>> banners = [
    {
      'title': 'Summer Reading Challenge',
      'subtitle': 'Read 10 books and earn exclusive badges!',
      'image':
          'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=800',
      'color': '#00522C',
    },
    {
      'title': 'New Arrivals',
      'subtitle': 'Discover the latest additions to our collection',
      'image':
          'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=800',
      'color': '#009B53',
    },
    {
      'title': 'Staff Picks',
      'subtitle': 'Hand-picked recommendations from our librarians',
      'image':
          'https://images.unsplash.com/photo-1507842217343-583bb7270b66?w=800',
      'color': '#F5A623',
    },
  ];

  // ============================================
  // ONBOARDING
  // ============================================

  static const List<Map<String, String>> onboardingPages = [
    {
      'title': 'Welcome to E-book Library',
      'description':
          'Your gateway to thousands of books in physical, digital, and audio formats.',
      'image': 'onboarding_1',
    },
    {
      'title': 'Read Anywhere',
      'description':
          'Access your books on any device. Download for offline reading.',
      'image': 'onboarding_2',
    },
    {
      'title': 'Scan & Borrow',
      'description':
          'Use QR codes to quickly borrow physical books from the library.',
      'image': 'onboarding_3',
    },
    {
      'title': 'Track Your Progress',
      'description':
          'Set reading goals, earn achievements, and track your reading journey.',
      'image': 'onboarding_4',
    },
  ];

  // ============================================
  // INTEREST CATEGORIES
  // ============================================

  static const List<String> interestCategories = [
    'Fiction',
    'Non-Fiction',
    'Science Fiction',
    'Fantasy',
    'Mystery & Thriller',
    'Romance',
    'Biography',
    'History',
    'Science',
    'Technology',
    'Business',
    'Self-Improvement',
    'Philosophy',
    'Psychology',
    'Art & Design',
    'Travel',
    'Cooking',
    'Health & Fitness',
  ];

  // ============================================
  // QR CODE MAPPINGS
  // ============================================

  /// Maps QR code values to book IDs
  /// In production, QR codes would contain copy IDs that resolve via API
  static const Map<String, String> qrCodeToBookId = {
    // Common QR patterns that might be scanned
    'E-BOOK-001': 'qr-book-1',
    'E-BOOK-002': 'qr-book-2',
    'E-BOOK-003': 'qr-book-3',
    'ATOMIC-HABITS-001': 'book-1',
    'DEEP-WORK-001': 'book-6',
    'PROJECT-HAIL-MARY-001': 'book-3',
    // Any other scanned code defaults to demo book
  };

  /// Demo book that has all formats available (physical, PDF, audiobook)
  static const Book qrDemoBook = Book(
    id: 'qr-book-1',
    title: 'The Art of Learning',
    author: 'Josh Waitzkin',
    coverUrl: 'https://covers.openlibrary.org/b/id/8231856-L.jpg',
    rating: 4.7,
    ratingCount: 8754,
    formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
    categories: ['Self-Improvement', 'Psychology', 'Biography'],
    pageCount: 288,
    pdfUrl: 'assets/samples/pdfs/atomic_habits_sample.pdf',
    duration: Duration(hours: 7, minutes: 24),
    narrator: 'Josh Waitzkin',
    audioUrl: 'assets/samples/audio/atomic_habits_chapter_1.wav',
    shelfLocation: 'A-15',
    availableCopies: 4,
    totalCopies: 6,
    description:
        'An inner journey to optimal performance. Josh Waitzkin was a chess prodigy and world champion martial artist. In this book, he shares the principles of learning that propelled him to the top.',
    summary:
        'Josh Waitzkin, a chess prodigy and martial arts champion, reveals the learning principles that drove his success. The book explores how to achieve mastery through understanding fundamentals, embracing failure, and building psychological resilience.',
    keyPoints: [
      'Investment in loss - embracing failure as a learning opportunity',
      'Making smaller circles - mastering fundamentals before complexity',
      'Building your trigger - creating consistent pre-performance routines',
      'The soft zone - maintaining focus under pressure',
      'Using adversity as a springboard for growth',
    ],
  );

  /// Additional QR demo books with all formats
  static const List<Book> qrBooks = [
    qrDemoBook,
    Book(
      id: 'qr-book-2',
      title: 'Thinking, Fast and Slow',
      author: 'Daniel Kahneman',
      coverUrl: 'https://covers.openlibrary.org/b/id/7327650-L.jpg',
      rating: 4.6,
      ratingCount: 32456,
      formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
      categories: ['Psychology', 'Science', 'Business'],
      pageCount: 499,
      pdfUrl: 'assets/samples/pdfs/psychology_of_money_sample.pdf',
      duration: Duration(hours: 20, minutes: 2),
      narrator: 'Patrick Egan',
      audioUrl: 'assets/samples/audio/psychology_of_money_chapter_1.wav',
      shelfLocation: 'B-22',
      availableCopies: 2,
      totalCopies: 5,
      description:
          'A groundbreaking tour of the mind, explaining the two systems that drive the way we think and make choices.',
      summary:
          'Nobel laureate Daniel Kahneman explains the two systems of thought: System 1 (fast, intuitive) and System 2 (slow, deliberate). Understanding these systems helps us recognize cognitive biases and make better decisions.',
      keyPoints: [
        'System 1 is automatic and emotional; System 2 is effortful and logical',
        'Cognitive biases affect our everyday decisions without us knowing',
        'The anchoring effect influences our judgments significantly',
        'Loss aversion makes us fear losses more than we value gains',
        'Overconfidence is one of the most significant biases',
      ],
    ),
    Book(
      id: 'qr-book-3',
      title: 'The Pragmatic Programmer',
      author: 'David Thomas & Andrew Hunt',
      coverUrl: 'https://covers.openlibrary.org/b/id/12701816-L.jpg',
      rating: 4.8,
      ratingCount: 15678,
      formats: [BookFormat.physical, BookFormat.pdf, BookFormat.audiobook],
      categories: ['Technology', 'Programming', 'Career'],
      pageCount: 352,
      pdfUrl: 'assets/samples/pdfs/deep_work_sample.pdf',
      duration: Duration(hours: 9, minutes: 55),
      narrator: 'Anna Katarina',
      audioUrl: 'assets/samples/audio/deep_work_chapter_1.wav',
      shelfLocation: 'C-08',
      availableCopies: 3,
      totalCopies: 4,
      description:
          'Your journey to mastery. A timeless classic on software development, packed with practical advice for programmers at all levels.',
      summary:
          'A comprehensive guide to becoming a better programmer through practical tips, best practices, and philosophy. Covers everything from code quality to career development.',
      keyPoints: [
        'DRY principle - Don\'t Repeat Yourself',
        'Be a catalyst for change in your team',
        'Invest regularly in your knowledge portfolio',
        'Communicate effectively with your team and stakeholders',
        'Take responsibility for your code and career',
      ],
    ),
  ];

  /// Find a book by QR code value
  /// Returns the demo book if code is not found (for demonstration)
  static Book? getBookByQrCode(String qrCode) {
    // Check if QR code maps to a known book ID
    final bookId = qrCodeToBookId[qrCode];

    if (bookId != null) {
      // Look in QR books first
      for (final book in qrBooks) {
        if (book.id == bookId) return book;
      }
      // Then check featured books
      for (final book in featuredBooks) {
        if (book.id == bookId) return book;
      }
      // Then trending books
      for (final book in trendingBooks) {
        if (book.id == bookId) return book;
      }
    }

    // For any unknown QR code, return the demo book for demonstration
    // This allows testing with any QR code
    return qrDemoBook;
  }

  /// Get all books including QR demo books (for router lookup)
  static List<Book> get allBooks => [
    ...featuredBooks,
    ...trendingBooks,
    ...qrBooks,
  ];
}

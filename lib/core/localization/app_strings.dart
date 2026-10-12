/// Cafind Localization System
/// ===========================
/// Centralized strings repository supporting Indonesian (default) and English.
/// Guarantees consistent UI copy without mixed languages.
library;

enum AppLanguage {
  id('Bahasa Indonesia', 'ID'),
  en('English', 'EN');

  final String displayName;
  final String code;
  const AppLanguage(this.displayName, this.code);
}

class AppStrings {
  final AppLanguage language;

  const AppStrings({
    required this.language,
    required this.appName,
    required this.appTagline,
    required this.navDiscover,
    required this.navMap,
    required this.navSearch,
    required this.navProfile,
    required this.skip,
    required this.next,
    required this.getStarted,
    required this.onboardingSlide1Title,
    required this.onboardingSlide1Desc,
    required this.onboardingSlide1Tag1,
    required this.onboardingSlide1Tag2,
    required this.onboardingSlide1Tag3,
    required this.onboardingSlide2Title,
    required this.onboardingSlide2Desc,
    required this.onboardingSlide2Tag1,
    required this.onboardingSlide2Tag2,
    required this.onboardingSlide2Tag3,
    required this.onboardingSlide3Title,
    required this.onboardingSlide3Desc,
    required this.onboardingSlide3Tag1,
    required this.onboardingSlide3Tag2,
    required this.onboardingSlide3Tag3,
    required this.searchBarHint,
    required this.recommendedForYou,
    required this.popularCafes,
    required this.matchPercent,
    required this.tryAgain,
    required this.failedToLoad,
    required this.noCafesFound,
    required this.saveCafe,
    required this.removeSavedCafe,
    required this.searchTitle,
    required this.searchHint,
    required this.tabSemantic,
    required this.tabAbsa,
    required this.searchEmptyPrompt,
    required this.noRecommendationsFound,
    required this.profileTitle,
    required this.anonymousUser,
    required this.guestBadge,
    required this.noAccountEmail,
    required this.savedCafes,
    required this.searchHistory,
    required this.myReviews,
    required this.settings,
    required this.signOut,
    required this.signOutConfirm,
    required this.loginWithGoogle,
    required this.guestLogin,
    required this.settingsTitle,
    required this.sectionAppearance,
    required this.darkMode,
    required this.darkModeDesc,
    required this.lightMode,
    required this.themeSystem,
    required this.sectionLanguage,
    required this.languageSelection,
    required this.indonesian,
    required this.english,
    required this.sectionAbout,
    required this.appVersion,
    required this.aboutApp,
    required this.aboutAppDesc,
    required this.aiTechnology,
    required this.aiTechnologyDesc,
    required this.sentimentAnalysis,
    required this.openingHours,
    required this.priceRange,
    required this.address,
    required this.reviews,
    required this.openInMaps,
    required this.aspectTaste,
    required this.aspectPrice,
    required this.aspectService,
    required this.aspectAmbience,
    required this.aspectWifi,
  });

  // App & Brand
  final String appName;
  final String appTagline;

  // Bottom Navigation
  final String navDiscover;
  final String navMap;
  final String navSearch;
  final String navProfile;

  // Onboarding
  final String skip;
  final String next;
  final String getStarted;
  final String onboardingSlide1Title;
  final String onboardingSlide1Desc;
  final String onboardingSlide1Tag1;
  final String onboardingSlide1Tag2;
  final String onboardingSlide1Tag3;
  final String onboardingSlide2Title;
  final String onboardingSlide2Desc;
  final String onboardingSlide2Tag1;
  final String onboardingSlide2Tag2;
  final String onboardingSlide2Tag3;
  final String onboardingSlide3Title;
  final String onboardingSlide3Desc;
  final String onboardingSlide3Tag1;
  final String onboardingSlide3Tag2;
  final String onboardingSlide3Tag3;

  // Home Screen
  final String searchBarHint;
  final String recommendedForYou;
  final String popularCafes;
  final String matchPercent;
  final String tryAgain;
  final String failedToLoad;
  final String noCafesFound;
  final String saveCafe;
  final String removeSavedCafe;

  // Search Screen
  final String searchTitle;
  final String searchHint;
  final String tabSemantic;
  final String tabAbsa;
  final String searchEmptyPrompt;
  final String noRecommendationsFound;

  // Profile Screen
  final String profileTitle;
  final String anonymousUser;
  final String guestBadge;
  final String noAccountEmail;
  final String savedCafes;
  final String searchHistory;
  final String myReviews;
  final String settings;
  final String signOut;
  final String signOutConfirm;

  // Auth Screen
  final String loginWithGoogle;
  final String guestLogin;

  // Settings Screen
  final String settingsTitle;
  final String sectionAppearance;
  final String darkMode;
  final String darkModeDesc;
  final String lightMode;
  final String themeSystem;
  final String sectionLanguage;
  final String languageSelection;
  final String indonesian;
  final String english;
  final String sectionAbout;
  final String appVersion;
  final String aboutApp;
  final String aboutAppDesc;
  final String aiTechnology;
  final String aiTechnologyDesc;

  // Cafe Detail
  final String sentimentAnalysis;
  final String openingHours;
  final String priceRange;
  final String address;
  final String reviews;
  final String openInMaps;

  // ABSA Aspects
  final String aspectTaste;
  final String aspectPrice;
  final String aspectService;
  final String aspectAmbience;
  final String aspectWifi;

  // ─── Indonesian Locale (Default) ─────────────────────────────────────────
  static const AppStrings id = AppStrings(
    language: AppLanguage.id,
    appName: 'Cafind',
    appTagline: 'Pencari Cafe Pintar di Malang',
    navDiscover: 'Eksplorasi',
    navMap: 'Peta',
    navSearch: 'Pencarian',
    navProfile: 'Profil',
    skip: 'Lewati',
    next: 'Lanjut',
    getStarted: 'Mulai Sekarang',
    onboardingSlide1Title: 'Temukan Cafe Terbaik di Malang',
    onboardingSlide1Desc:
        'Jelajahi beragam tempat ngopi pilihan di Kota Malang lengkap dengan rating, jam buka, ulasan pengunjung, dan rentang harga.',
    onboardingSlide1Tag1: '20+ Cafe Terkurasi',
    onboardingSlide1Tag2: 'Jam Buka & Harga',
    onboardingSlide1Tag3: 'Rating Terpercaya',
    onboardingSlide2Title: 'Rekomendasi Cerdas Sesuai Vibe',
    onboardingSlide2Desc:
        'Cari tempat yang cocok untuk nugas tenang, wifi kencang, kopi nikmat, atau suasana instagrammable lewat analisis sentimen AI.',
    onboardingSlide2Tag1: 'Analisis Rasa & Harga',
    onboardingSlide2Tag2: 'Suasana & Pelayanan',
    onboardingSlide2Tag3: 'WiFi Kencang',
    onboardingSlide3Title: 'Eksplorasi Peta Interaktif',
    onboardingSlide3Desc:
        'Pantau persebaran lokasi cafe di sekitarmu melalui peta OpenStreetMap interaktif dan arahkan rute perjalanan secara langsung.',
    onboardingSlide3Tag1: 'Peta OpenStreetMap',
    onboardingSlide3Tag2: 'Pinpoint Akurat',
    onboardingSlide3Tag3: 'Navigasi Cepat',
    searchBarHint: 'Cari cafe buat nugas, kencan, nongkrong...',
    recommendedForYou: 'Rekomendasi Untukmu',
    popularCafes: 'Cafe Terpopuler',
    matchPercent: 'cocok',
    tryAgain: 'Coba Lagi',
    failedToLoad: 'Gagal memuat cafe',
    noCafesFound: 'Belum ada cafe yang sesuai',
    saveCafe: 'Simpan cafe',
    removeSavedCafe: 'Hapus dari tersimpan',
    searchTitle: 'Pencarian',
    searchHint: 'Cari nama cafe atau suasana...',
    tabSemantic: 'Semantic Search',
    tabAbsa: 'ABSA Filter',
    searchEmptyPrompt: 'Masukkan kriteria pencarian',
    noRecommendationsFound: 'Tidak ada rekomendasi yang sesuai',
    profileTitle: 'Profil',
    anonymousUser: 'Penjelajah Anonim',
    guestBadge: 'Tamu',
    noAccountEmail: 'Tidak ada akun terdaftar',
    savedCafes: 'Cafe Tersimpan',
    searchHistory: 'Riwayat Pencarian',
    myReviews: 'Ulasan Saya',
    settings: 'Pengaturan',
    signOut: 'Keluar',
    signOutConfirm: 'Apakah kamu yakin ingin keluar?',
    loginWithGoogle: 'Masuk dengan Google',
    guestLogin: 'Jelajahi Tanpa Akun',
    settingsTitle: 'Pengaturan',
    sectionAppearance: 'Tampilan',
    darkMode: 'Mode Gelap',
    darkModeDesc: 'Gunakan nuansa gelap ramah mata',
    lightMode: 'Mode Terang',
    themeSystem: 'Ikuti Sistem',
    sectionLanguage: 'Bahasa',
    languageSelection: 'Pilihan Bahasa',
    indonesian: 'Bahasa Indonesia',
    english: 'English (Inggris)',
    sectionAbout: 'Tentang',
    appVersion: 'Versi Aplikasi',
    aboutApp: 'Cafind Malang',
    aboutAppDesc: 'Aplikasi pencarian cafe cerdas berbasis Google Maps reviews & IndoBERT ABSA.',
    aiTechnology: 'Teknologi AI',
    aiTechnologyDesc: 'IndoBERT Aspect-Based Sentiment Analysis & SBERT Embeddings.',
    sentimentAnalysis: 'Analisis Sentimen AI',
    openingHours: 'Jam Operasional',
    priceRange: 'Rentang Harga',
    address: 'Alamat',
    reviews: 'Ulasan Pengunjung',
    openInMaps: 'Buka di Maps',
    aspectTaste: 'Rasa',
    aspectPrice: 'Harga',
    aspectService: 'Pelayanan',
    aspectAmbience: 'Suasana',
    aspectWifi: 'WiFi',
  );

  // ─── English Locale ──────────────────────────────────────────────────────
  static const AppStrings en = AppStrings(
    language: AppLanguage.en,
    appName: 'Cafind',
    appTagline: 'Smart Cafe Finder in Malang',
    navDiscover: 'Discover',
    navMap: 'Map',
    navSearch: 'Search',
    navProfile: 'Profile',
    skip: 'Skip',
    next: 'Next',
    getStarted: 'Get Started',
    onboardingSlide1Title: 'Discover Top Cafes in Malang',
    onboardingSlide1Desc:
        'Explore a curated collection of cafes across Malang with verified ratings, opening hours, visitor reviews, and price tiers.',
    onboardingSlide1Tag1: '20+ Curated Cafes',
    onboardingSlide1Tag2: 'Hours & Prices',
    onboardingSlide1Tag3: 'Trusted Ratings',
    onboardingSlide2Title: 'Smart AI Vibe Matching',
    onboardingSlide2Desc:
        'Find ideal spots for quiet studying, fast Wi-Fi, specialty coffee, or cozy ambience powered by deep learning sentiment analysis.',
    onboardingSlide2Tag1: 'Taste & Price ABSA',
    onboardingSlide2Tag2: 'Service & Ambience',
    onboardingSlide2Tag3: 'Fast Wi-Fi',
    onboardingSlide3Title: 'Interactive Map Exploration',
    onboardingSlide3Desc:
        'Locate cafes around you on an interactive OpenStreetMap and launch navigation directly to your next coffee hangout.',
    onboardingSlide3Tag1: 'OpenStreetMap',
    onboardingSlide3Tag2: 'Precise Pinpoints',
    onboardingSlide3Tag3: 'Instant Navigation',
    searchBarHint: 'Search cafes for studying, hanging out...',
    recommendedForYou: 'Recommended for You',
    popularCafes: 'Popular Cafes',
    matchPercent: 'match',
    tryAgain: 'Try Again',
    failedToLoad: 'Failed to load cafes',
    noCafesFound: 'No matching cafes found',
    saveCafe: 'Save cafe',
    removeSavedCafe: 'Remove from saved',
    searchTitle: 'Search',
    searchHint: 'Search cafe name or vibe...',
    tabSemantic: 'Semantic Search',
    tabAbsa: 'ABSA Filter',
    searchEmptyPrompt: 'Please enter search criteria',
    noRecommendationsFound: 'No matching recommendations found',
    profileTitle: 'Profile',
    anonymousUser: 'Anonymous Explorer',
    guestBadge: 'Guest',
    noAccountEmail: 'No registered account',
    savedCafes: 'Saved Cafes',
    searchHistory: 'Search History',
    myReviews: 'My Reviews',
    settings: 'Settings',
    signOut: 'Sign Out',
    signOutConfirm: 'Are you sure you want to sign out?',
    loginWithGoogle: 'Sign in with Google',
    guestLogin: 'Explore as Guest',
    settingsTitle: 'Settings',
    sectionAppearance: 'Appearance',
    darkMode: 'Dark Mode',
    darkModeDesc: 'Use low-glare dark aesthetic',
    lightMode: 'Light Mode',
    themeSystem: 'Follow System',
    sectionLanguage: 'Language',
    languageSelection: 'Language Selection',
    indonesian: 'Bahasa Indonesia (Indonesian)',
    english: 'English',
    sectionAbout: 'About',
    appVersion: 'App Version',
    aboutApp: 'Cafind Malang',
    aboutAppDesc: 'Smart cafe recommendation platform using Google Maps reviews & IndoBERT ABSA.',
    aiTechnology: 'AI Technology',
    aiTechnologyDesc: 'IndoBERT Aspect-Based Sentiment Analysis & SBERT Embeddings.',
    sentimentAnalysis: 'AI Sentiment Analysis',
    openingHours: 'Opening Hours',
    priceRange: 'Price Range',
    address: 'Address',
    reviews: 'Customer Reviews',
    openInMaps: 'Open in Maps',
    aspectTaste: 'Taste',
    aspectPrice: 'Price',
    aspectService: 'Service',
    aspectAmbience: 'Ambience',
    aspectWifi: 'WiFi',
  );
}

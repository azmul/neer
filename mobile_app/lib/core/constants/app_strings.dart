/// Shared, reused Bengali copy. Screen-specific prose lives with its screen
/// or in mock data; this holds brand + cross-screen labels to avoid drift.
abstract final class AppStrings {
  static const brand = 'নীড়';
  static const brandMark = 'নী';

  // Common actions
  static const next = 'পরবর্তী';
  static const finish = 'শেষ করুন';
  static const back = '←';
  static const confirm = 'নিশ্চিত করুন';
  static const choose = 'বেছে নিন';
  static const later = 'পরে করব';
  static const save = 'সেভ করুন';

  // Reassurance lines (appear repeatedly)
  static const fullyPrivate = 'সম্পূর্ণ গোপন';
  static const encrypted = 'এনক্রিপ্টেড';
  static const notAlone = 'আপনি একা নন।';

  // Generic states
  static const genericError = 'কিছু একটা সমস্যা হয়েছে।';
  static const genericErrorHint = 'একটু পরে আবার চেষ্টা করুন।';
  static const retry = 'আবার চেষ্টা করুন';

  // Payment
  static const bkash = 'bKash';
  static const nagad = 'Nagad';
  static const payment = 'পেমেন্ট';
  static const paymentNote =
      'পেমেন্ট bKash / Nagad · যেকোনো সময় বাতিল করতে পারবেন';

  // Bottom navigation labels (5 tabs)
  static const navJourney = 'যাত্রা';
  static const navBook = 'বুকিং';
  static const navSupport = 'সাপোর্ট';
  static const navReports = 'রিপোর্ট';
  static const navProfile = 'প্রোফাইল';
}

import '../model/google_office.dart';

extension OfficeDisplay on GoogleOffice {
  // Foto disimpan dengan ID kantor agar tetap bisa dibuka tanpa internet.
  String get imageAsset => 'assets/offices/$id.webp';

  String get regionLabel => switch (region) {
    'europe' => 'Eropa',
    'asia-pacific' => 'Asia Pasifik',
    'north-america' => 'Amerika Utara',
    'latin-america' => 'Amerika Latin',
    'africa-middle-east' => 'Afrika & Timur Tengah',
    _ => region,
  };
}

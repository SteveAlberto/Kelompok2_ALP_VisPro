class AppMessages {
  static const String networkError =
      'Tidak bisa terhubung ke server. Periksa koneksi internetmu.';
  static const String sessionExpired =
      'Sesi masuk sudah berakhir. Silakan masuk lagi.';
  static const String serverBusy =
      'Server sedang sibuk. Coba beberapa saat lagi.';
  static const String genericError =
      'Terjadi kendala saat memproses permintaan. Coba lagi.';
  static const String connectionConfigError =
      'Aplikasi belum bisa terhubung ke server. Coba lagi nanti.';
  static const String tooManyAttempts =
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  static const List<String> industrySectors = [
    'Industri Kimia',
    'Industri Baja & Logam',
    'Industri Makanan & Minuman',
    'Industri Tekstil',
    'Industri Semen & Konstruksi',
    'Industri Plastik & Karet',
    'Industri Kertas & Kemasan',
    'Lainnya',
  ];

  static const List<String> environmentalDocs = [
    'AMDAL',
    'UKL-UPL',
  ];

  static const List<String> provinces = [
    'Aceh',
    'Bali',
    'Banten',
    'Bengkulu',
    'DI Yogyakarta',
    'DKI Jakarta',
    'Gorontalo',
    'Jambi',
    'Jawa Barat',
    'Jawa Tengah',
    'Jawa Timur',
    'Kalimantan Barat',
    'Kalimantan Selatan',
    'Kalimantan Tengah',
    'Kalimantan Timur',
    'Kalimantan Utara',
    'Kepulauan Bangka Belitung',
    'Kepulauan Riau',
    'Lampung',
    'Maluku',
    'Maluku Utara',
    'Nusa Tenggara Barat',
    'Nusa Tenggara Timur',
    'Papua',
    'Riau',
    'Sulawesi Barat',
    'Sulawesi Selatan',
    'Sulawesi Tengah',
    'Sulawesi Tenggara',
    'Sulawesi Utara',
    'Sumatera Barat',
    'Sumatera Selatan',
    'Sumatera Utara',
  ];

  static const List<String> vehicleTypes = [
    'mobil_penumpang',
    'motor',
    'truk',
    'bus',
    'kereta',
    'pesawat',
  ];

  static String scopeLabel(int scope) {
    switch (scope) {
      case 1:
        return 'Emisi Langsung';
      case 2:
        return 'Energi Listrik & Uap';
      case 3:
        return 'Aktivitas Lainnya';
      default:
        return 'Aktivitas Lainnya';
    }
  }

  static String scopeShortLabel(int scope) {
    switch (scope) {
      case 1:
        return 'Emisi Langsung';
      case 2:
        return 'Listrik & Uap';
      case 3:
        return 'Aktivitas Lainnya';
      default:
        return 'Aktivitas Lainnya';
    }
  }

  static String scopeSubtitle(int scope) {
    switch (scope) {
      case 1:
        return 'Kendaraan, genset, mesin pabrik';
      case 2:
        return 'Listrik PLN, pendingin, uap';
      case 3:
        return 'Bahan baku, pengiriman, limbah, perjalanan';
      default:
        return '';
    }
  }

  static String categoryStatusLabel(String status) {
    switch (status) {
      case 'not_started':
        return 'Belum Diisi';
      case 'draft':
        return 'Masih Draf';
      case 'recorded':
        return 'Sudah Tercatat';
      case 'not_relevant':
        return 'Tidak Dipakai';
      default:
        return 'Belum Diisi';
    }
  }

  static String calculationMethodLabel(String method) {
    switch (method) {
      case 'actual':
        return 'Isi Jumlah Langsung';
      case 'estimate':
        return 'Hitung Perkiraan Otomatis';
      default:
        return 'Isi Jumlah Langsung';
    }
  }

  static String priorityLabel(String priority) {
    switch (priority) {
      case 'high':
        return 'Prioritas Tinggi';
      case 'medium':
        return 'Prioritas Sedang';
      case 'low':
        return 'Prioritas Rendah';
      default:
        return 'Prioritas Sedang';
    }
  }

  static String recommendationStatusLabel(String status) {
    switch (status) {
      case 'recommended':
        return 'Direkomendasikan';
      case 'evaluating':
        return 'Dalam Evaluasi';
      case 'in_progress':
        return 'Sedang Berjalan';
      default:
        return 'Direkomendasikan';
    }
  }

  static String recommendationActionLabel(String status) {
    return status == 'recommended'
        ? 'Terapkan Rencana'
        : 'Lihat Detail Rencana';
  }

  static String vehicleTypeLabel(String type) {
    switch (type) {
      case 'mobil_penumpang':
        return 'Mobil Penumpang';
      case 'motor':
        return 'Motor';
      case 'truk':
        return 'Truk';
      case 'bus':
        return 'Bus';
      case 'kereta':
        return 'Kereta';
      case 'pesawat':
        return 'Pesawat';
      default:
        return type;
    }
  }

  static String fromServerError(String? rawError, {int? statusCode}) {
    final normalized = (rawError ?? '').trim();

    switch (normalized) {
      case 'Please provide all required fields.':
        return 'Lengkapi semua kolom wajib dulu ya.';
      case 'Please provide email.':
        return 'Masukkan email resmi perusahaan dulu ya.';
      case 'Please provide password.':
        return 'Masukkan kata sandi dulu ya.';
      case 'Please provide company_name.':
        return 'Masukkan nama perusahaan dulu ya.';
      case 'Please provide name.':
        return 'Masukkan nama item dulu ya.';
      case 'Password must be at least 8 characters with uppercase letters and numbers.':
        return 'Kata sandi minimal 8 karakter dan wajib ada huruf besar serta angka.';
      case 'Password confirmation does not match.':
        return 'Konfirmasi kata sandi belum sama.';
      case 'Email is already registered.':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'Incorrect email or password.':
        return 'Email atau kata sandi belum cocok.';
      case 'Invalid Auth key.':
        return sessionExpired;
      case 'Invalid API key.':
      case 'API key is missing.':
        return connectionConfigError;
      case 'NIB must be 13 digits.':
        return 'Nomor NIB harus terdiri dari tepat 13 angka.';
      case 'Postal code must be 5 digits.':
        return 'Kode pos harus terdiri dari tepat 5 angka.';
      case 'Invalid environmental_doc.':
        return 'Pilih dokumen lingkungan AMDAL atau UKL-UPL.';
      case 'Category has no items to record.':
        return 'Tambahkan minimal 1 data dulu sebelum menyimpan kategori.';
      case 'Category still has items. Delete them first.':
        return 'Hapus semua data di kategori ini dulu sebelum menandainya tidak dipakai.';
      case 'Category not found.':
        return 'Kategori tidak ditemukan.';
      case 'Item not found.':
        return 'Data tidak ditemukan atau sudah dihapus.';
      case 'Invalid category_id.':
        return 'Kategori yang dipilih tidak sesuai.';
      case 'Invalid factor_id.':
        return 'Sumber faktor emisi yang dipilih tidak sesuai.';
      case 'Factor does not match category.':
        return 'Sumber faktor emisi tidak cocok dengan kategori ini.';
      case 'Invalid calculation_method.':
        return 'Pilih metode perhitungan yang tersedia.';
      case 'Invalid status.':
        return 'Status kategori yang dipilih tidak valid.';
      case 'Invalid year.':
        return 'Tahun laporan yang dipilih tidak valid.';
      case 'Invalid scope.':
        return 'Pilihan kelompok emisi tidak valid.';
      case 'Quantity must be a positive number.':
        return 'Jumlah aktivitas harus berupa angka lebih dari 0.';
      case 'Details are incomplete for estimate.':
        return 'Lengkapi rincian perhitungan perkiraan terlebih dulu.';
      case 'Estimate is not supported for this category.':
        return 'Kategori ini memakai pengisian jumlah langsung.';
      case 'Invalid period range.':
        return 'Bulan selesai tidak boleh lebih awal dari bulan mulai dan harus di tahun yang sama.';
      case 'Too many attempts. Please try again later.':
        return tooManyAttempts;
      case 'Something went wrong. Please try again later.':
        return serverBusy;
    }

    if (statusCode == 401) {
      return sessionExpired;
    }
    if (statusCode == 403) {
      return connectionConfigError;
    }
    if (statusCode == 429) {
      return tooManyAttempts;
    }
    if (statusCode != null && statusCode >= 500) {
      return serverBusy;
    }
    if (normalized.isEmpty) {
      return networkError;
    }
    return genericError;
  }
}

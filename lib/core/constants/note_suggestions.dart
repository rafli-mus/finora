/// Saran catatan cepat per kategori bawaan, berisi aktivitas keuangan
/// sehari-hari yang umum di Indonesia.
abstract final class NoteSuggestions {
  static const Map<String, List<String>> byCategory = {
    'exp_makanan': ['Makan di warung', 'Beli kopi', 'Nasi padang', 'Jajan gorengan'],
    'exp_transportasi': ['Bensin motor', 'Parkir', 'Ojek online', 'KRL / TransJakarta'],
    'exp_belanja': ['Belanja online', 'Beli baju', 'Belanja di minimarket'],
    'exp_pendidikan': ['Pembayaran UKT', 'Fotokopi & buku', 'Kursus online'],
    'exp_pulsa': ['Paket internet', 'Isi pulsa', 'WiFi rumah'],
    'exp_listrik': ['Token listrik', 'Tagihan PLN'],
    'exp_rumah': ['Belanja kebutuhan bulanan', 'Gas LPG', 'Air galon', 'Bayar kos'],
    'exp_kesehatan': ['Obat di apotek', 'Periksa ke klinik', 'Iuran BPJS'],
    'exp_hiburan': ['Nonton bioskop', 'Langganan streaming', 'Nongkrong'],
    'exp_sedekah': ['Sedekah Jumat', 'Infak masjid', 'Donasi bencana', 'Zakat'],
    'inc_gaji': ['Gaji bulanan', 'Lembur'],
    'inc_uang_saku': ['Uang saku bulanan', 'Kiriman orang tua'],
    'inc_usaha': ['Penjualan hari ini', 'Pesanan online'],
    'inc_freelance': ['Proyek desain', 'Proyek website', 'Jasa terjemahan'],
    'inc_beasiswa': ['Beasiswa semester', 'Bantuan pendidikan'],
    'inc_bonus': ['THR', 'Bonus kinerja'],
    'inc_hadiah': ['Angpao', 'Hadiah ulang tahun', 'Hadiah lomba'],
  };

  /// Nominal cepat yang umum dipakai.
  static const List<int> quickAmounts = [10000, 20000, 50000, 100000, 500000];
}

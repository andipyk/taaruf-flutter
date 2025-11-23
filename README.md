# Taaruf Mandiri

Aplikasi Flutter untuk proses taaruf private antara dua orang dengan fokus pada kuis saling mengenal, diskusi topik penting, dan tracking perjalanan taaruf. Semua data disimpan secara lokal di perangkat untuk menjaga privasi maksimal.

## Fitur Aplikasi

### 1. Onboarding & Pairing
- Sistem invite code untuk menghubungkan dua pengguna
- Person 1 generate kode invite (8 digit alphanumeric)
- Person 2 input kode untuk pairing
- Validasi otomatis dan konfirmasi pairing

### 2. Questionnaire System
- Membuat pertanyaan custom dengan kategori
- Menjawab pertanyaan dari diri sendiri dan pasangan
- Melihat jawaban pasangan setelah dijawab
- Status tracking untuk setiap pertanyaan (belum dijawab, sudah dijawab, sudah dilihat)
- Kategori: Agama, Keluarga, Karir, Lifestyle, Nilai, Komunikasi, Masa Depan, dan Lainnya

### 3. Important Topics
- Mengelola daftar topik penting untuk diskusi
- 3 topik bawaan: Agama & Ibadah, Keluarga & Latar Belakang, Masa Depan & Tujuan
- Rekomendasi topik lainnya dapat ditambahkan sesuai kebutuhan
- Catat poin-poin diskusi untuk setiap topik
- Mark topik sebagai "sudah didiskusikan" atau "pending"

### 4. Timeline & Milestones
- Visual timeline perjalanan taaruf
- Milestone otomatis:
  - First connection (koneksi pertama)
  - First question answered (pertanyaan pertama dijawab)
  - First topic discussed (topik pertama didiskusikan)
  - Decision made (keputusan dibuat)
- Tambah milestone custom dengan tanggal
- Tracking history perjalanan taaruf

### 5. Decision Tracking
- Catat status keputusan: "In Progress", "Continue", atau "Stop"
- Area notes/refleksi untuk setiap keputusan
- Tracking tanggal keputusan
- Privacy: setiap user hanya bisa update decision mereka sendiri
- Optional sharing decision dengan pasangan

## Cara Menggunakan

### Instalasi dan Setup

1. **Clone repository** (jika dari Git):
```bash
git clone <repository-url>
cd taaruf_mandiri
```

2. **Install dependencies**:
```bash
flutter pub get
```

3. **Run aplikasi**:
```bash
flutter run
```

### Proses Pairing

#### Person 1 (Pembuat Kode):
1. Buka aplikasi untuk pertama kali
2. Pilih "Saya Person 1" di onboarding screen
3. Sistem akan generate invite code (8 digit)
4. Bagikan kode ini kepada pasangan Anda

#### Person 2 (Penerima Kode):
1. Buka aplikasi untuk pertama kali
2. Pilih "Saya Person 2" di onboarding screen
3. Input invite code yang diterima dari Person 1
4. Klik "Pairing" untuk menghubungkan

### Menggunakan Fitur-Fitur Utama

#### Membuat dan Menjawab Pertanyaan
1. Buka tab **Questions** di bottom navigation
2. Klik tombol **+** untuk membuat pertanyaan baru
3. Isi pertanyaan dan pilih kategori
4. Lihat daftar pertanyaan dari Anda dan pasangan
5. Klik pertanyaan untuk melihat detail dan menjawab
6. Jawab pertanyaan dengan klik tombol **Jawab**

#### Menambah dan Mendiskusikan Topik
1. Buka tab **Topics** di bottom navigation
2. Secara default ada 3 topik bawaan yang penting
3. Tambah topik lainnya (dari rekomendasi atau custom) dengan tombol **+**
4. Klik topik untuk melihat detail
5. Tambah catatan diskusi di area notes
6. Mark topik sebagai "Sudah Didiskusikan" setelah selesai

#### Melihat Timeline
1. Buka tab **Timeline** di bottom navigation
2. Lihat milestone otomatis yang tercatat
3. Tambah milestone custom dengan tombol **+**
4. Isi judul, deskripsi, dan tanggal milestone

#### Update Status Keputusan
1. Buka tab **Home** di bottom navigation
2. Scroll ke bagian "Decision Status"
3. Klik card decision Anda
4. Update status: In Progress, Continue, atau Stop
5. Tambah notes/refleksi jika diperlukan

### Exclude `.cursor/` Secara Lokal

Jika Anda menggunakan Cursor IDE dan tidak ingin folder `.cursor/` ter-upload ke repository:

1. Tambahkan ke `.git/info/exclude`:
```bash
echo ".cursor/" >> .git/info/exclude
```

2. Atau edit manual file `.git/info/exclude` dan tambahkan:
```
# Cursor IDE (local only)
.cursor/
```

**Note**: File `.git/info/exclude` adalah local git exclude yang tidak di-commit ke repository, berbeda dengan `.gitignore` yang dibagikan ke semua developer.

## Limitasi

- **Hanya bisa digunakan di satu perangkat**: Data disimpan secara lokal menggunakan Hive, sehingga tidak tersinkronisasi antar perangkat. Jika Anda ganti perangkat, data akan hilang.

## Todo Ke Depan

1. **Cloud sync / backup data**: Implementasi sinkronisasi data ke cloud (Firebase/Supabase) untuk backup dan restore data
2. **Export data ke file**: Fitur export data ke JSON/PDF untuk backup manual atau dokumentasi
3. **Notifikasi reminder**: Reminder untuk menjawab pertanyaan, diskusi topik, atau update milestone

## Tech Stack

- **Flutter** 3.10.0+
- **State Management**: Riverpod
- **Local Storage**: Hive + Shared Preferences
- **UI Components**: Material Design 3
- **Additional**: Google Fonts, UUID, Intl, Staggered Animations, Shimmer

## Developer

Untuk testing, aplikasi memiliki fitur switch person (tombol swap di app bar) untuk memudahkan testing kedua role tanpa perlu pairing ulang.

## License

This project is private and intended for personal use only.

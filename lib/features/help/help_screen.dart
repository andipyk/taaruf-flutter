import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cara Pakai Aplikasi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Panduan Penggunaan',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Pelajari cara menggunakan aplikasi Taaruf Mandiri',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Section: Pairing
              _HelpSection(
                icon: Icons.link,
                title: '1. Menghubungkan Dua Orang',
                color: Theme.of(context).primaryColor,
                children: [
                  _HelpItem(
                    title: 'Person 1 (Pembuat Kode)',
                    description:
                        '• Pilih role sebagai Person 1 saat onboarding\n'
                        '• Klik "Buat Kode Undangan" untuk membuat kode 8 karakter\n'
                        '• Salin kode dan bagikan ke Person 2\n'
                        '• Klik "Simpan" untuk menyimpan kode',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Person 2 (Bergabung)',
                    description:
                        '• Pilih role sebagai Person 2 saat onboarding\n'
                        '• Masukkan kode undangan dari Person 1\n'
                        '• Klik "Bergabung" untuk terhubung\n'
                        '• Setelah terhubung, Anda akan masuk ke halaman utama',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section: Questionnaire
              _HelpSection(
                icon: Icons.quiz,
                title: '2. Sistem Pertanyaan',
                color: AppTheme.secondaryColor,
                children: [
                  _HelpItem(
                    title: 'Membuat Pertanyaan',
                    description:
                        '• Klik tombol "+" untuk membuat pertanyaan baru\n'
                        '• Tulis pertanyaan yang ingin Anda tanyakan\n'
                        '• Pilih kategori (opsional)\n'
                        '• Simpan pertanyaan',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Menjawab Pertanyaan',
                    description:
                        '• Klik pada pertanyaan yang belum dijawab\n'
                        '• Tulis jawaban Anda\n'
                        '• Simpan jawaban\n'
                        '• Setelah dijawab, partner bisa melihat jawaban Anda',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Melihat Jawaban Partner',
                    description:
                        '• Pertanyaan yang sudah dijawab partner akan menampilkan jawaban mereka\n'
                        '• Klik pada pertanyaan untuk melihat detail jawaban',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section: Topics
              _HelpSection(
                icon: Icons.topic,
                title: '3. Topik Diskusi',
                color: Theme.of(context).primaryColorDark,
                children: [
                  _HelpItem(
                    title: 'Topik Predefined',
                    description:
                        '• Aplikasi menyediakan topik-topik penting yang sudah tersedia\n'
                        '• Topik meliputi: Agama, Keluarga, Karir, Lifestyle, dll\n'
                        '• Klik topik untuk melihat detail dan menambahkan catatan',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Topik Custom',
                    description:
                        '• Klik tombol "+" untuk membuat topik baru\n'
                        '• Tulis judul dan deskripsi topik\n'
                        '• Simpan topik baru',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Diskusi & Catatan',
                    description:
                        '• Klik pada topik untuk menambahkan catatan diskusi\n'
                        '• Tandai topik sebagai "Sudah Didiskusikan" setelah selesai\n'
                        '• Catatan bisa diedit kapan saja',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section: Timeline
              _HelpSection(
                icon: Icons.timeline,
                title: '4. Timeline & Milestones',
                color: AppTheme.secondaryDark,
                children: [
                  _HelpItem(
                    title: 'Milestone Otomatis',
                    description:
                        '• Aplikasi otomatis membuat milestone penting:\n'
                        '  - First connection (saat pairing)\n'
                        '  - First question answered\n'
                        '  - First topic discussed\n'
                        '  - Decision made',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Milestone Custom',
                    description:
                        '• Klik tombol "+" untuk menambahkan milestone sendiri\n'
                        '• Tulis judul dan deskripsi milestone\n'
                        '• Pilih tanggal milestone\n'
                        '• Simpan milestone',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Melihat Timeline',
                    description:
                        '• Timeline menampilkan semua milestone secara kronologis\n'
                        '• Milestone terbaru muncul di atas\n'
                        '• Klik milestone untuk melihat detail',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section: Decision
              _HelpSection(
                icon: Icons.check_circle,
                title: '5. Tracking Keputusan',
                color: Theme.of(context).primaryColor,
                children: [
                  _HelpItem(
                    title: 'Status Keputusan',
                    description:
                        '• In Progress: Proses taaruf masih berjalan\n'
                        '• Continue: Memutuskan untuk melanjutkan\n'
                        '• Stop: Memutuskan untuk berhenti',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Catatan & Refleksi',
                    description:
                        '• Tambahkan catatan atau refleksi tentang keputusan Anda\n'
                        '• Catatan bersifat pribadi (hanya Anda yang bisa melihat)\n'
                        '• Update status kapan saja sesuai perkembangan',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Section: Tips
              _HelpSection(
                icon: Icons.lightbulb,
                title: 'Tips & Saran',
                color: AppTheme.secondaryColor,
                children: [
                  _HelpItem(
                    title: 'Privasi & Keamanan',
                    description:
                        '• Semua data disimpan lokal di perangkat Anda\n'
                        '• Tidak ada data yang dikirim ke server\n'
                        '• Pastikan perangkat Anda aman',
                  ),
                  const SizedBox(height: 16),
                  _HelpItem(
                    title: 'Penggunaan Optimal',
                    description:
                        '• Jawab pertanyaan dengan jujur dan terbuka\n'
                        '• Diskusikan topik penting secara bertahap\n'
                        '• Update timeline untuk melacak perkembangan\n'
                        '• Refleksikan keputusan secara berkala',
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<Widget> children;

  const _HelpSection({
    required this.icon,
    required this.title,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String title;
  final String description;

  const _HelpItem({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.6,
                color: AppTheme.textSecondary,
              ),
        ),
      ],
    );
  }
}



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_theme_type.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Theme Section
          Text(
            'Tema Aplikasi',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih tema yang sesuai dengan preferensi Anda',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          
          // Ocean Theme Card
          _buildThemeCard(
            context: context,
            ref: ref,
            themeType: AppThemeType.ocean,
            isSelected: currentTheme == AppThemeType.ocean,
            title: AppThemeType.ocean.name,
            description: AppThemeType.ocean.description,
            primaryColor: AppTheme.oceanPrimary,
            lightColor: AppTheme.oceanPrimaryLight,
            darkColor: AppTheme.oceanPrimaryDark,
          ),
          
          const SizedBox(height: 16),
          
          // Rose Theme Card
          _buildThemeCard(
            context: context,
            ref: ref,
            themeType: AppThemeType.rose,
            isSelected: currentTheme == AppThemeType.rose,
            title: AppThemeType.rose.name,
            description: AppThemeType.rose.description,
            primaryColor: AppTheme.rosePrimary,
            lightColor: AppTheme.rosePrimaryLight,
            darkColor: AppTheme.rosePrimaryDark,
          ),
          
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          
          // About Section
          Text(
            'Tentang Aplikasi',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versi Aplikasi'),
            subtitle: const Text('1.0.0'),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeCard({
    required BuildContext context,
    required WidgetRef ref,
    required AppThemeType themeType,
    required bool isSelected,
    required String title,
    required String description,
    required Color primaryColor,
    required Color lightColor,
    required Color darkColor,
  }) {
    return InkWell(
      onTap: () async {
        await ref.read(themeProvider.notifier).setTheme(themeType);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tema berhasil diubah ke $title'),
              duration: const Duration(seconds: 2),
              backgroundColor: primaryColor,
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[300]!,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Color Preview
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [lightColor, primaryColor, darkColor],
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Theme Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.check_circle,
                          color: primaryColor,
                          size: 24,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Radio Button
            Radio<AppThemeType>(
              value: themeType,
              groupValue: isSelected ? themeType : null,
              onChanged: (_) async {
                await ref.read(themeProvider.notifier).setTheme(themeType);
              },
              activeColor: primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/invite_code_generator.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../data/models/pairing_info.dart';
import '../main_navigation/main_navigation.dart';

class PairingScreen extends ConsumerStatefulWidget {
  final String userRole;
  
  const PairingScreen({
    super.key,
    required this.userRole,
  });

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  final _inviteCodeController = TextEditingController();
  String? _generatedCode;
  bool _isLoading = false;
  String? _errorMessage;
  bool _codeCopied = false;
  bool _isPaired = false;

  @override
  void initState() {
    super.initState();
    _checkExistingPairing();
  }

  Future<void> _checkExistingPairing() async {
    final pairingInfo = await PairingStorage.getPairingInfo();
    if (pairingInfo != null && pairingInfo.isPaired()) {
      final currentUserId = await PairingStorage.getCurrentUserId();
      if (currentUserId != null) {
        setState(() {
          _isPaired = true;
        });
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainNavigation()),
          );
        }
      }
    } else if (pairingInfo != null && !pairingInfo.isPaired()) {
      // Person 1 has generated code but Person 2 hasn't joined yet
      setState(() {
        _generatedCode = pairingInfo.inviteCode;
        _isPaired = false;
      });
    }
  }

  Future<void> _generateAndSaveInviteCode() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final code = InviteCodeGenerator.generate();
      
      // Auto-save immediately after generation
      final pairingInfo = PairingInfo(
        inviteCode: code,
        person1Id: AppConstants.person1Id,
        person2Id: '', // Will be filled when person 2 joins
        pairedAt: DateTime.now(),
        isActive: false, // Not active until person 2 joins
      );

      await PairingStorage.savePairingInfo(pairingInfo);
      await PairingStorage.saveCurrentUserId(AppConstants.person1Id);

      setState(() {
        _generatedCode = code;
        _isLoading = false;
      });

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Kode undangan berhasil dibuat!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal membuat kode. Coba lagi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _joinWithCode() async {
    final code = _inviteCodeController.text.trim().toUpperCase();
    
    if (!InviteCodeGenerator.isValid(code)) {
      setState(() {
        _errorMessage = 'Kode undangan tidak valid';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get existing pairing info
      final existingPairing = await PairingStorage.getPairingInfo();
      
      if (existingPairing == null || existingPairing.inviteCode != code) {
        setState(() {
          _errorMessage = 'Kode undangan tidak ditemukan';
          _isLoading = false;
        });
        return;
      }

      // Update pairing with Person 2
      final pairingInfo = PairingInfo(
        inviteCode: code,
        person1Id: existingPairing.person1Id,
        person2Id: AppConstants.person2Id,
        pairedAt: DateTime.now(),
        isActive: true,
      );

      await PairingStorage.savePairingInfo(pairingInfo);
      await PairingStorage.saveCurrentUserId(AppConstants.person2Id);

      if (mounted) {
        HapticFeedback.mediumImpact();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigation()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal bergabung. Coba lagi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _copyToClipboard() async {
    if (_generatedCode != null) {
      await Clipboard.setData(ClipboardData(text: _generatedCode!));
      HapticFeedback.lightImpact();
      
      setState(() {
        _codeCopied = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check, color: Colors.white),
                SizedBox(width: 8),
                Text('Kode berhasil disalin!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // Reset copied state after animation
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _codeCopied = false;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPerson1 = widget.userRole == AppConstants.person1Id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pairing'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Indicator
              if (isPerson1 && _generatedCode != null)
                _PairingStatusCard(
                  isPaired: _isPaired,
                  inviteCode: _generatedCode!,
                ),
              
              const SizedBox(height: 24),
              
              if (isPerson1) ...[
                // Person 1: Generate Code
                Text(
                  'Buat Kode Undangan',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Klik tombol di bawah untuk membuat kode undangan, lalu bagikan ke Person 2',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                if (_generatedCode == null)
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _generateAndSaveInviteCode,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.qr_code),
                    label: Text(_isLoading ? 'Membuat...' : 'Buat Kode Undangan'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  )
                else ...[
                  // Generated Code Display
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColorLight.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Kode Undangan Anda',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SelectableText(
                          _generatedCode!,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            letterSpacing: 4,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _copyToClipboard,
                                icon: Icon(
                                  _codeCopied ? Icons.check : Icons.copy,
                                  color: _codeCopied ? Colors.green : null,
                                ),
                                label: Text(_codeCopied ? 'Tersalin!' : 'Salin Kode'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _codeCopied ? Colors.green : null,
                                  side: BorderSide(
                                    color: _codeCopied ? Colors.green : Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Bagikan kode ini ke Person 2 untuk memulai proses taaruf',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.blue[900],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ] else ...[
                // Person 2: Enter Code
                Text(
                  'Masukkan Kode Undangan',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Masukkan kode undangan yang diberikan oleh Person 1',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                TextField(
                  controller: _inviteCodeController,
                  decoration: InputDecoration(
                    labelText: 'Kode Undangan',
                    hintText: 'Masukkan 8 karakter',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.vpn_key),
                    suffixIcon: _inviteCodeController.text.length == 8
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLength: 8,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 24),
                
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.errorColor),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: AppTheme.errorColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: AppTheme.errorColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                if (_errorMessage != null) const SizedBox(height: 16),
                
                ElevatedButton.icon(
                  onPressed: _isLoading || _inviteCodeController.text.length != 8
                      ? null
                      : _joinWithCode,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.person_add),
                  label: Text(_isLoading ? 'Bergabung...' : 'Bergabung'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PairingStatusCard extends StatelessWidget {
  final bool isPaired;
  final String inviteCode;

  const _PairingStatusCard({
    required this.isPaired,
    required this.inviteCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPaired ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaired ? Colors.green : Colors.orange,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPaired ? Icons.check_circle : Icons.pending,
            color: isPaired ? Colors.green : Colors.orange,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPaired ? 'Sudah Terhubung' : 'Menunggu Person 2',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isPaired ? Colors.green[900] : Colors.orange[900],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isPaired
                      ? 'Anda sudah terhubung dengan partner'
                      : 'Bagikan kode $inviteCode ke Person 2',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isPaired ? Colors.green[800] : Colors.orange[800],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/decision.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../core/utils/date_formatter.dart';
import '../../widgets/shared/confirmation_dialog.dart';

class DecisionScreen extends ConsumerStatefulWidget {
  const DecisionScreen({super.key});

  @override
  ConsumerState<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends ConsumerState<DecisionScreen> {
  final _notesController = TextEditingController();
  String? _currentUserId;
  Decision? _currentDecision;
  String _selectedStatus = AppConstants.decisionInProgress;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDecision();
  }

  Future<void> _loadDecision() async {
    final userId = await PairingStorage.getCurrentUserId();
    if (userId == null) return;

    setState(() {
      _currentUserId = userId;
    });

    final repository = ref.read(decisionRepositoryProvider);
    final decision = repository.getDecisionByUser(userId);
    
    if (decision != null) {
      setState(() {
        _currentDecision = decision;
        _selectedStatus = decision.status;
        _notesController.text = decision.notes ?? '';
      });
    }
  }

  Future<void> _saveDecision() async {
    if (_currentUserId == null) return;

    // Show confirmation if changing to stop status
    if (_selectedStatus == AppConstants.decisionStop &&
        _currentDecision?.status != AppConstants.decisionStop) {
      final confirmed = await ConfirmationDialog.show(
        context: context,
        title: 'Konfirmasi Keputusan',
        message: 'Apakah Anda yakin ingin menghentikan proses taaruf? Tindakan ini dapat diubah nanti.',
        confirmText: 'Ya, Hentikan',
        cancelText: 'Batal',
        confirmColor: Colors.red,
        icon: Icons.warning,
      );

      if (confirmed != true) {
        return;
      }
    }

    final previousStatus = _currentDecision?.status;
    final previousNotes = _currentDecision?.notes;

    setState(() {
      _isLoading = true;
    });

    try {
      final decision = Decision(
        userId: _currentUserId!,
        status: _selectedStatus,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        updatedAt: DateTime.now(),
      );

      final repository = ref.read(decisionRepositoryProvider);
      await repository.saveDecision(decision);

      setState(() {
        _currentDecision = decision;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Keputusan berhasil disimpan'),
            action: previousStatus != null
                ? SnackBarAction(
                    label: 'BATAL',
                    textColor: Colors.white,
                    onPressed: () async {
                      // Undo: restore previous decision
                      final undoDecision = Decision(
                        userId: _currentUserId!,
                        status: previousStatus,
                        notes: previousNotes,
                        updatedAt: DateTime.now(),
                      );
                      await repository.saveDecision(undoDecision);
                      setState(() {
                        _currentDecision = undoDecision;
                        _selectedStatus = previousStatus;
                        _notesController.text = previousNotes ?? '';
                      });
                    },
                  )
                : null,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return 'Dalam Proses';
      case AppConstants.decisionContinue:
        return 'Lanjut';
      case AppConstants.decisionStop:
        return 'Berhenti';
      default:
        return 'Tidak Diketahui';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return Colors.orange;
      case AppConstants.decisionContinue:
        return Colors.green;
      case AppConstants.decisionStop:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keputusan'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Status Keputusan',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Rekam keputusan Anda dalam proses taaruf ini',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              
              // Current Status Display
              if (_currentDecision != null) ...[
                Card(
                  color: _getStatusColor(_currentDecision!.status).withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status Saat Ini',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          label: Text(_getStatusLabel(_currentDecision!.status)),
                          backgroundColor: _getStatusColor(_currentDecision!.status).withOpacity(0.3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Terakhir diupdate: ${DateFormatter.formatDateTime(_currentDecision!.updatedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Status Selection
              Text(
                'Pilih Status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ...AppConstants.decisionStatuses.map((status) {
                return RadioListTile<String>(
                  title: Text(_getStatusLabel(status)),
                  value: status,
                  groupValue: _selectedStatus,
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                );
              }).toList(),
              const SizedBox(height: 24),
              
              // Notes Section
              Text(
                'Catatan (Opsional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Tulis refleksi atau catatan tentang keputusan ini...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 8,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 32),
              
              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveDecision,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Keputusan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


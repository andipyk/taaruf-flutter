import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../data/models/milestone.dart';

class AddMilestoneScreen extends ConsumerStatefulWidget {
  const AddMilestoneScreen({super.key});

  @override
  ConsumerState<AddMilestoneScreen> createState() => _AddMilestoneScreenState();
}

class _AddMilestoneScreenState extends ConsumerState<AddMilestoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isRecommendationsExpanded = false;
  String? _selectedRecommendedMilestone;
  List<String> _existingMilestoneTitles = [];

  @override
  void initState() {
    super.initState();
    _loadExistingMilestones();
  }

  Future<void> _loadExistingMilestones() async {
    final repository = ref.read(milestoneRepositoryProvider);
    final milestones = repository.getAllMilestones();
    setState(() {
      _existingMilestoneTitles = milestones.map((m) => m.title).toList();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _selectRecommendedMilestone(String title, String description) {
    if (_existingMilestoneTitles.contains(title)) return;
    
    setState(() {
      if (_selectedRecommendedMilestone == title) {
        // Deselect
        _selectedRecommendedMilestone = null;
        _titleController.clear();
        _descriptionController.clear();
      } else {
        // Select and auto-fill both title and description
        _selectedRecommendedMilestone = title;
        _titleController.text = title;
        _descriptionController.text = description;
      }
    });
  }

  Widget _buildRecommendedMilestones() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Toggle Button
        InkWell(
          onTap: () {
            setState(() {
              _isRecommendationsExpanded = !_isRecommendationsExpanded;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.05),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Theme.of(context).primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Lihat Rekomendasi Milestone',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _isRecommendationsExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Animated Recommendations Section
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: _isRecommendationsExpanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      'Pilih dari milestone yang direkomendasikan atau buat milestone custom',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.recommendedMilestones.entries.map((entry) {
                        final title = entry.key;
                        final description = entry.value;
                        final isExisting = _existingMilestoneTitles.contains(title);
                        final isSelected = _selectedRecommendedMilestone == title;
                        
                        return FilterChip(
                          label: Text(title),
                          selected: isSelected,
                          onSelected: isExisting ? null : (_) => _selectRecommendedMilestone(title, description),
                          avatar: isExisting 
                            ? const Icon(Icons.check, size: 18)
                            : null,
                          backgroundColor: isExisting ? Colors.grey[200] : null,
                          selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                          checkmarkColor: Theme.of(context).primaryColor,
                          tooltip: isExisting ? 'Milestone ini sudah ditambahkan' : 'Pilih milestone ini',
                        );
                      }).toList(),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _saveMilestone() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final milestone = Milestone(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        type: AppConstants.milestoneTypeCustom,
      );

      final repository = ref.read(milestoneRepositoryProvider);
      await repository.saveMilestone(milestone);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Milestone berhasil ditambahkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Milestone'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat Milestone Baru',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tandai momen penting dalam perjalanan taaruf',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                
                // Recommended Milestones Section
                _buildRecommendedMilestones(),
                
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Milestone',
                    hintText: 'Contoh: Pertemuan Pertama',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul milestone tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    hintText: 'Jelaskan milestone ini...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveMilestone,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Milestone'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../providers/domain/entities/service_provider.dart';
import '../../../providers/domain/repositories/provider_repository.dart';

class WorkerServiceCardsPage extends StatefulWidget {
  const WorkerServiceCardsPage({super.key});

  @override
  State<WorkerServiceCardsPage> createState() => _WorkerServiceCardsPageState();
}

class _WorkerServiceCardsPageState extends State<WorkerServiceCardsPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _coverageController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();

  String _category = AppConstants.serviceCategories.first;
  bool _submitting = false;
  bool _loading = true;
  String? _editingServiceId;
  List<ServiceProvider> _cards = [];

  bool get _isEditing => _editingServiceId != null;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _coverageController.dispose();
    _hourlyRateController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadCards() async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) return;

    setState(() => _loading = true);
    try {
      final cards =
          await context.read<ProviderRepository>().getProviderServiceCards(workerId);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load cards: $e')),
      );
    }
  }

  void _clearForm() {
    _editingServiceId = null;
    _titleController.clear();
    _coverageController.clear();
    _hourlyRateController.clear();
    _locationController.clear();
    _bioController.clear();
    _category = AppConstants.serviceCategories.first;
  }

  void _startEdit(ServiceProvider card) {
    setState(() {
      _editingServiceId = card.id;
      _titleController.text = card.name;
      _coverageController.text = card.coverage ?? '';
      _hourlyRateController.text = card.hourlyRate.toStringAsFixed(0);
      _locationController.text = card.location ?? '';
      _bioController.text = card.bio ?? '';
      _category = card.category;
    });
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _submitting = true);

    try {
      final repo = context.read<ProviderRepository>();
      if (_isEditing) {
        await repo.updateServiceCard(
          serviceId: _editingServiceId!,
          workerUserId: user.id,
          providerName: user.name,
          title: _titleController.text.trim(),
          category: _category,
          coverage: _coverageController.text.trim(),
          hourlyRate: double.parse(_hourlyRateController.text.trim()),
          thumbnailUrl: null,
          galleryImageUrls: const [],
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
        );
      } else {
        await repo.createServiceCard(
          workerUserId: user.id,
          providerName: user.name,
          title: _titleController.text.trim(),
          category: _category,
          coverage: _coverageController.text.trim(),
          hourlyRate: double.parse(_hourlyRateController.text.trim()),
          thumbnailUrl: null,
          galleryImageUrls: const [],
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
        );
      }

      _clearForm();
      await _loadCards();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Service card updated successfully.'
              : 'Service card posted successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Service Cards'),
        backgroundColor: AppTheme.secondaryTeal,
      ),
      backgroundColor: const Color(0xFFF4F8F7),
      body: RefreshIndicator(
        onRefresh: _loadCards,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                _isEditing ? 'Edit your service professionally' : 'Launch a premium service card',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? 'Edit Job Card' : 'Create New Job Card',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Service Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Service title is required'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.serviceCategories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v ?? _category),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _coverageController,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Coverage Details',
                        hintText: 'What locations/tasks are covered',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Coverage details are required'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _hourlyRateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Hourly Rate (LKR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Hourly rate is required';
                        final value = double.tryParse(v.trim());
                        if (value == null || value <= 0) return 'Enter a valid rate';
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _bioController,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional Notes (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submitting ? null : _saveCard,
                            child: _submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(_isEditing ? 'Update Service Card' : 'Post Service Card'),
                          ),
                        ),
                        if (_isEditing) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _submitting ? null : () => setState(_clearForm),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Posted Cards',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_cards.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('No service cards posted yet.'),
              )
            else
              ..._cards.map(
                (card) => Card(
                  margin: const EdgeInsets.only(top: 10),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: card.imageUrl != null
                        ? CircleAvatar(
                            backgroundImage: NetworkImage(card.imageUrl!),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.handyman_outlined),
                          ),
                    title: Text(card.name),
                    subtitle: Text(
                      '${card.category} • LKR ${card.hourlyRate.toStringAsFixed(0)}/hr\n${card.coverage ?? ''}',
                    ),
                    trailing: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6FFFA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Color(0xFF0F766E)),
                        onPressed: () => _startEdit(card),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

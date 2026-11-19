import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/specialty_model.dart';
import '../services/admin_specialty_service.dart';

enum SpecialtyFilter { all, active, inactive }

class SpecialtyManagementScreen extends StatefulWidget {
  const SpecialtyManagementScreen({super.key});

  @override
  State<SpecialtyManagementScreen> createState() =>
      _SpecialtyManagementScreenState();
}

class _SpecialtyManagementScreenState extends State<SpecialtyManagementScreen> {
  List<SpecialtyModel> _specialties = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  SpecialtyFilter _filter = SpecialtyFilter.all;

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final specialties = await AdminSpecialtyService.getAllSpecialties();

      if (!mounted) return;

      setState(() {
        _specialties = specialties;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  List<SpecialtyModel> get _filteredSpecialties {
    return _specialties.where((specialty) {
      final matchesSearch = specialty.name.toLowerCase().contains(
        _searchQuery.trim().toLowerCase(),
      );

      final matchesFilter = switch (_filter) {
        SpecialtyFilter.all => true,
        SpecialtyFilter.active => specialty.isActive,
        SpecialtyFilter.inactive => !specialty.isActive,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _activeCount => _specialties.where((item) => item.isActive).length;

  int get _inactiveCount => _specialties.where((item) => !item.isActive).length;

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Colors.red.shade700
            : const Color(0xFF238653),
      ),
    );
  }

  Future<void> _showSpecialtyDialog({SpecialtyModel? specialty}) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _SpecialtyNameDialog(
        initialName: specialty?.name ?? '',
        isEditing: specialty != null,
      ),
    );

    if (name == null || !mounted) return;

    try {
      if (specialty != null) {
        await AdminSpecialtyService.updateSpecialty(
          specialtyId: specialty.id,
          name: name,
        );

        if (!mounted) return;
        _showMessage('Specialty updated successfully');
      } else {
        await AdminSpecialtyService.createSpecialty(name);

        if (!mounted) return;
        _showMessage('Specialty added successfully');
      }

      await _loadSpecialties();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Operation failed: $error', isError: true);
    }
  }

  Future<void> _toggleStatus(SpecialtyModel specialty) async {
    final newStatus = !specialty.isActive;
    final action = newStatus ? 'activate' : 'deactivate';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final actionColor = newStatus
            ? const Color(0xFF16865B)
            : const Color(0xFFE07842);

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF173B70).withValues(alpha: 0.12),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 58,
                  width: 58,
                  decoration: BoxDecoration(
                    color: actionColor.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    newStatus
                        ? Icons.check_circle_outline_rounded
                        : Icons.visibility_off_outlined,
                    color: actionColor,
                    size: 29,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  newStatus ? 'Activate specialty?' : 'Deactivate specialty?',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),

                const SizedBox(height: 9),

                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFF718096),
                    ),
                    children: [
                      TextSpan(
                        text: specialty.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF344563),
                        ),
                      ),
                      TextSpan(
                        text: newStatus
                            ? ' will become available for doctor registration.'
                            : ' will no longer be available for new doctor registrations.',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF52647D),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFFE0E7F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: actionColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Text(
                          newStatus ? 'Activate' : 'Deactivate',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await AdminSpecialtyService.updateSpecialtyStatus(
        specialtyId: specialty.id,
        isActive: newStatus,
      );

      if (!mounted) return;

      _showMessage(
        '${specialty.name} ${newStatus ? 'activated' : 'deactivated'}',
      );

      await _loadSpecialties();
    } catch (error) {
      if (!mounted) return;

      _showMessage('Status update failed: $error', isError: true);
    }
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1265E8), Color(0xFF438CF5), Color(0xFF76A8F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ADMIN MANAGEMENT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Medical specialties',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Organize and manage the specialties available on DocNoc.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.category_outlined, color: Colors.white, size: 48),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required Color color,
    required Color background,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label, SpecialtyFilter filter) {
    final selected = _filter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1769E8) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? const Color(0xFF1769E8)
                  : const Color(0xFFE5EAF2),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialtyCard(SpecialtyModel specialty) {
    final active = specialty.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE6ECF5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF183A70).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: active ? const Color(0xFFEAF2FF) : const Color(0xFFF0F1F4),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.medical_services_outlined,
              color: active ? const Color(0xFF1769E8) : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  specialty.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFFE4F5EB)
                        : const Color(0xFFF0F1F4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    active ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: active
                          ? const Color(0xFF238653)
                          : Colors.grey.shade700,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Specialty actions',
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
              size: 23,
            ),
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 10,
            shadowColor: const Color(0xFF173B70).withValues(alpha: 0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE8EDF5), width: 0.8),
            ),
            menuPadding: const EdgeInsets.symmetric(vertical: 6),
            constraints: const BoxConstraints(minWidth: 175, maxWidth: 195),
            onSelected: (value) {
              if (value == 'edit') {
                _showSpecialtyDialog(specialty: specialty);
              } else if (value == 'toggle') {
                _toggleStatus(specialty);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'edit',
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: const [
                    Icon(
                      Icons.edit_outlined,
                      size: 19,
                      color: Color(0xFF1769E8),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Edit name',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF26364D),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'toggle',
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      active
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: active
                          ? const Color(0xFFD45B55)
                          : const Color(0xFF238653),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      active ? 'Deactivate' : 'Activate',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active
                            ? const Color(0xFFD45B55)
                            : const Color(0xFF238653),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          const Icon(
            Icons.category_outlined,
            size: 55,
            color: Color(0xFF9AAAC0),
          ),
          const SizedBox(height: 15),
          const Text(
            'No specialties found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredSpecialties;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Specialty Management',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadSpecialties,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSpecialtyDialog(),
        backgroundColor: const Color(0xFF1769E8),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add specialty',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    color: Colors.redAccent,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Unable to load specialties'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadSpecialties,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadSpecialties,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _buildStatCard(
                        label: 'Total',
                        count: _specialties.length,
                        color: const Color(0xFF1769E8),
                        background: const Color(0xFFEAF2FF),
                        icon: Icons.category_outlined,
                      ),
                      const SizedBox(width: 10),
                      _buildStatCard(
                        label: 'Active',
                        count: _activeCount,
                        color: const Color(0xFF238653),
                        background: const Color(0xFFE4F5EB),
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(width: 10),
                      _buildStatCard(
                        label: 'Inactive',
                        count: _inactiveCount,
                        color: const Color(0xFF7B8190),
                        background: const Color(0xFFF0F1F4),
                        icon: Icons.pause_circle_outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'All specialties',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search specialties...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Color(0xFFE5EAF2)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Color(0xFFE5EAF2)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      _buildFilterButton('All', SpecialtyFilter.all),
                      const SizedBox(width: 8),
                      _buildFilterButton('Active', SpecialtyFilter.active),
                      const SizedBox(width: 8),
                      _buildFilterButton('Inactive', SpecialtyFilter.inactive),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (filtered.isEmpty)
                    _buildEmptyState(
                      _specialties.isEmpty
                          ? 'Add your first medical specialty.'
                          : 'Try another search or filter.',
                    )
                  else ...[
                    Text(
                      '${filtered.length} specialty/specialties',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...filtered.map(_buildSpecialtyCard),
                  ],
                ],
              ),
            ),
    );
  }
}

class _SpecialtyNameDialog extends StatefulWidget {
  final String initialName;
  final bool isEditing;

  const _SpecialtyNameDialog({
    required this.initialName,
    required this.isEditing,
  });

  @override
  State<_SpecialtyNameDialog> createState() => _SpecialtyNameDialogState();
}

class _SpecialtyNameDialogState extends State<_SpecialtyNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();

    if (value.isEmpty) return;

    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF173B70).withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1769E8), Color(0xFF438CF5)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.medical_services_outlined,
                color: Colors.white,
                size: 29,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              widget.isEditing ? 'Edit Specialty' : 'Add Specialty',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: Color(0xFF172B4D),
              ),
            ),

            const SizedBox(height: 7),

            Text(
              widget.isEditing
                  ? 'Update the medical specialty details.'
                  : 'Create a specialty for doctor registration.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF718096),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Specialty name',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF344563),
              ),
            ),

            const SizedBox(height: 9),

            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'e.g. Cardiology',
                prefixIcon: const Icon(
                  Icons.local_hospital_outlined,
                  color: Color(0xFF1769E8),
                ),
                filled: true,
                fillColor: const Color(0xFFF5F8FE),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 17,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFFE2EAF5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFF1769E8),
                    width: 1.6,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1769E8),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      widget.isEditing ? 'Save Changes' : 'Add Specialty',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

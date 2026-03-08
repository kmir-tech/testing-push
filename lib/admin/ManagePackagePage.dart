import 'package:event_hall/Json models/package.dart';
import 'package:event_hall/services/DatabaseService.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ManagePackagePage extends StatefulWidget {
  const ManagePackagePage({super.key});
  
  @override
  _ManagePackagePageState createState() => _ManagePackagePageState();
}

class _ManagePackagePageState extends State<ManagePackagePage> {
  final DatabaseService _db = DatabaseService();
  List<Package> _packages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() => _isLoading = true);
    final pkgs = await _db.getPackages();
    setState(() {
      _packages = pkgs;
      _isLoading = false;
    });
  }

  Future<void> _showAddEditDialog({Package? pkg}) async {
    final isEdit = pkg != null;
    final nameCtrl = TextEditingController(text: pkg?.name ?? '');
    final priceCtrl = TextEditingController(
        text: pkg != null ? pkg.price.toStringAsFixed(2) : '');
    final descCtrl = TextEditingController(text: pkg?.description ?? '');
    final imageCtrl = TextEditingController(text: pkg?.image ?? '');
    final peopleCtrl = TextEditingController(
      text: pkg?.details != null && pkg!.details!['people'] != null
        ? pkg.details!['people'].toString()
        : '');
    final eventTypesCtrl = TextEditingController(
      text: pkg?.details != null && pkg!.details!['eventType'] != null
        ? (pkg.details!['eventType'] as List).join(', ')
        : '');
    final additionalCtrl = TextEditingController(
      text: pkg?.details != null && pkg!.details!['additional'] != null
        ? (pkg.details!['additional'] as List).join(', ')
        : '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      isEdit ? Icons.edit : Icons.add_box_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEdit ? 'Edit Package' : 'Add Package',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: AppColors.border, height: 1),
              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: nameCtrl,
                        labelText: 'Package Name',
                        prefixIcon: Icons.inventory_2_outlined,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: priceCtrl,
                        labelText: 'Price (RM)',
                        prefixIcon: Icons.attach_money,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: descCtrl,
                        labelText: 'Description',
                        prefixIcon: Icons.description_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: imageCtrl,
                        labelText: 'Image path (asset or URL)',
                        prefixIcon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 24),
                      SectionHeader(title: 'Package Details', icon: Icons.settings_outlined),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: peopleCtrl,
                        labelText: 'Maximum Capacity',
                        prefixIcon: Icons.groups_outlined,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: eventTypesCtrl,
                        labelText: 'Event Types (comma separated)',
                        prefixIcon: Icons.event_outlined,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: additionalCtrl,
                        labelText: 'Included Items (comma separated)',
                        prefixIcon: Icons.check_circle_outline,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Cancel',
                        isOutlined: true,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppButton(
                        text: isEdit ? 'Save' : 'Add',
                        onPressed: () async {
                          final name = nameCtrl.text.trim();
                          final price = double.tryParse(priceCtrl.text) ?? 0.0;
                          final desc = descCtrl.text.trim();
                          final image = imageCtrl.text.trim().isNotEmpty ? imageCtrl.text.trim() : null;
                          final people = int.tryParse(peopleCtrl.text.trim());
                          final eventTypes = eventTypesCtrl.text.trim().isNotEmpty
                              ? eventTypesCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
                              : <String>[];
                          final additional = additionalCtrl.text.trim().isNotEmpty
                              ? additionalCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
                              : <String>[];

                          if (name.isEmpty) return;

                          // NFR10: Confirmation before modifying package
                          if (isEdit) {
                            final confirmEdit = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Confirm Changes'),
                                content: Text('Are you sure you want to update "$name"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Save'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmEdit != true) return;
                          }

                          final details = {
                            'people': people ?? 0,
                            'eventType': eventTypes,
                            'additional': additional,
                          };

                          if (isEdit) {
                            final updated = Package(
                              packageid: pkg.packageid,
                              name: name,
                              price: price,
                              description: desc,
                              image: image,
                              details: details,
                            );
                            await _db.updatePackage(updated);
                          } else {
                            final newPkg = Package(
                              name: name,
                              price: price,
                              description: desc,
                              image: image,
                              details: details,
                            );
                            await _db.createPackage(newPkg);
                          }

                          await _loadPackages();
                          if (context.mounted) Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(Package pkg) async {
    // NFR10: Confirmation before deleting package
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            const Text('Delete Package'),
          ],
        ),
        content: Text('Are you sure you want to delete "${pkg.name}"?\n\nThis action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _db.deletePackage(pkg.packageid!);
      await _loadPackages();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Packages'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _packages.isEmpty
              ? Center(
                  child: EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No Packages Yet',
                    subtitle: 'Add your first hall package to get started',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _packages.length,
                  itemBuilder: (context, i) {
                    final p = _packages[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with gradient
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.inventory_2, color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'RM ${p.price.toStringAsFixed(2)}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Details
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (p.description != null && p.description!.isNotEmpty)
                                  Text(
                                    p.description!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                if (p.details != null && p.details!['people'] != null) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.groups_outlined, size: 16, color: AppColors.textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Capacity: ${p.details!['people']} people',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 12),
                                // Actions
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _showAddEditDialog(pkg: p),
                                      icon: Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                                      label: Text('Edit', style: TextStyle(color: AppColors.primary)),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton.icon(
                                      onPressed: () => _confirmDelete(p),
                                      icon: Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                      label: Text('Delete', style: TextStyle(color: AppColors.error)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Package'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}

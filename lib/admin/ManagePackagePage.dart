import 'package:event_hall/Json models/package.dart';
import 'package:event_hall/services/DatabaseService.dart';
import 'package:flutter/material.dart';

class ManagePackagePage extends StatefulWidget {
  @override
  _ManagePackagePageState createState() => _ManagePackagePageState();
}

class _ManagePackagePageState extends State<ManagePackagePage> {
  final DatabaseService _db = DatabaseService();
  List<Package> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    final pkgs = await _db.getPackages();
    setState(() {
      _packages = pkgs;
    });
  }

  Future<void> _showAddEditDialog({Package? pkg}) async {
    final isEdit = pkg != null;
    final nameCtrl = TextEditingController(text: pkg?.name ?? '');
    final priceCtrl = TextEditingController(
        text: pkg != null ? pkg.price.toStringAsFixed(2) : '');
    final descCtrl = TextEditingController(text: pkg?.description ?? '');
    final imageCtrl = TextEditingController(text: pkg?.image ?? '');
    // details fields: people, event types (comma-separated), additional (comma-separated)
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

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Edit Package' : 'Add Package'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Price'),
                ),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(labelText: 'Description'),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: imageCtrl,
                  decoration: InputDecoration(labelText: 'Image path (asset or url)'),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: peopleCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Number of People'),
                ),
                TextField(
                  controller: eventTypesCtrl,
                  decoration: InputDecoration(labelText: 'Event types (comma separated)'),
                ),
                TextField(
                  controller: additionalCtrl,
                  decoration: InputDecoration(labelText: 'Additional items (comma separated)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text('Cancel')),
            ElevatedButton(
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
                Navigator.pop(context);
              },
              child: Text(isEdit ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(Package pkg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Package'),
        content: Text('Delete "${pkg.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text('Delete')),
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
      appBar: AppBar(
        title: Text('Manage Packages'),
        backgroundColor: Color.fromARGB(255, 187, 110, 242),
      ),
      body: _packages.isEmpty
          ? Center(child: Text('No packages yet.'))
          : ListView.builder(
              itemCount: _packages.length,
              itemBuilder: (context, i) {
                final p = _packages[i];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: Text('RM ${p.price.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () => _showAddEditDialog(pkg: p),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () => _confirmDelete(p),
                        ),
                      ],
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(p.name),
                        content: Text(p.description ?? 'No description'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: Icon(Icons.add),
        backgroundColor: Color.fromARGB(255, 187, 110, 242),
      ),
    );
  }
}

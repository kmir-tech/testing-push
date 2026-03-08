import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/Databaseservice.dart';
import '../sqlite/sqlite.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  final DatabaseService db = DatabaseService();
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];
  bool isLoading = true;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    setState(() => isLoading = true);
    final result = await db.getUsersWithBookings();

    final uniqueUsers = <int, Map<String, dynamic>>{};
    for (var row in result) {
      if (row['role'] != 'admin') {
        uniqueUsers[row['userid']] = {
          'userid': row['userid'],
          'email': row['email'],
          'username': row['username'] ?? '',
          'role': row['role'],
          'name': row['name'] ?? "",
        };
      }
    }

    setState(() {
      users = uniqueUsers.values.toList();
      filteredUsers = users;
      isLoading = false;
    });
  }

  void searchUsers(String query) {
    query = query.toLowerCase();

    setState(() {
      filteredUsers = users.where((user) {
        final email = user['email'].toString().toLowerCase();
        final name = user['name'].toString().toLowerCase();
        final username = user['username'].toString().toLowerCase();
        return email.contains(query) || name.contains(query) || username.contains(query);
      }).toList();
    });
  }

  // Edit user dialog
  void editUser(Map<String, dynamic> user) async {
    final usernameCtrl = TextEditingController(text: user['username'] ?? '');
    final emailCtrl = TextEditingController(text: user['email'] ?? '');

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.edit, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Edit User',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Username field
                AppTextField(
                  controller: usernameCtrl,
                  labelText: 'Username',
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: 16),
                
                // Email field
                AppTextField(
                  controller: emailCtrl,
                  labelText: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Cancel',
                        isOutlined: true,
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppButton(
                        text: 'Save',
                        onPressed: () async {
                          final newUsername = usernameCtrl.text.trim();
                          final newEmail = emailCtrl.text.trim();
                          
                          if (newEmail.isEmpty || !newEmail.contains('@')) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Please enter a valid email'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          
                          await dbHelper.updateUser(
                            userid: user['userid'],
                            username: newUsername,
                            email: newEmail,
                          );
                          
                          Navigator.pop(context, true);
                        },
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

    if (result == true) {
      loadUsers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('User updated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  // NFR6: Confirmation dialog before deleting user
  void deleteUser(int userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            const Text("Delete User"),
          ],
        ),
        content: const Text(
          "Are you sure you want to delete this user?\n\nAll their bookings will also be permanently deleted.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await db.deleteUser(userId);
      loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Manage Users"),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Search Bar
              AppTextField(
                controller: searchController,
                labelText: "Search by email, username or name...",
                prefixIcon: Icons.search,
                onChanged: searchUsers,
              ),

              const SizedBox(height: 20),

              // Users List
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredUsers.isEmpty
                        ? Center(
                            child: EmptyState(
                              icon: Icons.people_outline,
                              title: 'No Users Found',
                              subtitle: searchController.text.isNotEmpty 
                                  ? 'Try a different search term'
                                  : 'No registered users yet',
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredUsers.length,
                            itemBuilder: (context, index) {
                              final user = filteredUsers[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.shadow,
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        (user['username']?.toString().isNotEmpty == true 
                                            ? user['username'][0] 
                                            : user['email'][0]).toUpperCase(),
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    user['username']?.toString().isNotEmpty == true 
                                        ? user['username'] 
                                        : user['email'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (user['username']?.toString().isNotEmpty == true)
                                        Text(
                                          user['email'],
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      if (user['name'] != "")
                                        Text(
                                          "Booking name: ${user['name']}",
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.textHint,
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: AppColors.primary,
                                        ),
                                        onPressed: () => editUser(user),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: AppColors.error,
                                        ),
                                        onPressed: () => deleteUser(user['userid']),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

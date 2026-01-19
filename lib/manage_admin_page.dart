import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/admin_model.dart';
import 'providers/admin_provider.dart'; 

class ManageAdminsPage extends StatefulWidget {
  const ManageAdminsPage({super.key});

  @override
  State<ManageAdminsPage> createState() => _ManageAdminsPageState();
}

class _ManageAdminsPageState extends State<ManageAdminsPage> {
  final Color _adminColor = const Color(0xFF5E35B1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchAdmins();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Manage Admins",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.admins.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.admins.length,
            itemBuilder: (context, index) {
              return _buildAdminCard(provider.admins[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAdminForm(context),
        backgroundColor: _adminColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Admin", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildAdminCard(AdminUser admin) {
    return Dismissible(
      key: Key(admin.id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(16)),
        child: const Row(children: [Icon(Icons.edit, color: Colors.white, size: 30), SizedBox(width: 8), Text("Update", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(16)),
        child: const Row(mainAxisAlignment: MainAxisAlignment.end, children: [Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), SizedBox(width: 8), Icon(Icons.delete_outline, color: Colors.white, size: 30)]),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _showAdminForm(context, admin: admin);
          return false;
        } else {
          return await _confirmDelete(admin);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: _adminColor.withOpacity(0.1),
              backgroundImage: admin.pfpUrl != null ? NetworkImage(admin.pfpUrl!) : null,
              child: admin.pfpUrl == null ? Text(admin.name.isNotEmpty ? admin.name[0] : "A", style: TextStyle(color: _adminColor, fontWeight: FontWeight.bold, fontSize: 20)) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(admin.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade300)),
                      child: Text(admin.id, style: TextStyle(color: Colors.grey[700], fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Text(admin.role, style: TextStyle(color: _adminColor, fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 4),
                  Text("${admin.designation} • ${admin.email}", style: TextStyle(color: Colors.grey[500], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            IconButton(onPressed: () => _showAdminForm(context, admin: admin), icon: const Icon(Icons.edit_outlined, color: Colors.blue), tooltip: "Edit"),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.security_outlined, size: 80, color: Colors.grey[300]), const SizedBox(height: 10), Text("No admins found", style: TextStyle(color: Colors.grey[500], fontSize: 16))]));
  }

  // --- Logic: Add/Edit Admin Form ---

  void _showAdminForm(BuildContext context, {AdminUser? admin}) {
    final isEditing = admin != null;
    final formKey = GlobalKey<FormState>();
    
    final nameController = TextEditingController(text: isEditing ? admin.name : "");
    final idController = TextEditingController(text: isEditing ? admin.id : "Auto-generated");
    final designationController = TextEditingController(text: isEditing ? admin.designation : "");
    final emailController = TextEditingController(text: isEditing ? admin.email : "");
    
    // --- NEW: Password Controllers ---
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    
    String selectedRole = isEditing ? admin.role : "Moderator";
    final List<String> roles = ["Super Admin", "Moderator"];
    bool isPasswordVisible = false; // For toggling eye icon

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isEditing ? "Edit Admin" : "Add New Admin", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      
                      // ID (Read-only)
                      TextFormField(
                        controller: idController, readOnly: true, enabled: false,
                        decoration: InputDecoration(labelText: "Admin ID", fillColor: Colors.grey[100], filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                      const SizedBox(height: 16),

                      // Name
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: "Full Name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                      const SizedBox(height: 16),
                      
                      // Designation
                      TextFormField(
                        controller: designationController,
                        decoration: InputDecoration(labelText: "Designation", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                      const SizedBox(height: 16),

                      // Email (Read Only if Editing)
                      TextFormField(
                        controller: emailController,
                        // --- UPDATED: Disable email editing to prevent sync issues ---
                        readOnly: isEditing, 
                        enabled: !isEditing, 
                        decoration: InputDecoration(
                          labelText: "Email Address", 
                          // Visual cue that it's disabled during edit
                          fillColor: isEditing ? Colors.grey[100] : null,
                          filled: isEditing,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.isEmpty ? "Required" : null,
                      ),
                      const SizedBox(height: 16),

                      // Role
                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: InputDecoration(labelText: "Role", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        items: roles.map((role) => DropdownMenuItem(value: role, child: Text(role))).toList(),
                        onChanged: (val) => setModalState(() => selectedRole = val!),
                      ),
                      
                      // --- PASSWORD FIELDS (Only Show When Adding New Admin) ---
                      if (!isEditing) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),
                        const Text("Security", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: passwordController,
                          obscureText: !isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: "Password",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            suffixIcon: IconButton(
                              icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                              onPressed: () => setModalState(() => isPasswordVisible = !isPasswordVisible),
                            ),
                          ),
                          validator: (v) {
                            if (isEditing) return null; // No validation needed on edit
                            if (v == null || v.isEmpty) return "Password required";
                            if (v.length < 6) return "Min 6 characters";
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: confirmPasswordController,
                          obscureText: !isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: "Confirm Password",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (v) {
                            if (isEditing) return null;
                            if (v != passwordController.text) return "Passwords do not match";
                            return null;
                          },
                        ),
                      ],

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: _adminColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final provider = Provider.of<AdminProvider>(context, listen: false);
                              try {
                                if (isEditing) {
                                  // Update logic (No Password/Email change)
                                  final updatedAdmin = AdminUser(
                                    id: admin!.id, 
                                    name: nameController.text,
                                    designation: designationController.text,
                                    email: emailController.text,
                                    role: selectedRole,
                                    pfpUrl: admin.pfpUrl, 
                                  );
                                  await provider.updateAdmin(updatedAdmin);
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Admin updated successfully")));
                                  }
                                } else {
                                  // Create logic (With Password)
                                  final newAdmin = AdminUser(
                                    id: '', 
                                    name: nameController.text,
                                    designation: designationController.text,
                                    email: emailController.text,
                                    role: selectedRole,
                                    pfpUrl: null, 
                                  );
                                  
                                  await provider.addAdmin(newAdmin, passwordController.text);
                                  
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    // Success Dialog
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (ctx) => AlertDialog(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        title: const Row(children: [Icon(Icons.check_circle, color: Colors.green), SizedBox(width: 10), Text("Account Created")]),
                                        content: Text("Admin account for ${emailController.text} created successfully.\n\nThey can now login with their email and password.", style: const TextStyle(fontSize: 16)),
                                        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))],
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
                                }
                              }
                            }
                          },
                          child: Text(isEditing ? "UPDATE ADMIN" : "CREATE ADMIN", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmDelete(AdminUser admin) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Remove Admin?"),
        content: Text("Are you sure you want to remove ${admin.name}? They will lose access immediately."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Remove", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (shouldDelete == true) {
      if (mounted) {
        await Provider.of<AdminProvider>(context, listen: false).deleteAdmin(admin.id);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Admin removed")));
      }
      return true;
    }
    return false;
  }
}
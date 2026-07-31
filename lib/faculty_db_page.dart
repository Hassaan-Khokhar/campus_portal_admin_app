import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/faculty_model.dart';
import 'providers/admin_faculty_provider.dart';

class FacultyDBPage extends StatefulWidget {
  const FacultyDBPage({super.key});

  @override
  State<FacultyDBPage> createState() => _FacultyDBPageState();
}

class _FacultyDBPageState extends State<FacultyDBPage> {
  // Admin Theme
  final Color _adminColor = const Color(0xFF5E35B1);

  // State for filtering
  String _searchQuery = "";
  String _selectedDept = "All";

  final List<String> _departments = [
    'All',
    'Computer Science',
    'Civil Engineering',
    'Mechanical Engineering',
    'Electrical Engineering',
    'Management Sciences',
    'Humanities',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminFacultyProvider>(context, listen: false).fetchFaculty();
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
          "Faculty Database",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1, color: Color(0xFF5E35B1)),
            onPressed: () {
              _showEditDialog();
            },
          ),
        ],
      ),
      body: Consumer<AdminFacultyProvider>(builder: (context, provider, child) {
        final filteredFaculty = provider.facultyList.where((faculty) {
          final matchesSearch = faculty.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              faculty.id.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesDept = _selectedDept == 'All' || faculty.dept == _selectedDept;
          return matchesSearch && matchesDept;
        }).toList();

        return Column(
          children: [
            // --- 1. Search & Filter Section ---
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: "Search by Name or ID...",
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Department Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _departments.map((dept) {
                        final isSelected = _selectedDept == dept;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(dept),
                            selected: isSelected,
                            selectedColor: _adminColor.withOpacity(0.1),
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected ? _adminColor : Colors.grey[600],
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected ? _adminColor : Colors.grey.shade300,
                              ),
                            ),
                            onSelected: (selected) {
                              setState(() => _selectedDept = dept);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. Faculty List ---
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredFaculty.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredFaculty.length,
                          itemBuilder: (context, index) {
                            return _buildFacultyCard(filteredFaculty[index], provider);
                          },
                        ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildFacultyCard(FacultyMember faculty, AdminFacultyProvider provider) {
    // Wrap with Dismissible for Swipe Actions
    return Dismissible(
      key: Key(faculty.id),
      // Swipe Right (Start to End) -> Update (Blue/Green)
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.edit, color: Colors.white, size: 30),
            SizedBox(width: 8),
            Text("Update", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      // Swipe Left (End to Start) -> Delete (Red)
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            SizedBox(width: 8),
            Icon(Icons.delete_outline, color: Colors.white, size: 30),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe Right: Open Edit Bottom Sheet
          _showEditDialog(faculty: faculty);
          return false; // Don't dismiss the card
        } else {
          // Swipe Left: Confirm Delete
          return await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Delete Faculty?"),
              content: Text("Are you sure you want to remove ${faculty.name}?"),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text("Delete", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        }
      },
      onDismissed: (direction) {
        provider.deleteFaculty(faculty.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Faculty member removed")),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Profile Image
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.grey[200],
              backgroundImage: faculty.pfpUrl != null && faculty.pfpUrl!.startsWith('http')
                  ? NetworkImage(faculty.pfpUrl!) as ImageProvider
                  : const AssetImage("assets/images/placeholder_profile.png"),
              onBackgroundImageError: (_, __) {},
              child: faculty.pfpUrl != null && faculty.pfpUrl!.startsWith('http') ? null : const Icon(Icons.person, color: Colors.grey),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faculty.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${faculty.designation} • ${faculty.id}",
                    style: TextStyle(
                      fontSize: 12,
                      color: _adminColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    faculty.dept,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Actions (Clickable buttons for those who don't swipe)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _showEditDialog(faculty: faculty),
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                  tooltip: "Edit Info",
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: () => _confirmDelete(faculty, provider),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: "Delete",
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "No faculty members found",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  // --- Logic: Add/Edit Faculty Form (Updated to BottomSheet) ---

  void _showEditDialog({FacultyMember? faculty}) {
    final bool isEditing = faculty != null;
    final originalId = isEditing ? faculty.id : "";

    final nameController = TextEditingController(text: isEditing ? faculty.name : "");
    final idController = TextEditingController(text: isEditing ? faculty.id : "");
    final desigController = TextEditingController(text: isEditing ? faculty.designation : "");
    final emailController = TextEditingController(text: isEditing ? faculty.email : "");
    
    String selectedDept = isEditing ? faculty.dept : _departments[1]; // Default to CS if add

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? "Edit Faculty Info" : "Add New Faculty",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: idController,
                      decoration: InputDecoration(
                        labelText: "Faculty ID",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: desigController,
                      decoration: InputDecoration(
                        labelText: "Designation",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email Address",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    
                    DropdownButtonFormField<String>(
                      value: _departments.contains(selectedDept) ? selectedDept : _departments[1],
                      decoration: InputDecoration(
                        labelText: "Department",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _departments.where((d) => d != 'All').map((d) {
                        return DropdownMenuItem(value: d, child: Text(d));
                      }).toList(),
                      onChanged: (val) => setModalState(() => selectedDept = val!),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final provider = Provider.of<AdminFacultyProvider>(context, listen: false);
                          
                          if (isEditing) {
                            await provider.updateFaculty(
                              FacultyMember(
                                authId: faculty!.authId,
                                id: idController.text,
                                name: nameController.text,
                                designation: desigController.text,
                                dept: selectedDept,
                                email: emailController.text,
                                pfpUrl: faculty!.pfpUrl,
                                idCardUrl: faculty.idCardUrl,
                              ),
                              originalId,
                            );
                          } else {
                            await provider.addFaculty(
                              FacultyMember(
                                id: idController.text,
                                name: nameController.text,
                                designation: desigController.text,
                                dept: selectedDept,
                                email: emailController.text,
                                idCardUrl: "assets/images/placeholder_profile.png",
                              )
                            );
                          }
                          
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(isEditing ? "Info Updated" : "Faculty Added")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _adminColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(isEditing ? "UPDATE" : "SAVE", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(FacultyMember faculty, AdminFacultyProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Faculty?"),
        content: Text("Are you sure you want to remove ${faculty.name}? This will delete their profile, ID card, and timetable."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.deleteFaculty(faculty.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Faculty member removed")),
              );
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

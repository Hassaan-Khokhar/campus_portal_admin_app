import 'package:flutter/material.dart';

import 'models/faculty_model.dart';

class FacultyDBPage extends StatefulWidget {
  const FacultyDBPage({super.key});

  @override
  State<FacultyDBPage> createState() => _FacultyDBPageState();
}

class _FacultyDBPageState extends State<FacultyDBPage> {
  // Admin Theme
  final Color _adminColor = const Color(0xFF5E35B1);

  // Mock Data
  final List<FacultyMember> _allFaculty = [
    FacultyMember(
        id: "FAC-001",
        name: "Dr. Sarah Ahmed",
        designation: "Associate Professor",
        dept: "Computer Science",
        email: "sarah.ahmed@uni.edu",
        image: "assets/images/faculty_1.png"),
    FacultyMember(
        id: "FAC-002",
        name: "Mr. Bilal Khan",
        designation: "Lecturer",
        dept: "Computer Science",
        email: "bilal.k@uni.edu",
        image: "assets/images/faculty_2.png"),
    FacultyMember(
        id: "FAC-003",
        name: "Engr. Ayesha Ali",
        designation: "Assistant Professor",
        dept: "Electrical Engg",
        email: "ayesha.ali@uni.edu",
        image: "assets/images/faculty_3.png"),
    FacultyMember(
        id: "FAC-004",
        name: "Dr. John Doe",
        designation: "Head of Department",
        dept: "Mechanical Engg",
        email: "j.doe@uni.edu",
        image: "assets/images/faculty_4.png"),
    FacultyMember(
        id: "FAC-005",
        name: "Ms. Fatima Noor",
        designation: "Lecturer",
        dept: "Management Sciences",
        email: "fatima.noor@uni.edu",
        image: "assets/images/faculty_5.png"),
  ];

  // State for filtering
  List<FacultyMember> _filteredFaculty = [];
  String _searchQuery = "";
  String _selectedDept = "All";

  final List<String> _departments = [
    'All',
    'Computer Science',
    'Civil Engineering',
    'Mechanical Engg',
    'Electrical Engg',
    'Management Sciences',
    'Humanities',
  ];

  @override
  void initState() {
    super.initState();
    _filteredFaculty = _allFaculty;
  }

  void _filterList() {
    setState(() {
      _filteredFaculty = _allFaculty.where((faculty) {
        final matchesSearch = faculty.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            faculty.id.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesDept = _selectedDept == 'All' || faculty.dept == _selectedDept;
        return matchesSearch && matchesDept;
      }).toList();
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
      body: Column(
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
                    _searchQuery = value;
                    _filterList();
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
                            _filterList();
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
            child: _filteredFaculty.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredFaculty.length,
                    itemBuilder: (context, index) {
                      return _buildFacultyCard(_filteredFaculty[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacultyCard(FacultyMember faculty) {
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
        // Only reached for Delete action because Update returns false in confirmDismiss
        setState(() {
          _allFaculty.removeWhere((f) => f.id == faculty.id);
          _filterList();
        });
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
              backgroundImage: AssetImage(faculty.image),
              onBackgroundImageError: (_, __) {},
              child: const Icon(Icons.person, color: Colors.grey),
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
                  onPressed: () => _confirmDelete(faculty),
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
    final nameController = TextEditingController(text: isEditing ? faculty.name : "");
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
                        onPressed: () {
                          setState(() {
                            if (isEditing) {
                              // Update Logic
                              final index = _allFaculty.indexWhere((f) => f.id == faculty.id);
                              if (index != -1) {
                                _allFaculty[index] = FacultyMember(
                                  id: faculty.id,
                                  name: nameController.text,
                                  designation: desigController.text,
                                  dept: selectedDept,
                                  email: emailController.text,
                                  image: faculty.image,
                                );
                              }
                            } else {
                              // Add Logic (Mock ID generation)
                              _allFaculty.add(FacultyMember(
                                id: "FAC-${DateTime.now().millisecondsSinceEpoch}",
                                name: nameController.text,
                                designation: desigController.text,
                                dept: selectedDept,
                                email: emailController.text,
                                image: "assets/images/placeholder_profile.png",
                              ));
                            }
                            _filterList(); // Refresh filtered view
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isEditing ? "Info Updated" : "Faculty Added")),
                          );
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

  void _confirmDelete(FacultyMember faculty) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Faculty?"),
        content: Text("Are you sure you want to remove ${faculty.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() {
                _allFaculty.removeWhere((f) => f.id == faculty.id);
                _filterList();
              });
              Navigator.pop(ctx);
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

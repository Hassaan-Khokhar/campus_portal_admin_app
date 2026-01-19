import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/student_model.dart';
import 'providers/admin_student_provider.dart';

class StudentDBPage extends StatefulWidget {
  const StudentDBPage({super.key});

  @override
  State<StudentDBPage> createState() => _StudentDBPageState();
}

class _StudentDBPageState extends State<StudentDBPage> {
  // Admin Theme
  final Color _adminColor = const Color(0xFF5E35B1);

  // Local state for filtering
  String _searchQuery = "";
  String _selectedDept = "All";

  final List<String> _departments = [
    'All',
    'Computer Science',
    'Civil Engineering',
    'Mechanical Engineering',
    'Electrical & Computer Engineering',
    'Managment Sciences',
    'Humanities',
  ];

  @override
  void initState() {
    super.initState();
    // Fetch Data on Init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminStudentProvider>(context, listen: false).fetchStudents();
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
          "Student Database",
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
      body: Consumer<AdminStudentProvider>(builder: (context, provider, child) {
        // --- Filter Logic Applied to Provider Data ---
        final filteredStudents = provider.students.where((student) {
          final matchesSearch =
              student.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  student.id.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesDept =
              _selectedDept == 'All' || student.dept == _selectedDept;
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
                      hintText: "Search by Name or Reg ID...",
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 20),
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
                              color:
                                  isSelected ? _adminColor : Colors.grey[600],
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: isSelected
                                    ? _adminColor
                                    : Colors.grey.shade300,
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

            // --- 2. Student List ---
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredStudents.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredStudents.length,
                          itemBuilder: (context, index) {
                            return _buildStudentCard(
                                filteredStudents[index], provider);
                          },
                        ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStudentCard(Student student, AdminStudentProvider provider) {
    return Dismissible(
      key: Key(student.uid ?? student.id), // Use UUID if available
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
            Text("Update",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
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
            Text("Delete",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            SizedBox(width: 8),
            Icon(Icons.delete_outline, color: Colors.white, size: 30),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _showEditDialog(student: student);
          return false;
        } else {
          return await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Delete Student?"),
              content: Text(
                  "Are you sure you want to remove ${student.name}? This will delete their profile and all data."),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text("Cancel")),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child:
                      const Text("Delete", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        }
      },
      onDismissed: (direction) {
        // Backend Delete using ONLY Reg ID
        provider.deleteStudent(student.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Student removed")),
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
              backgroundColor: Colors.blue.shade50,
              // Use Network Image if available, else Asset Placeholder
              backgroundImage: student.image.startsWith('http')
                  ? NetworkImage(student.image) as ImageProvider
                  : AssetImage(student.image),
              onBackgroundImageError: (_, __) {},
              child: student.image.startsWith('http')
                  ? null
                  : const Icon(Icons.school, color: Colors.blue),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.id, // Displays Reg ID
                    style: TextStyle(
                      fontSize: 13,
                      color: _adminColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    student.dept,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    student.email,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            // --- NEW: Edit Button Added Here ---
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditDialog(student: student),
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
          Icon(Icons.school_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(
            "No students found",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _showEditDialog({Student? student}) {
    final bool isEditing = student != null;

    // CAPTURE THE OLD ID HERE
    final String originalRegId = isEditing ? student.id : "";

    final nameController =
        TextEditingController(text: isEditing ? student.name : "");
    final idController =
        TextEditingController(text: isEditing ? student.id : "");
    final emailController =
        TextEditingController(text: isEditing ? student.email : "");

    String selectedDept = isEditing ? student.dept : _departments[1];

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
                      isEditing ? "Edit Student Info" : "Add New Student",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: idController,
                      decoration: InputDecoration(
                        labelText: "Reg ID",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email Address",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _departments.contains(selectedDept)
                          ? selectedDept
                          : _departments[1],
                      decoration: InputDecoration(
                        labelText: "Department",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _departments.where((d) => d != 'All').map((d) {
                        return DropdownMenuItem(value: d, child: Text(d));
                      }).toList(),
                      onChanged: (val) =>
                          setModalState(() => selectedDept = val!),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final provider = Provider.of<AdminStudentProvider>(
                              context,
                              listen: false);

                          if (isEditing) {
                            // PASS THE ORIGINAL ID AS THE SECOND ARGUMENT
                            provider.updateStudent(
                                Student(
                                  uid: student!.uid,
                                  id: idController
                                      .text, // New ID from Text Field
                                  name: nameController.text,
                                  dept: selectedDept,
                                  email: emailController.text,
                                  image: student.image,
                                ),
                                originalRegId // Used to find the correct row
                                );
                          } else {
                            provider.addStudent(Student(
                              id: idController.text,
                              name: nameController.text,
                              dept: selectedDept,
                              email: emailController.text,
                              image: "assets/images/placeholder_profile.png",
                            ));
                          }

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(isEditing
                                    ? "Info Updated"
                                    : "Student Added")),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _adminColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(isEditing ? "UPDATE" : "SAVE",
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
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
}

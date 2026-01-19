import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/admin_faculty_provider.dart'; // Make sure to import your new provider

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _supabase = Supabase.instance.client;
  final Color _adminColor = const Color(0xFF5E35B1);

  // Track removed items to hide them instantly (Optimistic UI)
  final Set<String> _optimisticallyRemoved = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FA),
        elevation: 0,
        centerTitle: true,
        title: const Text("Verification Requests",
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
            onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: 50,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ]),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey[600],
                indicator: BoxDecoration(
                    color: _adminColor,
                    borderRadius: BorderRadius.circular(25)),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: "Student Approvals"),
                  Tab(text: "Faculty Approvals")
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStudentStream(), // Existing Student Stream
                _buildFacultyStream(), // NEW Faculty Stream
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. STUDENT STREAM ---
  Widget _buildStudentStream() {
    final stream = _supabase
        .from('students')
        .stream(primaryKey: ['reg_id']).eq('status', 'pending');
    return _buildGenericStreamList(stream, isStudent: true);
  }

  // --- 2. FACULTY STREAM ---
  Widget _buildFacultyStream() {
    final stream = _supabase
        .from('faculty')
        .stream(primaryKey: ['faculty_id']).eq('status', 'pending');
    return _buildGenericStreamList(stream, isStudent: false);
  }

  // --- GENERIC LIST BUILDER ---
  Widget _buildGenericStreamList(Stream<List<Map<String, dynamic>>> stream,
      {required bool isStudent}) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));

        final requests = (snapshot.data ?? []).where((item) {
          // Check correct ID field based on type
          final id = isStudent ? item['reg_id'] : item['faculty_id'];
          return !_optimisticallyRemoved.contains(id);
        }).toList();

        if (requests.isEmpty) return _buildEmptyState();

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final data = requests[index];
            return _buildRequestCard(data, isStudent);
          },
        );
      },
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> data, bool isStudent) {
    final String name = data['full_name'] ?? 'Unknown';
    final String id =
        isStudent ? (data['reg_id'] ?? 'N/A') : (data['faculty_id'] ?? 'N/A');
    final String dept = data['department'] ?? 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ]),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: isStudent
                          ? Colors.blue.withOpacity(0.1)
                          : const Color(0xFF00897B).withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: Icon(isStudent ? Icons.school : Icons.person,
                      color: isStudent ? Colors.blue : const Color(0xFF00897B),
                      size: 24),
                ),
                Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 2)))),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(id,
                      style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  Text(dept,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: _adminColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
              onPressed: () => _showDetailDialog(data, isStudent),
              child: const Text("Review"),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> data, bool isStudent) {
    // Determine fields based on type
    final String imageUrl =
        isStudent ? (data['id_card_url'] ?? '') : (data['id_card_url'] ?? '');
    final String id = isStudent ? data['reg_id'] : data['faculty_id'];
    final String name = data['full_name'];
    final String dept = data['department'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        title: Row(children: [
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: _adminColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.verified_user, size: 20, color: _adminColor)),
          const SizedBox(width: 12),
          const Text("Verify Identity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
        ]),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200)),
                child: Column(children: [
                  _buildDetailRow(Icons.person_outline, "Name", name),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider()),
                  _buildDetailRow(Icons.badge_outlined,
                      isStudent ? "Reg ID" : "Faculty ID", id),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider()),
                  _buildDetailRow(Icons.domain_outlined, "Dept", dept),
                ]),
              ),
              const SizedBox(height: 20),
              const Text("ID Card Document",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87)),
              const SizedBox(height: 10),
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: imageUrl.isNotEmpty
                      ? Image.network(imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (c, child, l) => l == null
                              ? child
                              : const Center(
                                  child: CircularProgressIndicator()),
                          errorBuilder: (c, e, s) => const Center(
                              child:
                                  Icon(Icons.broken_image, color: Colors.grey)))
                      : const Center(child: Text("No Image")),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _handleAction(id, 'rejected', isStudent);
                  },
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red.shade200),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text("REJECT"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _handleAction(id, 'approved', isStudent);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text("APPROVE"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- UNIFIED ACTION HANDLER ---
  Future<void> _handleAction(String id, String action, bool isStudent) async {
    setState(() => _optimisticallyRemoved.add(id)); // Hide instantly

    try {
      if (isStudent) {
        // --- STUDENT LOGIC ---
        if (action == 'rejected') {
          await _supabase.from('students').delete().eq('reg_id', id);
        } else {
          await _supabase
              .from('students')
              .update({'status': 'approved'}).eq('reg_id', id);
        }
      } else {
        // --- FACULTY LOGIC (Using Provider) ---
        final facultyProvider =
            Provider.of<AdminFacultyProvider>(context, listen: false);
        if (action == 'rejected') {
          await facultyProvider
              .rejectFaculty(id); // Handles Image Delete + DB Delete
        } else {
          await facultyProvider.approveFaculty(id);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(action == 'approved'
                ? "Approved Successfully"
                : "Rejected & Removed"),
            backgroundColor: action == 'approved' ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2)));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _optimisticallyRemoved.remove(id)); // Rollback
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 18, color: Colors.grey[500]),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
      const Spacer(),
      Expanded(
          flex: 2,
          child: Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 14),
              overflow: TextOverflow.ellipsis))
    ]);
  }

  Widget _buildEmptyState() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.assignment_turned_in_outlined,
          size: 80, color: Colors.grey[300]),
      const SizedBox(height: 16),
      Text("No pending approvals",
          style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
              fontWeight: FontWeight.w500))
    ]));
  }
}

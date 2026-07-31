import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_notice_provider.dart';

class NoticeManagerPage extends StatefulWidget {
  const NoticeManagerPage({super.key});

  @override
  State<NoticeManagerPage> createState() => _NoticeManagerPageState();
}

class _NoticeManagerPageState extends State<NoticeManagerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color _adminColor = const Color(0xFF5E35B1);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Fetch Data on Init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminNoticeProvider>(context, listen: false).fetchNotices();
    });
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
        title: const Text(
          "Manage Notices",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AdminNoticeProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.notices.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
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
                      BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: Colors.white,
                    labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    unselectedLabelColor: Colors.grey[600],
                    unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
                    indicator: BoxDecoration(
                      color: _adminColor,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(color: _adminColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    overlayColor: MaterialStateProperty.all(Colors.transparent),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    tabs: const [Tab(text: "All Notices"), Tab(text: "Faculty Only")],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildNoticeList(provider.notices, provider), // All
                    _buildNoticeList(provider.notices.where((n) => n.isFacultyOnly).toList(), provider), // Faculty Only
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNoticeForm(context),
        backgroundColor: _adminColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Post Notice", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildNoticeList(List<Notice> notices, AdminNoticeProvider provider) {
    if (notices.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: notices.length,
      itemBuilder: (context, index) {
        return _buildNoticeItem(notices[index], provider);
      },
    );
  }

  Widget _buildNoticeItem(Notice notice, AdminNoticeProvider provider) {
    Color typeColor = _getTypeColor(notice.type);
    IconData typeIcon = _getTypeIcon(notice.type);

    return Dismissible(
      key: Key(notice.id),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.blue, 
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [Icon(Icons.edit, color: Colors.white, size: 30), SizedBox(width: 8), Text("Update", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), SizedBox(width: 8), Icon(Icons.delete_outline, color: Colors.white, size: 30)],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _showNoticeForm(context, notice: notice);
          return false;
        } else {
          return await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Delete Notice?"),
              content: const Text("This action cannot be undone."),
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
        provider.deleteNotice(notice.id);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Notice deleted")));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(typeIcon, color: typeColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (notice.isFacultyOnly)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _adminColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _adminColor.withOpacity(0.2)),
                              ),
                              child: Text("Faculty ONLY", style: TextStyle(color: _adminColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                            ),
                          ),
                        Text(notice.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text("Posted: ${_formatDate(notice.datePosted)}", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showNoticeForm(context, notice: notice),
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                    tooltip: "Edit Notice",
                  ),
                  IconButton(
                    onPressed: () => _confirmDelete(notice, provider),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: "Delete Notice",
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(notice.description, style: TextStyle(color: Colors.grey[700], height: 1.4)),
              if (notice.deadline != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, size: 14, color: Colors.red),
                      const SizedBox(width: 6),
                      Text("Deadline: ${_formatDate(notice.deadline!)}", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text("No notices found", style: TextStyle(color: Colors.grey[500], fontSize: 16)),
        ],
      ),
    );
  }

  void _showNoticeForm(BuildContext context, {Notice? notice}) {
    final isEditing = notice != null;
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: isEditing ? notice!.title : "");
    final descController = TextEditingController(text: isEditing ? notice!.description : "");
    
    NoticeType selectedType = isEditing ? notice!.type : NoticeType.general;
    DateTime? selectedDeadline = isEditing ? notice!.deadline : null;
    bool hasDeadline = isEditing ? notice!.deadline != null : false;
    bool isFacultyOnly = isEditing ? notice!.isFacultyOnly : false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isEditing ? "Edit Notice" : "Create New Notice", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    
                    TextFormField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: "Title", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descController, maxLines: 3,
                      decoration: InputDecoration(labelText: "Description", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), alignLabelWithHint: true),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<NoticeType>(
                      value: selectedType,
                      decoration: InputDecoration(labelText: "Notice Type", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: NoticeType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Row(children: [Icon(_getTypeIcon(type), size: 18, color: _getTypeColor(type)), const SizedBox(width: 10), Text(_formatEnumValue(type))]),
                        );
                      }).toList(),
                      onChanged: (val) => setModalState(() => selectedType = val!),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: const Text("Faculty Only"),
                      subtitle: const Text("Visible only to Faculty members"),
                      value: isFacultyOnly, activeColor: _adminColor, contentPadding: EdgeInsets.zero, secondary: const Icon(Icons.security),
                      onChanged: (val) => setModalState(() => isFacultyOnly = val),
                    ),
                    SwitchListTile(
                      title: const Text("Set Deadline?"),
                      value: hasDeadline, activeColor: _adminColor, contentPadding: EdgeInsets.zero, secondary: const Icon(Icons.timer),
                      onChanged: (val) => setModalState(() => hasDeadline = val),
                    ),
                    if (hasDeadline)
                      GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(context: context, initialDate: selectedDeadline ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                          if (picked != null) setModalState(() => selectedDeadline = picked);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(12)),
                          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(selectedDeadline == null ? "Select Date" : _formatDate(selectedDeadline!), style: TextStyle(color: selectedDeadline == null ? Colors.grey[600] : Colors.black87)), const Icon(Icons.calendar_today, size: 20, color: Colors.grey)]),
                        ),
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: _adminColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          // 1. Close Keyboard first for smooth animation
                          FocusScope.of(context).unfocus();

                          if (formKey.currentState!.validate()) {
                            if (hasDeadline && selectedDeadline == null) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a deadline date")));
                              return;
                            }
                            
                            final provider = Provider.of<AdminNoticeProvider>(context, listen: false);
                            final newNotice = Notice(
                              id: isEditing ? notice!.id : DateTime.now().millisecondsSinceEpoch.toString(),
                              title: titleController.text,
                              description: descController.text,
                              datePosted: isEditing ? notice!.datePosted : DateTime.now(),
                              deadline: hasDeadline ? selectedDeadline : null,
                              type: selectedType,
                              isFacultyOnly: isFacultyOnly,
                            );

                            String? error;
                            if (isEditing) {
                              error = await provider.updateNotice(newNotice);
                            } else {
                              error = await provider.addNotice(newNotice);
                            }

                            if (mounted) {
                              if (error == null) {
                                // SUCCESS - Clear UI
                                titleController.clear();
                                descController.clear();
                                
                                // 2. Small delay to let keyboard dismiss fully
                                await Future.delayed(const Duration(milliseconds: 300));
                                
                                if (mounted) {
                                  Navigator.pop(context); // Smooth slide down
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEditing ? "Notice updated" : "Notice published"), backgroundColor: Colors.green));
                                }
                              } else {
                                // FAILURE
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $error"), backgroundColor: Colors.red));
                              }
                            }
                          }
                        },
                        child: Text(isEditing ? "UPDATE NOTICE" : "PUBLISH NOTICE", style: const TextStyle(fontWeight: FontWeight.bold)),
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

  void _confirmDelete(Notice notice, AdminNoticeProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Notice?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.deleteNotice(notice.id);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Notice deleted")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";
  String _formatEnumValue(NoticeType type) => type.toString().split('.').last[0].toUpperCase() + type.toString().split('.').last.substring(1);
  
  Color _getTypeColor(NoticeType type) {
    switch (type) {
      case NoticeType.scholarship: return Colors.green;
      case NoticeType.holiday: return Colors.purple;
      case NoticeType.academic: return Colors.blue;
      case NoticeType.alert: return Colors.redAccent;
      default: return Colors.orange;
    }
  }

  IconData _getTypeIcon(NoticeType type) {
    switch (type) {
      case NoticeType.scholarship: return Icons.monetization_on;
      case NoticeType.holiday: return Icons.celebration;
      case NoticeType.academic: return Icons.school;
      case NoticeType.alert: return Icons.priority_high;
      default: return Icons.campaign;
    }
  }
}
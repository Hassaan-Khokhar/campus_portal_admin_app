import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_lost_found_provider.dart';
import 'models/lostfound_model.dart';

class LostFoundManagerPage extends StatefulWidget {
  const LostFoundManagerPage({super.key});

  @override
  State<LostFoundManagerPage> createState() => _LostFoundManagerPageState();
}

class _LostFoundManagerPageState extends State<LostFoundManagerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Admin Theme
  final Color _adminColor = const Color(0xFF5E35B1);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminLostFoundProvider>(context, listen: false).fetchItems();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminLostFoundProvider>(
      builder: (context, provider, child) {
        // Map Data
        final pendingList = _mapToModels(provider.pendingItems);
        final activeList = _mapToModels(provider.activeItems);

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF5F7FA),
            elevation: 0,
            centerTitle: true,
            title: const Text(
              "Lost & Found Manager",
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Column(
            children: [
              const SizedBox(height: 10),

              // Tabs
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
                        offset: const Offset(0, 4),
                      ),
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
                        BoxShadow(
                          color: _adminColor.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    overlayColor: MaterialStateProperty.all(Colors.transparent),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: "Pending (${pendingList.length})"),
                      const Tab(text: "Active Listings"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingList(pendingList, provider),
                    _buildActiveList(activeList, provider),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  // --- MAPPER ---
  List<AdminLostFoundItem> _mapToModels(List<Map<String, dynamic>> rawData) {
    return rawData.map((data) {
      return AdminLostFoundItem(
        id: data['id'].toString(), 
        title: data['title'] ?? 'Unknown',
        description: data['description'] ?? '',
        location: data['location'] ?? '',
        contactName: data['contact_name'] ?? '',
        contactNumber: data['contact_number'] ?? '',
        date: DateTime.tryParse(data['date_reported']) ?? DateTime.now(),
        type: data['type'] == 'lost' ? ItemType.lost : ItemType.found,
        images: List<String>.from(data['image_urls'] ?? []),
      );
    }).toList();
  }

  // --- LIST VIEWS ---

  Widget _buildPendingList(List<AdminLostFoundItem> items, AdminLostFoundProvider provider) {
    if (items.isEmpty) return _buildEmptyState("No pending requests");

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Dismissible(
          key: Key(item.id),
          background: _buildSwipeAction("Reject", Colors.redAccent, Icons.close, Alignment.centerLeft),
          secondaryBackground: _buildSwipeAction("Approve", Colors.green, Icons.check, Alignment.centerRight),
          onDismissed: (direction) {
            if (direction == DismissDirection.startToEnd) {
              _rejectItem(provider, item);
            } else {
              _approveItem(provider, item.id);
            }
          },
          child: _buildItemCard(
            item: item,
            // CREATIVE FIX: Using TextButtons spread evenly to fill the bottom bar
            actions: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _rejectItem(provider, item),
                    icon: const Icon(Icons.close, size: 20, color: Colors.red),
                    label: const Text("Reject", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                Container(width: 1, height: 20, color: Colors.grey[300]), // Small Divider
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _approveItem(provider, item.id),
                    icon: const Icon(Icons.check, size: 20, color: Colors.green),
                    label: const Text("Approve", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveList(List<AdminLostFoundItem> items, AdminLostFoundProvider provider) {
    if (items.isEmpty) return _buildEmptyState("No active items");

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Dismissible(
          key: Key(item.id),
          background: _buildSwipeAction("Delete", Colors.red, Icons.delete, Alignment.centerLeft),
          secondaryBackground: _buildSwipeAction("Delete", Colors.red, Icons.delete, Alignment.centerRight),
          confirmDismiss: (direction) async => await _confirmDeleteDialog(),
          onDismissed: (_) => _deleteActiveItem(provider, item),
          child: _buildItemCard(
            item: item,
            // CREATIVE FIX: Centered Delete Button
            actions: Center(
              child: TextButton.icon(
                onPressed: () async {
                   if (await _confirmDeleteDialog()) _deleteActiveItem(provider, item);
                },
                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                label: const Text("Delete Post", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwipeAction(String label, Color color, IconData icon, Alignment align) {
    return Container(
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Icon(icon, color: Colors.white, size: 30),
    );
  }

  // --- CARD LAYOUT ---
  Widget _buildItemCard({required AdminLostFoundItem item, required Widget actions}) {
    bool isLost = item.type == ItemType.lost;
    Color badgeColor = isLost ? Colors.redAccent : Colors.green;

    return GestureDetector(
      onTap: () => _showDetailDialog(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            // TOP ROW: Image + Main Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 90, width: 90,
                      color: Colors.grey[100],
                      child: item.images.isNotEmpty 
                        ? Image.network(item.images.first, fit: BoxFit.cover)
                        : const Icon(Icons.image_not_supported, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // 2. Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: badgeColor.withOpacity(0.3)),
                              ),
                              child: Text(isLost ? "LOST" : "FOUND", style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            Text(_formatDate(item.date), style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.location_on, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 2),
                          Expanded(child: Text(item.location, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 12))),
                        ]),
                        const SizedBox(height: 4),
                        Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const Divider(height: 1),
            
            // BOTTOM ROW: Clean Action Bar
            Container(
              // Remove padding here so buttons can touch edges or be perfectly centered
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: actions,
            ),
          ],
        ),
      ),
    );
  }

  // --- Detail Dialog ---
  void _showDetailDialog(AdminLostFoundItem item) {
    bool isLost = item.type == ItemType.lost;
    Color badgeColor = isLost ? Colors.redAccent : Colors.green;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image
            Stack(
              children: [
                Container(
                  height: 200, width: double.infinity,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
                  child: item.images.isNotEmpty ? Image.network(item.images.first, fit: BoxFit.cover) : const Icon(Icons.image),
                ),
                Positioned(top: 10, right: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(isLost ? "LOST ITEM" : "FOUND ITEM", style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 12)))),
                if (item.images.length > 1) Positioned(bottom: 10, right: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)), child: Text("+${item.images.length - 1} more", style: const TextStyle(color: Colors.white, fontSize: 10)))),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildDetailRow(Icons.location_on, "Location", item.location),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.calendar_today, "Date", _formatDate(item.date)),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.contact_phone, "Contact Info:", "${item.contactName} ${item.contactNumber}"),
                  const Divider(height: 24),
                  const Text("Description", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(item.description, style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Close"))],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text("$label: ", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87))),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox, size: 60, color: Colors.grey[300]), const SizedBox(height: 10), Text(message, style: TextStyle(color: Colors.grey[500]))]));
  }

  // --- Actions Logic ---
  void _approveItem(AdminLostFoundProvider provider, String id) {
    provider.approveItem(id);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item approved"), backgroundColor: Colors.green));
  }
  void _rejectItem(AdminLostFoundProvider provider, AdminLostFoundItem item) {
    provider.deleteItem(item.id, item.images);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Item rejected"), backgroundColor: Colors.redAccent));
  }
  void _deleteActiveItem(AdminLostFoundProvider provider, AdminLostFoundItem item) {
    provider.deleteItem(item.id, item.images);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Post deleted")));
  }
  Future<bool> _confirmDeleteDialog() async {
    return await showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("Delete Post?"), content: const Text("Cannot be undone."), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red)))])) ?? false;
  }

  String _formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";
}

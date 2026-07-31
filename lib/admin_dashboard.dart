import 'package:campus_portal_admin/manage_admin_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'providers/admin_provider.dart';
import 'admin_login_page.dart';
import 'lost_found_manger.dart';
import 'notice_manager.dart';
import 'verification_page.dart';
import 'faculty_db_page.dart';
import 'student_db_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Color _adminColor = const Color(0xFF5E35B1);
  final Color _secondaryColor = const Color(0xFF7E57C2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      if (provider.currentAdmin == null) {
        provider.loadSession();
      }
    });
  }

  void _handleLogout(BuildContext context) async {
    await Provider.of<AdminProvider>(context, listen: false).logout();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AdminLoginPage()),
        (route) => false,
      );
    }
  }

  // --- PHOTO UPLOAD LOGIC ---
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUpload(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null && mounted) {
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 70,
        maxWidth: 512,
        maxHeight: 512,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Adjust Profile Photo',
            toolbarColor: Colors.white,
            toolbarWidgetColor: Colors.black87,
            backgroundColor: const Color(0xFFF5F7FA),
            activeControlsWidgetColor: _adminColor,
            cropFrameColor: _adminColor,
            cropGridColor: Colors.transparent,
            cropFrameStrokeWidth: 4,
            dimmedLayerColor: Colors.black.withOpacity(0.7),
            statusBarLight: true,
            navBarLight: true,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: false,
            cropStyle: CropStyle.circle,
          ),
          IOSUiSettings(
            title: 'Adjust Profile Photo',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            cropStyle: CropStyle.circle,
          ),
          WebUiSettings(
            context: context,
            presentStyle: WebPresentStyle.dialog,
          ),
        ],
      );

      if (croppedFile != null && mounted) {
        await Provider.of<AdminProvider>(context, listen: false)
            .uploadProfilePicture(XFile(croppedFile.path), context);
      }
    }
  }

  void _showPhotoSourceSheet(BuildContext context) {
    final bool isLaptop = MediaQuery.of(context).size.width > 600;

    if (isLaptop) {
      _pickAndUpload(ImageSource.gallery);
    } else {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 16),
                const Text("Choose Source", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.photo_library, color: Colors.blue)),
                  title: const Text('Gallery'),
                  onTap: () { Navigator.pop(ctx); _pickAndUpload(ImageSource.gallery); },
                ),
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.green)),
                  title: const Text('Camera'),
                  onTap: () { Navigator.pop(ctx); _pickAndUpload(ImageSource.camera); },
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void _confirmDeletePhoto(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Remove Photo"),
        content: const Text("Are you sure you want to remove your profile photo?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel", style: TextStyle(color: Colors.grey[600]))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (Navigator.canPop(context)) Navigator.pop(context);
              Provider.of<AdminProvider>(context, listen: false).deleteProfilePicture(context);
            },
            child: const Text("Remove", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showProfileOptionsSheet(BuildContext context, String? currentPfpUrl) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _adminColor, width: 2)),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  backgroundImage: currentPfpUrl != null ? NetworkImage(currentPfpUrl) : null,
                  child: currentPfpUrl == null ? Icon(Icons.admin_panel_settings, size: 50, color: _adminColor) : null,
                ),
              ),
              const SizedBox(height: 20),
              const Text("Profile Photo", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.edit, color: Colors.blue)),
                title: const Text("Update Profile Photo"),
                onTap: () { Navigator.pop(sheetContext); _showPhotoSourceSheet(context); },
              ),
              if (currentPfpUrl != null)
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.delete, color: Colors.red)),
                  title: const Text("Delete Profile Photo"),
                  onTap: () => _confirmDeletePhoto(context),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final admin = adminProvider.currentAdmin;
    final bool isSuperAdmin = admin?.isSuperAdmin ?? false;

    if (admin == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF5F7FA),
      // --- UPDATED: AppBar now has Logout Button ---
      appBar: _buildMinimalAppBar(context), 
      drawer: _buildSideDrawer(context, admin, isSuperAdmin),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isWideScreen = constraints.maxWidth > 600;
            double cardAspectRatio = isWideScreen ? 1.0 : 0.85;

            List<Widget> actionCards = [
              _buildActionCard(
                title: "Verify Users",
                subtitle: "Approve/Reject",
                icon: Icons.verified_user_outlined,
                color: Colors.orange,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const VerificationPage())),
              ),
              _buildActionCard(
                title: "Manage Notices",
                subtitle: "Post Updates",
                icon: Icons.edit_notifications_outlined,
                color: Colors.blue,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NoticeManagerPage())),
              ),
              _buildActionCard(
                title: "Lost & Found",
                subtitle: "Review Items",
                icon: Icons.find_in_page_outlined,
                color: Colors.teal,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LostFoundManagerPage())),
              ),
              _buildActionCard(
                title: "Faculty DB",
                subtitle: "View/Edit Staff",
                icon: Icons.people_outline,
                color: Colors.indigo,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FacultyDBPage())),
              ),
              _buildActionCard(
                title: "Student DB",
                subtitle: "Search/Edit Students",
                icon: Icons.school_outlined,
                color: Colors.cyan,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentDBPage())),
              ),
            ];

            if (isSuperAdmin) {
              actionCards.add(
                _buildActionCard(
                  title: "Manage Admins",
                  subtitle: "Add/Remove Admins",
                  icon: Icons.security_outlined,
                  color: Colors.blueGrey,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageAdminsPage())),
                ),
              );
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: _buildAdminIDCard(admin),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverGrid.count(
                        crossAxisCount: isWideScreen ? 4 : 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: cardAspectRatio,
                        children: actionCards,
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // --- UPDATED: DRAWER WITH ALL MODULES & SUPER ADMIN CHECK ---
  Widget _buildSideDrawer(BuildContext context, dynamic admin, bool isSuperAdmin) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: _adminColor),
            accountName: Text(admin.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            accountEmail: Text(admin.email, style: const TextStyle(color: Colors.white70)),
            currentAccountPicture: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _showProfileOptionsSheet(context, admin.pfpUrl);
              },
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: admin.pfpUrl != null ? NetworkImage(admin.pfpUrl!) : null,
                    child: admin.pfpUrl == null ? Icon(Icons.admin_panel_settings, size: 40, color: _adminColor) : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.camera_alt, size: 14, color: _adminColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_rounded),
            title: const Text('Dashboard'),
            selected: true,
            selectedColor: _adminColor,
            onTap: () => Navigator.pop(context),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
            child: Text("Modules", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          
          // --- ALL MODULES ---
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Verification Requests'),
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const VerificationPage())); },
          ),
          ListTile(
            leading: const Icon(Icons.edit_notifications_outlined),
            title: const Text('Manage Notices'),
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const NoticeManagerPage())); },
          ),
          ListTile(
            leading: const Icon(Icons.find_in_page_outlined),
            title: const Text('Lost & Found'),
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const LostFoundManagerPage())); },
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Faculty Database'),
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const FacultyDBPage())); },
          ),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Student Database'),
            onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentDBPage())); },
          ),

          // --- SUPER ADMIN ONLY MODULE ---
          if (isSuperAdmin) 
            ListTile(
              leading: const Icon(Icons.security_outlined),
              title: const Text('Manage Admins'),
              onTap: () { 
                Navigator.pop(context); 
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageAdminsPage())); 
              },
            ),
          
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Secure Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminIDCard(dynamic admin) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [_adminColor, _secondaryColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _adminColor.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showProfileOptionsSheet(context, admin.pfpUrl),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.5), width: 2)),
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    backgroundImage: admin.pfpUrl != null ? NetworkImage(admin.pfpUrl!) : null,
                    child: admin.pfpUrl == null ? Icon(Icons.admin_panel_settings, size: 35, color: _adminColor) : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: _secondaryColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                      child: const Icon(Icons.edit, size: 10, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(admin.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(admin.role, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                  child: Text("ID: ${admin.id}", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UPDATED: APP BAR WITH LOGOUT ICON ---
  PreferredSizeWidget _buildMinimalAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFF5F7FA),
      elevation: 0,
      centerTitle: true,
      title: const Text("Admin Console", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
      leading: IconButton(icon: const Icon(Icons.menu_rounded, color: Colors.black87, size: 28), onPressed: () => _scaffoldKey.currentState?.openDrawer()),
      actions: [
        // Changed from Notification Icon to Logout Icon
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 28), 
          tooltip: "Logout",
          onPressed: () => _handleLogout(context),
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildActionCard({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 28)),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[800])),
              const SizedBox(height: 4),
              Text(subtitle, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
        ),
      ),
    );
  }
}
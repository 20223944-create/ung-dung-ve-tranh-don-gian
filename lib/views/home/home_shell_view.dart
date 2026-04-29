import 'package:flutter/material.dart';
import '../../controllers/profile_controller.dart';
import '../../core/app_scope.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/artwork.dart';
import '../drawing/drawing_editor_view.dart';
import '../gallery/gallery_view.dart';
import '../profile/profile_view.dart';
import 'dashboard_view.dart';

class HomeShellView extends StatefulWidget {
  const HomeShellView({super.key});

  @override
  State<HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<HomeShellView> {
  ProfileController? _profileController;
  int _selectedIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profileController ??= ProfileController(
      authController: AppScope.of(context).authController,
    )..loadProfile();
  }

  @override
  void dispose() {
    _profileController?.dispose();
    super.dispose();
  }

  Future<void> _openNewArtwork() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DrawingEditorView()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _resumeDraft() async {
    final dashboardController = AppScope.of(context).dashboardController;
    final draft = await dashboardController.loadDraft();
    if (!mounted) return;
    if (draft == null) {
      showAppSnackBar(context, 'Không có bản nháp nào.', isError: true);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DrawingEditorView(initialArtwork: draft, launchedFromDraft: true)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openArtwork(Artwork artwork) async {
    final galleryController = AppScope.of(context).galleryController;
    try {
      final latestArtwork = await galleryController.getArtwork(artwork.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DrawingEditorView(initialArtwork: latestArtwork ?? artwork)),
      );
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() {});
    }
  }

  Future<void> _signOut() async {
    try {
      await AppScope.of(context).authController.signOut();
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = AppScope.of(context);
    final profileController = _profileController!;

    final pages = [
      DashboardView(
        profileController: profileController,
        dashboardController: dependencies.dashboardController,
        onCreateArtwork: _openNewArtwork,
        onResumeDraft: _resumeDraft,
      ),
      GalleryView(
        galleryController: dependencies.galleryController,
        onOpenArtwork: _openArtwork,
      ),
      ProfileView(controller: profileController),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.palette_rounded, color: Color(0xFF2563EB), size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'Art Studio',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openNewArtwork,
            icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF2563EB)),
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded, color: Colors.blueGrey),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: NavigationBar(
          elevation: 0,
          backgroundColor: Colors.white,
          height: 70,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Tổng quan',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_library_rounded),
              label: 'Thư viện',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_circle_rounded),
              label: 'Cá nhân',
            ),
          ],
        ),
      ),
    );
  }
}

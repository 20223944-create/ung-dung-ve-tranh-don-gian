import 'package:flutter/material.dart';
import '../../controllers/dashboard_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../models/dashboard_summary.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.profileController,
    required this.dashboardController,
    required this.onCreateArtwork,
    required this.onResumeDraft,
  });

  final ProfileController profileController;
  final DashboardController dashboardController;
  final Future<void> Function() onCreateArtwork;
  final Future<void> Function() onResumeDraft;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: profileController,
      builder: (context, _) {
        final profile = profileController.profile;

        return StreamBuilder<DashboardSummary>(
          stream: dashboardController.summaryStream(),
          initialData: const DashboardSummary.empty(),
          builder: (context, snapshot) {
            final summary = snapshot.data ?? const DashboardSummary.empty();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Lời chào & Hành động chính
                  Text(
                    'Chào nghệ sĩ, ${profile?.displayName ?? 'của tôi'}!',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  const Text('Sẵn sàng để tạo nên một tác phẩm mới hôm nay?', style: TextStyle(color: Colors.blueGrey, fontSize: 16)),
                  const SizedBox(height: 24),
                  
                  // Khu vực tạo mới
                  Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          onTap: onCreateArtwork,
                          title: 'Tạo tranh mới',
                          icon: Icons.add_circle_rounded,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FutureBuilder<bool>(
                          future: dashboardController.hasDraft(),
                          builder: (context, snapshot) {
                            final hasDraft = snapshot.data ?? false;
                            return _ActionCard(
                              onTap: hasDraft ? onResumeDraft : null,
                              title: 'Vẽ tiếp bản nháp',
                              icon: Icons.edit_document,
                              color: hasDraft ? const Color(0xFF10B981) : Colors.grey.shade400,
                              isGhost: !hasDraft,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  const Text('Hoạt động của bạn', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  // Thống kê nhanh
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _CompactStatCard(
                        label: 'Tác phẩm',
                        value: summary.totalArtworks.toString(),
                        icon: Icons.photo_library_outlined,
                        color: Colors.blue,
                      ),
                      _CompactStatCard(
                        label: 'Yêu thích',
                        value: summary.favoriteArtworks.toString(),
                        icon: Icons.favorite_rounded,
                        color: Colors.red,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  // Thẻ trạng thái đơn giản
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: Colors.amber, size: 24),
                            const SizedBox(width: 12),
                            const Text('Mẹo nhỏ', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Sử dụng các lớp (Layer) để vẽ phác thảo trước, sau đó chỉnh sửa nét vẽ chuyên nghiệp hơn nhé!',
                          style: TextStyle(color: Colors.white70, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  final VoidCallback? onTap;
  final String title;
  final IconData icon;
  final Color color;
  final bool isGhost;

  const _ActionCard({required this.onTap, required this.title, required this.icon, required this.color, this.isGhost = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isGhost ? Colors.grey.shade100 : color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(icon, color: isGhost ? Colors.grey : Colors.white, size: 32),
              const SizedBox(height: 12),
              Text(title, style: TextStyle(color: isGhost ? Colors.grey : Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _CompactStatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
              Icon(icon, size: 18, color: color.withOpacity(0.6)),
            ],
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

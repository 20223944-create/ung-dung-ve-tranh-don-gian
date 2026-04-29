import 'package:flutter/material.dart';

import '../../controllers/profile_controller.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/user_profile.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _displayNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _bioController = TextEditingController();
  final _favoriteStyleController = TextEditingController();

  bool _isDirty = false;
  String? _lastProfileSignature;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
    if (widget.controller.profile == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.controller.loadProfile();
      });
    } else {
      _populateForm(widget.controller.profile!);
    }
  }

  @override
  void didUpdateWidget(covariant ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      if (widget.controller.profile != null) {
        _populateForm(widget.controller.profile!);
      }
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _displayNameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _favoriteStyleController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    final profile = widget.controller.profile;
    if (profile == null) {
      return;
    }

    final signature =
        '${profile.uid}_${profile.updatedAt?.millisecondsSinceEpoch ?? 0}';
    if (!_isDirty || _lastProfileSignature != signature) {
      _populateForm(profile);
    }
  }

  void _populateForm(UserProfile profile) {
    _displayNameController.text = profile.displayName;
    _ageController.text = profile.age == 0 ? '' : profile.age.toString();
    _bioController.text = profile.bio;
    _favoriteStyleController.text = profile.favoriteStyle;
    _lastProfileSignature =
        '${profile.uid}_${profile.updatedAt?.millisecondsSinceEpoch ?? 0}';
    _isDirty = false;
  }

  Future<void> _save() async {
    final displayName = _displayNameController.text.trim();
    if (displayName.isEmpty) {
      showAppSnackBar(
        context,
        'Ten hien thi khong duoc de trong.',
        isError: true,
      );
      return;
    }

    final success = await widget.controller.saveProfile(
      displayName: displayName,
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      bio: _bioController.text,
      favoriteStyle: _favoriteStyleController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      showAppSnackBar(context, 'Da cap nhat ho so thanh cong.');
      setState(() => _isDirty = false);
    } else {
      showAppSnackBar(
        context,
        widget.controller.errorMessage ?? 'Khong the cap nhat ho so.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final profile = widget.controller.profile;

        if (widget.controller.isLoading && profile == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: const Icon(Icons.person_rounded, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.displayName.isNotEmpty == true
                                ? profile!.displayName
                                : 'Nguoi dung',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(profile?.email ?? 'Chua co email'),
                          const SizedBox(height: 4),
                          Text(
                            'Cap nhat: ${DateFormatter.shortDateTime(profile?.updatedAt)}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thong tin nghe si',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _displayNameController,
                      decoration: const InputDecoration(
                        labelText: 'Ten hien thi',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      onChanged: (_) => setState(() => _isDirty = true),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tuoi',
                        prefixIcon: Icon(Icons.cake_outlined),
                      ),
                      onChanged: (_) => setState(() => _isDirty = true),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _favoriteStyleController,
                      decoration: const InputDecoration(
                        labelText: 'Phong cach yeu thich',
                        prefixIcon: Icon(Icons.auto_awesome_outlined),
                      ),
                      onChanged: (_) => setState(() => _isDirty = true),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _bioController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Tieu su ngan',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                      onChanged: (_) => setState(() => _isDirty = true),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: widget.controller.isSaving
                            ? null
                            : () {
                                _save();
                              },
                        icon: widget.controller.isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isDirty ? 'Luu thay doi' : 'Da dong bo',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

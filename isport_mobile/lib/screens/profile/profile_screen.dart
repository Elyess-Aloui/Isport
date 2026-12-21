import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../config/api_config.dart';
import '../../core/constants/sport_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/common/alert_banner.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/profile/history_tab.dart';
import '../../widgets/profile/infos_form_tab.dart';
import '../../widgets/profile/password_form_tab.dart';
import '../../widgets/profile/stats_tab.dart';

/// Page profil complet (US-18 à US-22).
/// Miroir exact de `frontend/src/pages/Profile.jsx`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _service = ProfileService();

  static const _tabs = [
    ('infos', 'Informations'),
    ('securite', 'Mot de passe'),
    ('stats', 'Statistiques'),
    ('historique', 'Historique'),
  ];

  ProfileModel? _profile;
  String _tab = 'infos';
  bool _loading = true;
  bool _photoBusy = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await _service.getProfile();
      if (mounted) {
        setState(() {
          _profile = p;
          _error = null;
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleRemovePhoto() async {
    setState(() {
      _photoBusy = true;
      _error = null;
      _notice = null;
    });
    try {
      final updated = await _service.removePhoto();
      if (mounted) {
        setState(() {
          _profile = updated;
          _notice = 'Photo supprimée.';
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final avatarUrl = ApiConfig.resolveUrl(profile?.photoUrl);

    return Scaffold(
      appBar: const IsportAppBar(),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Retour aux événements'),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Mon profil',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Text('Chargement...',
                  style: TextStyle(color: AppColors.grey)),
            if (_notice != null) AlertBanner.success(_notice!),
            if (_error != null) AlertBanner.error(_error!),
            if (profile != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x140E2A1F),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _Avatar(
                      url: avatarUrl,
                      initials: profile.initials,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.login,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${SportConstants.labelRole(profile.role)} · Membre depuis ${DateFormatter.longDate(profile.createdAt)}',
                            style: const TextStyle(
                              color: AppColors.grey,
                              fontSize: 13,
                            ),
                          ),
                          if (profile.photoUrl != null) ...[
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed:
                                  _photoBusy ? null : _handleRemovePhoto,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                              ),
                              child: const Text('Supprimer la photo'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tabs.map((entry) {
                  final (id, label) = entry;
                  final active = _tab == id;
                  return active
                      ? ElevatedButton(
                          onPressed: () => setState(() => _tab = id),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                          ),
                          child: Text(label),
                        )
                      : OutlinedButton(
                          onPressed: () => setState(() => _tab = id),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                          ),
                          child: Text(label),
                        );
                }).toList(),
              ),

              const SizedBox(height: 16),
              if (_tab == 'infos')
                InfosFormTab(
                  profile: profile,
                  onSaved: (updated) => setState(() => _profile = updated),
                ),
              if (_tab == 'securite') const PasswordFormTab(),
              if (_tab == 'stats') const StatsTab(),
              if (_tab == 'historique') const HistoryTab(),
            ],
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? url;
  final String initials;

  const _Avatar({required this.url, required this.initials});

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return ClipOval(
        child: Image.network(
          url!,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsBox(),
        ),
      );
    }
    return _initialsBox();
  }

  Widget _initialsBox() {
    return Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.softGreen,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: AppColors.green,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

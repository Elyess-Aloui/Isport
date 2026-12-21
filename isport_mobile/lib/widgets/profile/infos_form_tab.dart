import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/errors/api_exception.dart';
import '../../core/state/auth_controller.dart';
import '../../models/profile.dart';
import '../../services/profile_service.dart';
import '../common/alert_banner.dart';

/// Onglet "Informations" du profil (US-19 : modifier login et e-mail).
class InfosFormTab extends StatefulWidget {
  final ProfileModel profile;
  final ValueChanged<ProfileModel> onSaved;

  const InfosFormTab({
    super.key,
    required this.profile,
    required this.onSaved,
  });

  @override
  State<InfosFormTab> createState() => _InfosFormTabState();
}

class _InfosFormTabState extends State<InfosFormTab> {
  final ProfileService _service = ProfileService();
  late final TextEditingController _loginCtrl;
  late final TextEditingController _emailCtrl;

  bool _busy = false;
  String? _error;
  String? _notice;
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    _loginCtrl = TextEditingController(text: widget.profile.login);
    _emailCtrl = TextEditingController(text: widget.profile.email);
  }

  @override
  void didUpdateWidget(covariant InfosFormTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.login != widget.profile.login) {
      _loginCtrl.text = widget.profile.login;
    }
    if (oldWidget.profile.email != widget.profile.email) {
      _emailCtrl.text = widget.profile.email;
    }
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _errors = {};
    });

    try {
      final auth = AuthScope.of(context);
      final data = await _service.updateProfile(
        login: _loginCtrl.text,
        email: _emailCtrl.text,
      );
      await auth.updateSession(data);
      final refreshed = await _service.getProfile();
      widget.onSaved(refreshed);
      if (mounted) setState(() => _notice = 'Profil mis à jour.');
    } on ApiException catch (err) {
      if (mounted) {
        setState(() {
          _error = err.message;
          _errors = err.errors;
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Modifier mes informations',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          if (_notice != null) AlertBanner.success(_notice!),
          if (_error != null) AlertBanner.error(_error!),
          const Text('Login', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          TextField(controller: _loginCtrl),
          if (_errors['login'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_errors['login']!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12.5)),
            ),
          const SizedBox(height: 14),
          const Text('E-mail', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
          ),
          if (_errors['email'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_errors['email']!,
                  style: const TextStyle(color: AppColors.error, fontSize: 12.5)),
            ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Enregistrement...' : 'Enregistrer'),
            ),
          ),
        ],
      ),
    );
  }
}

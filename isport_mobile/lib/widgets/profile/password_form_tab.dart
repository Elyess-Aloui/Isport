import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/errors/api_exception.dart';
import '../../services/profile_service.dart';
import '../common/alert_banner.dart';

/// Onglet "Mot de passe" du profil (US-19).
class PasswordFormTab extends StatefulWidget {
  const PasswordFormTab({super.key});

  @override
  State<PasswordFormTab> createState() => _PasswordFormTabState();
}

class _PasswordFormTabState extends State<PasswordFormTab> {
  final ProfileService _service = ProfileService();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _busy = false;
  String? _error;
  String? _notice;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final current = _currentCtrl.text;
    final next = _newCtrl.text;
    final confirm = _confirmCtrl.text;

    final localErrors = <String, String>{};
    if (current.isEmpty) {
      localErrors['currentPassword'] = 'Le mot de passe actuel est obligatoire';
    }
    if (next.length < 8) {
      localErrors['newPassword'] =
          'Le mot de passe doit contenir au moins 8 caractères';
    }
    if (confirm != next) {
      localErrors['confirmPassword'] =
          'Les mots de passe ne correspondent pas';
    }
    if (localErrors.isEmpty && next == current) {
      localErrors['newPassword'] =
          "Le nouveau mot de passe doit être différent de l'ancien";
    }

    if (localErrors.isNotEmpty) {
      setState(() {
        _error = 'Données invalides';
        _notice = null;
        _errors = localErrors;
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _errors = {};
    });

    try {
      await _service.changePassword(
        currentPassword: current,
        newPassword: next,
        confirmPassword: confirm,
      );
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      if (mounted) setState(() => _notice = 'Mot de passe modifié.');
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

  Widget _fieldError(String key) {
    final msg = _errors[key];
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(msg,
          style: const TextStyle(color: AppColors.error, fontSize: 12.5)),
    );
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
            'Changer mon mot de passe',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          if (_notice != null) AlertBanner.success(_notice!),
          if (_error != null) AlertBanner.error(_error!),
          const Text('Mot de passe actuel',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          TextField(controller: _currentCtrl, obscureText: true),
          _fieldError('currentPassword'),
          const SizedBox(height: 14),
          const Text('Nouveau mot de passe',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          TextField(controller: _newCtrl, obscureText: true),
          _fieldError('newPassword'),
          const SizedBox(height: 14),
          const Text('Confirmation du nouveau mot de passe',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          TextField(controller: _confirmCtrl, obscureText: true),
          _fieldError('confirmPassword'),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(
                _busy ? 'Enregistrement...' : 'Changer le mot de passe',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

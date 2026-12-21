import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/alert_banner.dart';

/// Réinitialisation du mot de passe en 2 étapes (miroir de `ResetPassword.jsx`).
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _authService = AuthService();
  final _emailCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _stepReset = false;
  bool _loading = false;
  String? _message;
  String? _error;
  Timer? _redirectTimer;

  @override
  void dispose() {
    _redirectTimer?.cancel();
    _emailCtrl.dispose();
    _tokenCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    setState(() {
      _error = null;
      _message = null;
    });

    if (_emailCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Veuillez saisir votre adresse email.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _authService.forgotPassword(_emailCtrl.text.trim());
      if (!mounted) return;
      setState(() {
        _message =
            'Si ce compte existe, vous pouvez maintenant définir un nouveau mot de passe.';
        _stepReset = true;
      });
    } catch (err) {
      if (mounted) {
        setState(() => _error = err.toString().isNotEmpty
            ? err.toString()
            : 'Impossible de lancer la récupération.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _validateReset() async {
    setState(() {
      _error = null;
      _message = null;
    });

    if (_newPassCtrl.text.length < 6) {
      setState(() => _error =
          'Le nouveau mot de passe doit contenir au moins 6 caractères.');
      return;
    }
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      setState(() => _error = 'Les deux mots de passe ne correspondent pas.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _authService.resetPassword(
        token: _tokenCtrl.text.trim(),
        newPassword: _newPassCtrl.text,
      );
      if (!mounted) return;
      setState(
        () => _message = 'Mot de passe modifié avec succès. Redirection...',
      );
      _redirectTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        }
      });
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0E2A1F),
                      blurRadius: 24,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'iSport',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepReset
                          ? 'Nouveau mot de passe'
                          : 'Récupération du mot de passe',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.grey, fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    if (_error != null) AlertBanner.error(_error!),
                    if (_message != null) AlertBanner.success(_message!),
                    if (!_stepReset) ...[
                      const Text('Email du compte',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'exemple@gmail.com',
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _loading ? null : _requestReset,
                        child: Text(
                          _loading ? 'Vérification...' : 'Continuer',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'Vous vous souvenez de votre mot de passe ? ',
                            style: TextStyle(color: AppColors.grey, fontSize: 13.5),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.login),
                            child: const Text(
                              'Se connecter',
                              style: TextStyle(
                                color: AppColors.green,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Text('Code / jeton de vérification',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      TextField(
                        controller: _tokenCtrl,
                        decoration: const InputDecoration(hintText: 'Code reçu'),
                      ),
                      const SizedBox(height: 14),
                      const Text('Nouveau mot de passe',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      TextField(controller: _newPassCtrl, obscureText: true),
                      const SizedBox(height: 14),
                      const Text('Confirmer le nouveau mot de passe',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      TextField(controller: _confirmPassCtrl, obscureText: true),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _loading ? null : _validateReset,
                        child: Text(
                          _loading ? 'Validation...' : 'Valider la modification',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.login),
                          child: const Text('Retour à la connexion'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

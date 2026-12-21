import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/errors/api_exception.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/alert_banner.dart';

/// US-01 : inscription | US-02 : validation des champs.
/// Miroir exact de `frontend/src/pages/Register.jsx`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authService = AuthService();
  final _loginCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  Map<String, String> _errors = {};
  String? _serverError;
  bool _submitting = false;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverError = null);

    final found = Validators.validateRegister(
      login: _loginCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      confirmPassword: _confirmCtrl.text,
    );

    setState(() => _errors = found);
    if (found.isNotEmpty) return;

    setState(() => _submitting = true);
    try {
      await _authService.register(
        login: _loginCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        confirmPassword: _confirmCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.login,
        arguments: {'registered': true},
      );
    } on ApiException catch (err) {
      if (mounted) {
        setState(() {
          _errors = err.errors;
          _serverError = err.message;
        });
      }
    } catch (err) {
      if (mounted) setState(() => _serverError = err.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _fieldError(String key) {
    final msg = _errors[key];
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        msg,
        style: const TextStyle(color: AppColors.error, fontSize: 12.5),
      ),
    );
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
                    const Text(
                      'Créer un compte',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.grey, fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    if (_serverError != null) AlertBanner.error(_serverError!),
                    const Text('Login',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    TextField(controller: _loginCtrl),
                    _fieldError('login'),
                    const SizedBox(height: 14),
                    const Text('Email',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _fieldError('email'),
                    const SizedBox(height: 14),
                    const Text('Mot de passe',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    TextField(controller: _passwordCtrl, obscureText: true),
                    _fieldError('password'),
                    const SizedBox(height: 14),
                    const Text('Confirmation du mot de passe',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _confirmCtrl,
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                    ),
                    _fieldError('confirmPassword'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child:
                          Text(_submitting ? 'Inscription...' : "S'inscrire"),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text(
                          'Déjà un compte ? ',
                          style: TextStyle(color: AppColors.grey, fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.login),
                          child: const Text(
                            'Se connecter',
                            style: TextStyle(
                              color: AppColors.green,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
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

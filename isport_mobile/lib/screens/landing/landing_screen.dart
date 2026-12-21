import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/state/auth_controller.dart';

/// Page d'accueil publique (miroir exact de `frontend/src/pages/Landing.jsx`).
/// Un utilisateur déjà connecté est renvoyé vers le tableau de bord.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  static const String _part1 = 'Organise et rejoins des matchs ';
  static const String _part2 = 'près de chez toi';
  static const int _fullLength = _part1.length + _part2.length;

  int _typed = 0;
  bool _cursorVisible = true;
  Timer? _startDelay;
  Timer? _typeTimer;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 450), (_) {
      if (mounted) setState(() => _cursorVisible = !_cursorVisible);
    });
    _startDelay = Timer(const Duration(milliseconds: 400), () {
      _typeTimer = Timer.periodic(const Duration(milliseconds: 55), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        if (_typed >= _fullLength) {
          t.cancel();
          return;
        }
        setState(() => _typed++);
      });
    });
  }

  @override
  void dispose() {
    _startDelay?.cancel();
    _typeTimer?.cancel();
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (!auth.loading && auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
        }
      });
    }

    final n1 = _typed.clamp(0, _part1.length);
    final n2 = (_typed - _part1.length).clamp(0, _part2.length);
    final typing = _typed < _fullLength;

    return Scaffold(
      backgroundColor: AppColors.dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/hero-bg.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: AppColors.dark),
          ),
          // Dégradé pour la lisibilité mobile (comme `@media (max-width: 820px)` dans landing.css)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xC0082017),
                  Color(0x30082017),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barre du haut
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'iSport',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mint,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.login),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              'Connexion',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.register),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 11,
                              ),
                            ),
                            child: const Text("S'inscrire"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Hero
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 72),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '🏆 Le sport entre particuliers',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                              color: Colors.white,
                            ),
                            children: [
                              TextSpan(text: _part1.substring(0, n1)),
                              if (typing && n2 == 0)
                                TextSpan(
                                  text: '|',
                                  style: TextStyle(
                                    color: _cursorVisible
                                        ? AppColors.mint
                                        : Colors.transparent,
                                  ),
                                ),
                              TextSpan(
                                text: _part2.substring(0, n2),
                                style: const TextStyle(color: AppColors.mint),
                              ),
                              if (typing && n2 > 0)
                                TextSpan(
                                  text: '|',
                                  style: TextStyle(
                                    color: _cursorVisible
                                        ? AppColors.mint
                                        : Colors.transparent,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Football, tennis, basket... trouve ton match et joue avec des joueurs de ta région.',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            height: 1.42,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

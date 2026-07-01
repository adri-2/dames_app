import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkExistingUser();
  }

  Future<void> _checkExistingUser() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('player_name');
    if (name != null && name.isNotEmpty && mounted) {
      context.go('/home', extra: name);
    }
  }

  Future<void> _onPlay() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Entre ton pseudo pour jouer');
      return;
    }
    if (name.length < 2) {
      setState(() => _error = 'Minimum 2 caractères');
      return;
    }
    if (name.length > 20) {
      setState(() => _error = 'Maximum 20 caractères');
      return;
    }

    setState(() { _isLoading = true; _error = null; });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_name', name);

    if (mounted) context.go('/home', extra: name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated background
          _buildBackground(),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Crown icon
                    _buildCrownIcon()
                        .animate()
                        .scale(begin: const Offset(0.5, 0.5), duration: 800.ms, curve: Curves.elasticOut)
                        .fadeIn(duration: 500.ms),

                    const SizedBox(height: 32),

                    // Title
                    Text(
                      'DAMES',
                      style: GoogleFonts.cinzel(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: AppColors.gold,
                        letterSpacing: 14,
                        shadows: [
                          Shadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 30),
                        ],
                      ),
                    )
                        .animate(delay: 200.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: -0.2, duration: 600.ms),

                    Text(
                      'FRANÇAISES',
                      style: GoogleFonts.cinzel(
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        color: AppColors.textSecondary,
                        letterSpacing: 10,
                      ),
                    )
                        .animate(delay: 400.ms)
                        .fadeIn(duration: 600.ms),

                    const SizedBox(height: 60),

                    // Divider
                    Row(
                      children: [
                        Expanded(child: Container(height: 1, color: AppColors.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'ENTREZ VOTRE PSEUDO',
                            style: GoogleFonts.cinzel(
                              fontSize: 10,
                              color: AppColors.textMuted,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        Expanded(child: Container(height: 1, color: AppColors.border)),
                      ],
                    )
                        .animate(delay: 600.ms)
                        .fadeIn(duration: 500.ms),

                    const SizedBox(height: 24),

                    // Input
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cinzel(
                        fontSize: 20,
                        color: AppColors.textPrimary,
                        letterSpacing: 3,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Votre nom...',
                        hintStyle: GoogleFonts.cinzel(
                          color: AppColors.textMuted,
                          letterSpacing: 3,
                        ),
                        errorText: _error,
                        errorStyle: GoogleFonts.raleway(color: AppColors.error),
                      ),
                      onSubmitted: (_) => _onPlay(),
                      onChanged: (_) => setState(() => _error = null),
                    )
                        .animate(delay: 700.ms)
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.3, duration: 500.ms),

                    const SizedBox(height: 32),

                    // Play button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onPlay,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: AppColors.background,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'JOUER',
                                style: GoogleFonts.cinzel(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 6,
                                  color: AppColors.background,
                                ),
                              ),
                      ),
                    )
                        .animate(delay: 900.ms)
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.3, duration: 500.ms, curve: Curves.easeOut),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrownIcon() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.goldLight.withOpacity(0.2),
            AppColors.gold.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: AppColors.gold.withOpacity(0.3), width: 1.5),
      ),
      child: Center(
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.military_tech_rounded, size: 36, color: AppColors.background),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.5,
          colors: [Color(0xFF14100A), AppColors.background],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

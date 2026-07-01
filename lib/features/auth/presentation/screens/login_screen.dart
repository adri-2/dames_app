import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../bloc/auth_bloc.dart';
import '../../../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthCheckRequested());
  }

  void _onPlay() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) {
      context.read<AuthBloc>().add(AuthLoginRequested(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go('/home', extra: state.player);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return Stack(
              children: [
                _buildBackground(),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildIcon()
                              .animate()
                              .scale(begin: const Offset(0.5, 0.5), duration: 800.ms, curve: Curves.elasticOut),

                          const SizedBox(height: 32),

                          Text('DAMES', style: Theme.of(context).textTheme.displayLarge)
                              .animate(delay: 200.ms).fadeIn(duration: 600.ms),

                          Text(
                            'FRANÇAISES',
                            style: GoogleFonts.cinzel(
                              fontSize: 12, color: AppColors.textSecondary, letterSpacing: 10,
                            ),
                          ).animate(delay: 400.ms).fadeIn(duration: 600.ms),

                          const SizedBox(height: 56),

                          _buildDivider()
                              .animate(delay: 600.ms).fadeIn(duration: 500.ms),

                          const SizedBox(height: 24),

                          // Error message
                          if (state is AuthError)
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                border: Border.all(color: AppColors.error.withOpacity(0.4)),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: AppColors.error, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.message,
                                      style: GoogleFonts.raleway(color: AppColors.error, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn().slideY(begin: -0.2),

                          // Input
                          TextField(
                            controller: _controller,
                            autofocus: true,
                            textAlign: TextAlign.center,
                            enabled: state is! AuthLoading,
                            style: GoogleFonts.cinzel(
                              fontSize: 20, color: AppColors.textPrimary, letterSpacing: 3,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Votre nom...',
                              hintStyle: GoogleFonts.cinzel(color: AppColors.textMuted, letterSpacing: 3),
                            ),
                            onSubmitted: (_) => _onPlay(),
                            onChanged: (_) {
                              if (state is AuthError) {
                                context.read<AuthBloc>().add(AuthCheckRequested());
                              }
                            },
                          ).animate(delay: 700.ms).fadeIn(duration: 500.ms).slideY(begin: 0.3, duration: 500.ms),

                          const SizedBox(height: 32),

                          // Play button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: state is AuthLoading ? null : _onPlay,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: AppColors.background,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                              child: state is AuthLoading
                                  ? const SizedBox(
                                      height: 22, width: 22,
                                      child: CircularProgressIndicator(
                                        color: AppColors.background, strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      'JOUER',
                                      style: GoogleFonts.cinzel(
                                        fontSize: 18, fontWeight: FontWeight.w900,
                                        letterSpacing: 6, color: AppColors.background,
                                      ),
                                    ),
                            ),
                          ).animate(delay: 900.ms).fadeIn(duration: 500.ms).slideY(begin: 0.3, duration: 500.ms, curve: Curves.easeOut),

                          const SizedBox(height: 16),

                          Text(
                            'Nouveau joueur ou compte existant',
                            style: GoogleFonts.raleway(
                              fontSize: 11, color: AppColors.textMuted,
                            ),
                          ).animate(delay: 1100.ms).fadeIn(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackground() => Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center, radius: 1.5,
            colors: [Color(0xFF14100A), AppColors.background],
          ),
        ),
      );

  Widget _buildIcon() => Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
          ),
          boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.5), blurRadius: 24, spreadRadius: 4)],
        ),
        child: const Icon(Icons.military_tech_rounded, size: 50, color: AppColors.background),
      );

  Widget _buildDivider() => Row(
        children: [
          Expanded(child: Container(height: 1, color: AppColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('ENTREZ VOTRE PSEUDO',
                style: GoogleFonts.cinzel(fontSize: 10, color: AppColors.textMuted, letterSpacing: 2)),
          ),
          Expanded(child: Container(height: 1, color: AppColors.border)),
        ],
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../cliente/cliente_home_screen.dart';
import '../cadete/cadete_home_screen.dart';
import '../comercio/comercio_home_screen.dart';
import '../admin/admin_home_screen.dart';
import '../../widgets/motito_animada.dart';
import '../../widgets/entrada_suave.dart';
class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.light,
      body: Column(
        children: [
          // 1. HEADER HERO OSCURO CON LOGO traeme.ar Y MOTITO
          Container(
            width: double.infinity,
            color: AppTheme.dark,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 28,
              left: 24,
              right: 24,
              bottom: 30,
            ),
            child: Column(
              children: [
               const MotitoAnimada(),
                  
                 
                const SizedBox(height: 16),

                // LOGO traeme.ar
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.6,
                    ),
                    children: [
                      TextSpan(
                        text: 'traeme',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: '.ar',
                        style: TextStyle(color: AppTheme.lime),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'VOS PEDÍS. NOSOTROS LO TRAEMOS.',
                  style: TextStyle(
                    color: AppTheme.lime,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on, color: AppTheme.lime, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Villa Berthet, Chaco',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. SELECTOR DE PERFILES
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              children: [
                const Text(
                  '¿Cómo querés ingresar?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Elegí tu perfil para usar traeme.ar.',
                  style: TextStyle(fontSize: 13.5, color: AppTheme.gray),
                ),
                const SizedBox(height: 18),
EntradaSuave(
  delayMs: 100, // En la segunda ponés 200, en la tercera 300, en la cuarta 400
               child: _RoleCard(
                  emoji: '🛒',
                  title: 'Soy Vecino',
                  subtitle: 'Comercios, Farmacia y Mandado Libre',
                  badge: 'Principal',
                  badgeColor: AppTheme.lime,
                  badgeTextColor: AppTheme.dark,
                  iconBg: AppTheme.highlightBg,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ClienteHomeScreen(),
                      ),
                    );
              
                  },
                  
                ),
                ),
                const SizedBox(height: 12),
EntradaSuave(
  delayMs: 200, // 200 en la segunda, 300 en la tercera, 400 en la cuarta
   
          child: _RoleCard(
                  emoji: '🛵',
                  title: 'Soy Cadete (Moto)',
                  subtitle: 'Radar GPS, Billetera Híbrida y papeles',
                  badge: '80% envío',
                  badgeColor: AppTheme.green.withValues(alpha: 0.14),
                  badgeTextColor: AppTheme.dark,
                  iconBg: const Color(0xFFEAF6F1),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CadeteHomeScreen(),
                      ),
                    );
                  },
                ),
                ),
                const SizedBox(height: 12),
EntradaSuave(
  delayMs: 300,
               child: _RoleCard(
                  emoji: '🍔',
                  title: 'Soy Comercio',
                  subtitle: 'Pedidos entrantes, plantillas y stock real',
                  badge: 'Locales',
                  badgeColor: AppTheme.light,
                  badgeTextColor: AppTheme.gray,
                  iconBg: AppTheme.light,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ComercioHomeScreen(),
                      ),
                    );
                  },
                ),
                ),
                const SizedBox(height: 12),

                EntradaSuave(
                  delayMs: 400,
                  child: _RoleCard(
                    emoji: '🛡️',
                    title: 'Administrador',
                    subtitle: 'Aprobar pagos, cadetes y ver comisiones',
                    badge: 'Control',
                    badgeColor: AppTheme.dark.withValues(alpha: 0.08),
                  badgeTextColor: AppTheme.dark,
                  iconBg: AppTheme.light,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminHomeScreen(),
                      ),
                    );
                  },
                ),

                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    '© 2026 traeme.ar • Tu delivery de confianza',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.gray,
                      fontWeight: FontWeight.w500,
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

class _RoleCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final Color badgeTextColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: AppTheme.dark.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.dark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: badgeTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.gray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppTheme.green,
            ),
          ],
        ),
      ),
    );
  }
}
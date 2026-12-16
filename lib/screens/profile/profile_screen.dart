import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final demo = ref.watch(demoModeProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.navy,
                    child: Text(
                      (user?.fullName.isNotEmpty == true ? user!.fullName[0] : 'G').toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.fullName ?? 'Guest', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
                        const SizedBox(height: 4),
                        Text(user?.email ?? 'Not signed in', style: const TextStyle(color: AppColors.muted)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: demo ? const Color(0xFFEFF6FF) : const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            demo ? 'Demo mode (local)' : 'Connected to Supabase',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: demo ? const Color(0xFF1D4ED8) : const Color(0xFF047857)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Account', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.muted)),
            const SizedBox(height: 10),
            _Tile(icon: Icons.receipt_long_outlined, label: 'My Orders', onTap: () => context.push('/orders')),
            _Tile(icon: Icons.location_on_outlined, label: 'Delivery Address', onTap: () => _info(context, 'Delivery address is collected at checkout in this demo.')),
            _Tile(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () => _info(context, 'MyShop demo app. For support, contact the project owner.')),
            _Tile(icon: Icons.info_outline_rounded, label: 'About MyShop', onTap: () => _about(context, demo)),
            const SizedBox(height: 20),
            if (user == null) ...[
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () => context.push('/login'), child: const Text('Log In'))),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, height: 50, child: OutlinedButton(onPressed: () => context.push('/signup'), child: const Text('Create Account'))),
            ] else ...[
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).signOut();
                    ref.invalidate(ordersProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signed out'), behavior: SnackBarBehavior.floating));
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
                  label: const Text('Log Out', style: TextStyle(color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
                ),
              ),
            ],
            const SizedBox(height: 30),
            const Center(child: Text('MyShop v1.0.0', style: TextStyle(color: AppColors.muted, fontSize: 12))),
          ],
        ),
      ),
    );
  }

  static void _info(BuildContext context, String msg) {
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(content: Text(msg), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
  }

  static void _about(BuildContext context, bool demo) {
    showAboutDialog(
      context: context,
      applicationName: 'MyShop',
      applicationVersion: '1.0.0',
      applicationIcon: Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('M', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 24)))),
      children: [Text(demo ? 'Running in local demo mode. Connect Supabase via .env for live backend.' : 'Connected to Supabase backend.')],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.navy),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.navy)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

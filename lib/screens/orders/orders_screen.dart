import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/formatters.dart';
import '../../providers/app_providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: user == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 72, color: AppColors.muted.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    const Text('Sign in to view orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
                    const SizedBox(height: 8),
                    const Text('Your order history will appear here after you log in.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 20),
                    ElevatedButton(onPressed: () => context.push('/login'), child: const Text('Log In')),
                  ],
                ),
              ),
            )
          : orders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 72, color: AppColors.muted.withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        const Text('No orders yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
                        const SizedBox(height: 8),
                        const Text('Your placed orders will show up here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => ref.read(ordersProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text('Order #${o.id.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy))),
                                _StatusChip(status: o.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(Formatters.date(o.createdAt), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            const SizedBox(height: 10),
                            ...o.items.take(3).map((it) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('• ${it.name} x${it.quantity}', style: const TextStyle(color: AppColors.navy, fontSize: 13)),
                                )),
                            if (o.items.length > 3)
                              Text('+ ${o.items.length - 3} more items', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${o.items.fold<int>(0, (s, e) => s + e.quantity)} item(s)', style: const TextStyle(color: AppColors.muted)),
                                Text(Formatters.rwf(o.totalAmount), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.orange, fontSize: 16)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    Color bg;
    Color fg;
    if (s == 'delivered' || s == 'completed') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
    } else if (s == 'cancelled') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFF991B1B);
    } else {
      bg = const Color(0xFFFFF7ED);
      fg = const Color(0xFF9A3412);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

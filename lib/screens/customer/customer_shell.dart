import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/api_client.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../widgets/logo.dart';
import '../../widgets/money.dart';
import 'order_tracking_screen.dart';

class CustomerShell extends ConsumerStatefulWidget {
  const CustomerShell({super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(apiProvider);
    final pages = [
      _BrowseTab(api: api),
      _OrdersTab(api: api),
      const _AccountTab(),
    ];
    return Scaffold(
      appBar: AppBar(title: const VendraWordmark(size: 26)),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Browse'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

class _BrowseTab extends StatefulWidget {
  const _BrowseTab({required this.api});
  final ApiClient api;
  @override
  State<_BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<_BrowseTab> {
  late Future<List<dynamic>> _future = widget.api.products();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => setState(() => _future = widget.api.products()),
      child: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorView(message: '${snap.error}', onRetry: () => setState(() => _future = widget.api.products()));
          }
          final products = snap.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('No products yet'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 0.72,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) => _ProductCard(product: products[i] as Map<String, dynamic>, api: widget.api),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.api});
  final Map<String, dynamic> product;
  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          try {
            await api.addToCart(product['id'] as String);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Added ${product['name']} to cart')),
              );
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not add to cart')),
              );
            }
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: (product['imageUrl'] as String?) ?? '',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: VendraTokens.n100),
                errorWidget: (_, __, ___) => Container(color: VendraTokens.n100, child: const Icon(Icons.image_outlined)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((product['shopName'] as String?) ?? '',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: VendraTokens.n500)),
                  Text((product['name'] as String?) ?? '',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(money(product['price']),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: VendraTokens.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersTab extends StatefulWidget {
  const _OrdersTab({required this.api});
  final ApiClient api;
  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  late Future<List<dynamic>> _future = widget.api.myOrders();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => setState(() => _future = widget.api.myOrders()),
      child: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorView(message: '${snap.error}', onRetry: () => setState(() => _future = widget.api.myOrders()));
          }
          final orders = snap.data ?? [];
          if (orders.isEmpty) return const Center(child: Text('No orders yet'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final o = orders[i] as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text('Order ${o['id']}', maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${(o['subOrders'] as List?)?.length ?? 0} shop(s) · ${o['status']}'),
                  trailing: Text(money(o['total']), style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(orderId: o['id'] as String),
                  )),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AccountTab extends ConsumerWidget {
  const _AccountTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final role = ref.watch(roleProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Center(child: CircleAvatar(radius: 36, backgroundColor: VendraTokens.primary, child: Text((role ?? 'u')[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 28)))),
        const SizedBox(height: 12),
        Center(child: Text(session?.user.email ?? '', style: const TextStyle(fontWeight: FontWeight.w600))),
        Center(child: Text('Role: ${role ?? '-'}', style: const TextStyle(color: VendraTokens.n500))),
        const SizedBox(height: 24),
        FilledButton.tonal(
          onPressed: () => Supabase.instance.client.auth.signOut(),
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 40, color: VendraTokens.n400),
          const SizedBox(height: 8),
          Padding(padding: const EdgeInsets.all(16), child: Text(message, textAlign: TextAlign.center)),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

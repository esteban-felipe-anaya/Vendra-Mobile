import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../widgets/money.dart';

/// Live order tracking — polls the order every 4s and renders sub-order status +
/// the courier position on a map (flutter_map). Backend pushes courier_locations
/// via Realtime; here we poll for cross-platform simplicity.
class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  Map<String, dynamic>? _order;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final o = await ref.read(apiProvider).order(widget.orderId);
      if (mounted) setState(() => _order = o);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  LatLng? _courierPos(List<dynamic> subOrders) {
    for (final s in subOrders) {
      final d = (s as Map)['delivery'] as Map?;
      final loc = d?['lastLocation'] as Map?;
      if (loc != null && loc['lat'] != null && loc['lng'] != null) {
        return LatLng((loc['lat'] as num).toDouble(), (loc['lng'] as num).toDouble());
      }
    }
    return null;
  }

  LatLng? _dropoff(List<dynamic> subOrders) {
    for (final s in subOrders) {
      final d = (s as Map)['delivery'] as Map?;
      if (d?['dropoffLat'] != null && d?['dropoffLng'] != null) {
        return LatLng((d!['dropoffLat'] as num).toDouble(), (d['dropoffLng'] as num).toDouble());
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    return Scaffold(
      appBar: AppBar(title: const Text('Track order')),
      body: order == null
          ? Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!))
          : _buildBody(order),
    );
  }

  Widget _buildBody(Map<String, dynamic> order) {
    final subOrders = (order['subOrders'] as List?) ?? [];
    final courier = _courierPos(subOrders);
    final dropoff = _dropoff(subOrders);
    final center = courier ?? dropoff ?? const LatLng(40.7233, -74.0030);

    return ListView(
      children: [
        SizedBox(
          height: 240,
          child: FlutterMap(
            options: MapOptions(initialCenter: center, initialZoom: 14),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'io.vendra.app',
              ),
              MarkerLayer(markers: [
                if (dropoff != null)
                  Marker(point: dropoff, width: 40, height: 40, child: const Icon(Icons.home, color: VendraTokens.primary, size: 32)),
                if (courier != null)
                  Marker(point: courier, width: 44, height: 44, child: const Icon(Icons.delivery_dining, color: VendraTokens.emerald, size: 36)),
              ]),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order ${order['id']}', style: Theme.of(context).textTheme.titleMedium),
              Text('Total ${money(order['total'])} · ${order['status']}',
                  style: const TextStyle(color: VendraTokens.n500)),
              const SizedBox(height: 16),
              for (final s in subOrders) _SubOrderTile(sub: s as Map<String, dynamic>),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubOrderTile extends StatelessWidget {
  const _SubOrderTile({required this.sub});
  final Map<String, dynamic> sub;

  @override
  Widget build(BuildContext context) {
    final status = sub['status'] as String? ?? 'placed';
    final items = (sub['items'] as List?) ?? [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(sub['shopName'] as String? ?? 'Shop', style: const TextStyle(fontWeight: FontWeight.w700))),
                Chip(
                  label: Text(VendraTokens.statusLabel(status)),
                  backgroundColor: VendraTokens.statusColor(status).withValues(alpha: 0.14),
                  labelStyle: TextStyle(color: VendraTokens.statusColor(status), fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final it in items)
              Text('${(it as Map)['quantity']}× ${it['name']}',
                  style: const TextStyle(color: VendraTokens.n500, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

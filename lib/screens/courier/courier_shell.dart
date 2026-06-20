import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/api_client.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../widgets/logo.dart';
import '../../widgets/money.dart';

/// Courier mode: availability toggle, incoming dispatch offers (first-accept-wins),
/// and the active delivery flow (picked_up → on_the_way → delivered) with a map.
class CourierShell extends ConsumerStatefulWidget {
  const CourierShell({super.key});

  @override
  ConsumerState<CourierShell> createState() => _CourierShellState();
}

class _CourierShellState extends ConsumerState<CourierShell> {
  bool _available = false;
  bool _busy = false;
  late Future<List<dynamic>> _offers;
  late Future<List<dynamic>> _deliveries;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    final api = ref.read(apiProvider);
    _offers = api.offers().catchError((_) => <dynamic>[]);
    _deliveries = api.courierDeliveries().catchError((_) => <dynamic>[]);
  }

  Future<void> _toggle(bool v) async {
    setState(() => _busy = true);
    try {
      await ref.read(apiProvider).setAvailability(v ? 'available' : 'offline');
      setState(() {
        _available = v;
        _refresh();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(apiProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [VendraMark(size: 24), SizedBox(width: 8), Text('Courier')]),
        actions: [
          IconButton(
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(_refresh),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: _available ? VendraTokens.emerald.withValues(alpha: 0.1) : null,
              child: SwitchListTile(
                value: _available,
                onChanged: _busy ? null : _toggle,
                title: Text(_available ? 'You are available' : 'Go online to receive offers',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(_available ? 'Listening for dispatch offers' : 'Currently offline'),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Active deliveries', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            _DeliveriesSection(future: _deliveries, api: api, onChanged: () => setState(_refresh)),
            const SizedBox(height: 16),
            const Text('Offers', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            _OffersSection(future: _offers, api: api, onChanged: () => setState(_refresh)),
          ],
        ),
      ),
    );
  }
}

class _OffersSection extends StatelessWidget {
  const _OffersSection({required this.future, required this.api, required this.onChanged});
  final Future<List<dynamic>> future;
  final ApiClient api;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
        }
        final offers = snap.data ?? [];
        if (offers.isEmpty) {
          return const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No offers right now. Stay available!')));
        }
        return Column(
          children: offers.map((o) {
            final d = o as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: VendraTokens.primaryLighter, child: Icon(Icons.local_shipping, color: VendraTokens.primary)),
                title: Text('Pickup: ${d['pickupLabel'] ?? 'Shop'}'),
                subtitle: Text('Fee ${money(d['courierFee'])} → ${d['dropoffLabel'] ?? 'Customer'}'),
                trailing: FilledButton(
                  onPressed: () async {
                    try {
                      await api.acceptOffer(d['id'] as String);
                      onChanged();
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Offer already taken')));
                        onChanged();
                      }
                    }
                  },
                  child: const Text('Accept'),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _DeliveriesSection extends StatelessWidget {
  const _DeliveriesSection({required this.future, required this.api, required this.onChanged});
  final Future<List<dynamic>> future;
  final ApiClient api;
  final VoidCallback onChanged;

  static const _next = {
    'assigned': 'picked_up',
    'picked_up': 'on_the_way',
    'on_the_way': 'delivered',
  };

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snap) {
        final all = snap.data ?? [];
        final active = all.where((d) => (d as Map)['status'] != 'delivered' && d['status'] != 'cancelled' && d['courierId'] != null).toList();
        if (active.isEmpty) {
          return const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No active delivery.')));
        }
        return Column(
          children: active.map((d) {
            final del = d as Map<String, dynamic>;
            final status = del['status'] as String? ?? 'assigned';
            final to = _next[status];
            final lat = (del['dropoffLat'] as num?)?.toDouble() ?? 40.7233;
            final lng = (del['dropoffLng'] as num?)?.toDouble() ?? -74.0030;
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SizedBox(
                    height: 160,
                    child: FlutterMap(
                      options: MapOptions(initialCenter: LatLng(lat, lng), initialZoom: 14),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'io.vendra.app',
                        ),
                        MarkerLayer(markers: [
                          Marker(point: LatLng(lat, lng), child: const Icon(Icons.home, color: VendraTokens.primary)),
                        ]),
                      ],
                    ),
                  ),
                  ListTile(
                    title: Text('${del['pickupLabel'] ?? 'Pickup'} → ${del['dropoffLabel'] ?? 'Dropoff'}'),
                    subtitle: Text('Status: ${VendraTokens.statusLabel(status)} · Fee ${money(del['courierFee'])}'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            await api.postLocation(del['id'] as String, lat, lng);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location sent')));
                            }
                          },
                          icon: const Icon(Icons.my_location, size: 18),
                          label: const Text('Send location'),
                        ),
                        const Spacer(),
                        if (to != null)
                          FilledButton(
                            onPressed: () async {
                              await api.advanceDelivery(del['id'] as String, to);
                              onChanged();
                            },
                            child: Text(VendraTokens.statusLabel(to)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

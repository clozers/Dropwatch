import 'dart:async';
import 'package:flutter/material.dart';
import 'data.dart';
import 'design.dart';
import 'editor.dart';
import 'hub_page.dart';
import 'night_cards.dart';

class NightPage extends StatefulWidget {
  const NightPage(this.store, {super.key});
  final Store store;
  @override
  State<NightPage> createState() => _NightPageState();
}

class _NightPageState extends State<NightPage> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> edit(Rotation? record, {bool photo = false}) async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => Editor(widget.store, night: true, record: record, startWithPhoto: photo),
    ));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final store = widget.store;
    final record = store.current(now, night: true);
    final photo = record?.photo;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Night Market', style: display(40)),
        const SizedBox(height: 12),
        if (record == null) ...[
          const Icon(Icons.nights_stay_outlined, size: 64, color: acid),
          const SizedBox(height: 20),
          const Text('Buka kartu di game, lalu impor screenshot untuk membaca hingga enam nama skin. Ketuk setiap nama untuk mengisi harga awal dan harga diskon.'),
          const SizedBox(height: 20),
        ] else ...[
          Text('Berakhir dalam ${marketTime(record.expires.difference(now))}',
              style: const TextStyle(color: acid)),
          if (record.offers.isNotEmpty)
            NightCards(store, record.offers, key: ObjectKey(record)),
          if (photo != null)
            TextButton.icon(
              onPressed: () => photoViewer(context, store.photoPath(photo)),
              icon: const Icon(Icons.photo_outlined),
              label: const Text('Lihat screenshot'),
            ),
          const SizedBox(height: 16),
        ],
        FilledButton.icon(
          onPressed: () => edit(record, photo: record == null),
          icon: Icon(record == null ? Icons.add_photo_alternate_outlined : Icons.edit_outlined),
          label: Text(record == null ? 'Impor screenshot' : 'Edit Night Market'),
        ),
        if (record == null)
          TextButton(onPressed: () => edit(null), child: const Text('Pilih skin dari katalog')),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => HubPage(store, focusNight: true),
          )),
          icon: const Icon(Icons.sync),
          label: const Text('Cek lewat Valoranthub'),
        ),
      ],
    );
  }
}

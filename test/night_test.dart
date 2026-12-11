import 'dart:io';
import 'package:dropwatch/data.dart';
import 'package:dropwatch/hub_api.dart';
import 'package:dropwatch/night_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 11);
  final skins = List.generate(6, (i) => Skin('id$i', 'Skin $i', 'Test', ''));
  test('OCR dan riwayat memisahkan kedua jenis toko', () {
    final text = skins.map((s) => s.name).join('\n');
    expect(matchText(text, skins), hasLength(4));
    expect(matchText(text, skins, limit: 6), hasLength(6));
    final end = now.add(const Duration(days: 8));
    final night = Rotation('n', now, end, [Offer(skins.first, 750, 1000)], null, night: true);
    final day = Rotation('d', now, end, [], null);
    final store = Store(Directory.systemTemp)
      ..history = [Rotation.fromJson(night.toJson()), Rotation.fromJson(day.toJson())];
    expect(store.current(now)?.id, 'd');
    expect(store.current(now, night: true)?.offers.single.percent, 25);
    expect(store.current(end, night: true), isNull);
  });

  test('BonusStore memetakan UUID level, harga VP, dan durasi acara', () {
    const currency = '85ad13f7-3d1b-5128-9eb2-7cd8ee0b5741';
    final body = {
      'store': {
        'BonusStore': {
          'BonusStoreRemainingDurationInSeconds': 172800,
          'BonusStoreOffers': [
            {
              'Offer': {'OfferID': 'level', 'Cost': {currency: 1000}},
              'DiscountCosts': {currency: 800},
              'DiscountPercent': 20,
            },
          ],
        },
      },
    };
    final market = HubMarket.parse(body, skins, {'level': 'id0'}, now)!;
    expect(market.offers.single.skin, skins.first);
    expect(market.offers.single.vp, 800);
    expect(market.offers.single.original, 1000);
    expect(marketTime(market.expiry!.difference(now)), '2 hari 00:00:00');
    expect(HubMarket.parse({'offers': []}, skins, {}, now), isNull);
  });

  testWidgets('Kartu dapat dibuka dan ditutup', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: NightCards(Store(Directory.systemTemp), [Offer(skins.first, 800, 1000)]),
    )));
    expect(find.text('Skin 0'), findsNothing);
    await tester.tap(find.text('Ketuk untuk buka'));
    await tester.pumpAndSettle();
    expect(find.text('Skin 0'), findsOneWidget);
    expect(find.text('−20%'), findsOneWidget);
    await tester.tap(find.text('Tutup semua'));
    await tester.pumpAndSettle();
    expect(find.text('Skin 0'), findsNothing);
  });
}

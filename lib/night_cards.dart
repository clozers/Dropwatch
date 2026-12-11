import 'package:flutter/material.dart';
import 'data.dart';
import 'design.dart';

class NightCards extends StatefulWidget {
  const NightCards(this.store, this.offers, {super.key});
  final Store store;
  final List<Offer> offers;

  @override
  State<NightCards> createState() => _NightCardsState();
}

class _NightCardsState extends State<NightCards> {
  final opened = <int>{};

  @override
  Widget build(BuildContext context) {
    final offers = widget.offers;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() {
              if (opened.length == offers.length) {
                opened.clear();
              } else {
                opened.addAll(offers.asMap().keys);
              }
            }),
            icon: const Icon(Icons.style_outlined),
            label: Text(opened.length == offers.length ? 'Tutup semua' : 'Buka semua'),
          ),
        ),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth >= 520 ? 3 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < offers.length; i++)
                SizedBox(width: width, child: card(context, i, offers[i])),
            ],
          );
        }),
      ],
    );
  }

  Widget card(BuildContext context, int index, Offer offer) {
    final visible = opened.contains(index);
    final skin = offer.skin;
    final color = [const Color(0xff6444be), const Color(0xff215f79),
      const Color(0xff973f69)][index % 3];
    return Material(
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      color: panel,
      child: InkWell(
        onTap: () {
          if (visible) {
            details(context, widget.store, skin);
          } else {
            setState(() => opened.add(index));
          }
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: visible
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (offer.percent != null)
                        Text('−${offer.percent}%', style: label(acid)),
                      SizedBox(height: 76, child: Art(widget.store, skin)),
                      Text(skin.name, style: display(20), maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      if (offer.original != null)
                        Text('${vp(offer.original!)} VP', style: const TextStyle(
                          decoration: TextDecoration.lineThrough, color: fog,
                        )),
                      Text(offer.vp == null ? 'Harga belum diisi' : '${vp(offer.vp!)} VP',
                          style: display(20, color: acid)),
                    ],
                  ),
                )
              : Semantics(
                  label: 'Buka kartu ${index + 1}',
                  child: Container(
                    height: 192,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, panel],
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.nights_stay_outlined, size: 46),
                        SizedBox(height: 20),
                        Text('Ketuk untuk buka', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

String marketTime(Duration remaining) {
  if (remaining.inDays < 1) return leftTime(remaining);
  return '${remaining.inDays} hari ${leftTime(remaining - Duration(days: remaining.inDays))}';
}

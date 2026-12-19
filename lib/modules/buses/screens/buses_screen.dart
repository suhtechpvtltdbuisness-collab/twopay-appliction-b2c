import 'package:flutter/material.dart';
import '../../../data/demo_data.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';

class BusesScreen extends StatefulWidget {
  const BusesScreen({super.key});

  @override
  State<BusesScreen> createState() => _BusesScreenState();
}

class _BusesScreenState extends State<BusesScreen> {
  String? _seat;
  String? _boarding;

  Future<void> _pickBoarding() async {
    final v = await pickOption(context, 'Select boarding point', boardingPoints);
    if (v != null) setState(() => _boarding = v);
  }

  void _continue() {
    if (_seat == null) return showMessage(context, 'Select a seat');
    if (_boarding == null) return showMessage(context, 'Select a boarding point');
    Navigator.pushNamed(context, AppRoutes.review, arguments: busOrder(_boarding!, _seat!));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    Widget seat(String id) {
      final booked = busSeatsBooked.contains(id);
      final chosen = _seat == id;
      final grey = c.surface == Colors.white ? const Color(0xFFD8DDDB) : const Color(0xFF38433E);
      return Semantics(
        button: !booked,
        selected: chosen,
        child: Tap(
          onTap: booked ? null : () => setState(() => _seat = chosen ? null : id),
          color: chosen ? c.green : booked ? grey : c.greenSoft,
          radius: 10,
          child: SizedBox(
            width: 56,
            height: 48,
            child: Center(child: Text(id, style: ts(13, w6, chosen ? Colors.white : booked ? c.mutedGreen : c.green))),
          ),
        ),
      );
    }

    Widget box(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.card, border: Border.all(color: c.greenLine), borderRadius: BorderRadius.circular(14)),
      child: child,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 34, 0),
              child: Row(
                children: [
                  const PaleBackButton(),
                  const SizedBox(width: 17),
                  Expanded(child: Text('TRAVEL', style: ts(10, w7, c.green, spacing: 1.6))),
                  const SquareIcon(TpIcons.bus),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 58, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bus seats', style: ts(30, w7, c.inkGreen, height: 1.25)),
                  const SizedBox(height: 4),
                  Text('Select your seat', style: ts(14, w4, c.mutedGreen)),
                ],
              ),
            ),
            Container(height: 1, color: c.greenLine),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  box(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lower deck', style: ts(15, w6, c.inkGreen)),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            children: [
                              for (var row = 0; row < 3; row++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      for (var col = 1; col <= 4; col++)
                                        Padding(padding: const EdgeInsets.only(right: 12), child: seat('L${row * 4 + col}')),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  box(Text('Green: Available   •   Grey: Booked', style: ts(14, w6, c.inkGreen))),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Tap(
                      onTap: _pickBoarding,
                      color: c.card,
                      border: c.greenLine,
                      padding: const EdgeInsets.all(11),
                      child: Row(
                        children: [
                          const SquareIcon(TpIcons.bus, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Boarding point', style: ts(12, w6, c.mutedGreen)),
                                const SizedBox(height: 4),
                                Text(_boarding ?? 'Select boarding point', style: ts(15, w5, c.inkGreen)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TpButton('Continue', kind: ButtonKind.green, onTap: _continue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

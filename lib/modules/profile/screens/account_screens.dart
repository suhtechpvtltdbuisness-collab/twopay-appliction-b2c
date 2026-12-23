import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../history/screens/history_screen.dart';

class PersonalDetailsScreen extends ConsumerWidget {
  const PersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'Personal details',
    subtitle: 'Your profile information.',
    children: asyncList(
      ref.watch(profileProvider),
      onRetry: () => ref.invalidate(profileProvider),
      data: (user) => [_ProfileForm(user)],
    ),
  );
}

class _ProfileForm extends ConsumerStatefulWidget {
  final User user;
  const _ProfileForm(this.user);

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late String _first = widget.user.firstName;
  late String _last = widget.user.lastName;
  late String _email = widget.user.email;
  bool _loading = false;

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_first.isEmpty || _last.isEmpty) return showMessage(context, 'Enter your first and last name');
    if (_email.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email)) {
      return showMessage(context, 'Enter a valid email address');
    }
    setState(() => _loading = true);
    await attempt(context, () async {
      await ref.read(repositoryProvider).updateProfile(firstName: _first, lastName: _last, email: _email);
      if (mounted) showMessage(context, 'Profile saved');
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget field(String label, String value, ValueChanged<String> onChanged, [TextInputType keyboard = TextInputType.name]) => InputCard(
      key: ValueKey(label),
      label: label,
      initial: value,
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field('FIRST NAME', _first, (v) => _first = v),
        field('LAST NAME', _last, (v) => _last = v),
        field('EMAIL', _email, (v) => _email = v, TextInputType.emailAddress),
        InfoCard(label: 'MOBILE', value: widget.user.mobile, note: 'Verified · cannot be changed here'),
        const SizedBox(height: 10),
        TpButton('Save', loading: _loading, onTap: _save),
        const SizedBox(height: 12),
        TpButton('Back to profile', kind: ButtonKind.mint, onTap: () => goBack(context)),
      ],
    );
  }
}

/// No Figma screen was provided; follows the navy layout.
class KycScreen extends StatelessWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'KYC (retailers)',
    subtitle: 'Verification for retailer accounts.',
    children: [
      const InfoCard(label: 'STATUS', value: 'Not required', note: 'Customer accounts need no KYC'),
      const SizedBox(height: 10),
      TpButton('Back to profile', onTap: () => goBack(context)),
    ],
  );
}

/// The API stores no billers, so past bill payments are listed instead.
class SavedBillersScreen extends ConsumerWidget {
  const SavedBillersScreen({super.key});

  static const _filter = (type: 'BILL', view: '');

  @override
  Widget build(BuildContext context, WidgetRef ref) => NavyPage(
    kicker: 'ACCOUNT',
    title: 'My bill payments',
    subtitle: 'Tap a payment to see its receipt.',
    children: asyncList(
      ref.watch(ordersProvider(_filter)),
      onRetry: () => ref.invalidate(ordersProvider(_filter)),
      data: (orders) => [
        if (orders.isEmpty) Text('No bill payments yet.', style: ts(13, w6, context.c.muted)),
        for (final o in orders) OrderRow(o),
      ],
    ),
  );
}

class SavedPassengersScreen extends ConsumerStatefulWidget {
  const SavedPassengersScreen({super.key});

  @override
  ConsumerState<SavedPassengersScreen> createState() => _SavedPassengersScreenState();
}

class _SavedPassengersScreenState extends ConsumerState<SavedPassengersScreen> {
  String _name = '', _age = '', _gender = '';
  bool _loading = false;

  /// Clears the fields after a save.
  int _saved = 0;

  Future<void> _add() async {
    FocusScope.of(context).unfocus();
    final age = int.tryParse(_age);
    if (_name.isEmpty) return showMessage(context, 'Enter the name');
    if (age == null || age < 0 || age > 120) return showMessage(context, 'Enter a valid age');
    if (_gender.isEmpty) return showMessage(context, 'Choose the gender');
    setState(() => _loading = true);
    await attempt(context, () async {
      await ref.read(repositoryProvider).savePassenger(name: _name, age: age, gender: _gender);
      ref.invalidate(savedPassengersProvider);
      _name = _age = _gender = '';
      _saved++;
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget field(String label, ValueChanged<String> onChanged, TextInputType keyboard) => InputCard(
      key: ValueKey('$label-$_saved'),
      label: label,
      initial: '',
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );
    return NavyPage(
      kicker: 'ACCOUNT',
      title: 'Saved passengers',
      subtitle: 'Save details to book faster.',
      children: [
        ...asyncList(
          ref.watch(savedPassengersProvider),
          onRetry: () => ref.invalidate(savedPassengersProvider),
          data: (list) => [
            if (list.isEmpty) Text('No saved passengers yet.', style: ts(13, w6, c.muted)),
            for (final p in list)
              InfoCard(
                label: '${p.age} years · ${sentence(p.gender)}'.toUpperCase(),
                value: p.name,
                note: 'Tap to delete',
                onTap: () async {
                  final v = await pickOption(context, 'Delete ${p.name}?', const ['Delete', 'Keep']);
                  if (v != 'Delete' || !context.mounted) return;
                  await attempt(context, () async {
                    await ref.read(repositoryProvider).deletePassenger(p.id);
                    ref.invalidate(savedPassengersProvider);
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        field('FULL NAME', (v) => _name = v, TextInputType.name),
        field('AGE', (v) => _age = v, TextInputType.number),
        InfoCard(
          label: 'GENDER',
          value: _gender.isEmpty ? 'Select gender' : sentence(_gender),
          onTap: () async {
            final v = await pickOption(context, 'Select gender', genders);
            if (v != null) setState(() => _gender = v.toUpperCase());
          },
        ),
        TpButton('Save passenger', loading: _loading, onTap: _add),
      ],
    );
  }
}

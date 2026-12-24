import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../history/screens/history_screen.dart';
import '../../../constants/app_defaults.dart';
import '../../orders/providers/orders_provider.dart';
import '../providers/profile_provider.dart';
import '../../auth/models/user.dart';
import '../providers/passenger_form_provider.dart';
import '../providers/profile_form_provider.dart';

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
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final loading = ref.watch(profileFormProvider(widget.user));
    final form = ref.read(profileFormProvider(widget.user).notifier);
    Widget field(String label, String hint, String value, ValueChanged<String> onChanged, [TextInputType keyboard = TextInputType.name]) => InputCard(
      key: ValueKey(label),
      label: label,
      hint: hint,
      initial: value,
      keyboard: keyboard,
      onChanged: onChanged,
      labelStyle: ts(10, w7, c.teal),
      valueStyle: ts(16, w7, c.ink),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field('FIRST NAME', 'Rahul', form.first, (v) => form.first = v),
        field('LAST NAME', 'Sharma', form.last, (v) => form.last = v),
        field('EMAIL', 'rahul@example.com', form.email, (v) => form.email = v, TextInputType.emailAddress),
        InfoCard(label: 'MOBILE', value: widget.user.mobile, note: 'Verified · cannot be changed here'),
        const SizedBox(height: 10),
        TpButton('Save', loading: loading, onTap: form.save),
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
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = ref.watch(passengerFormProvider);
    final form = ref.read(passengerFormProvider.notifier);
    Widget field(String label, String hint, ValueChanged<String> onChanged, TextInputType keyboard) => InputCard(
      key: ValueKey('$label-${state.saved}'),
      label: label,
      hint: hint,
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
                onTap: () => form.delete(p),
              ),
          ],
        ),
        const SizedBox(height: 16),
        field('FULL NAME', 'Rahul Sharma', (v) => form.name = v, TextInputType.name),
        field('AGE', '28', (v) => form.age = v, TextInputType.number),
        InfoCard(
          label: 'GENDER',
          value: state.gender.isEmpty ? 'Select gender' : sentence(state.gender),
          placeholder: state.gender.isEmpty,
          onTap: () async {
            final v = await pickOption(context, 'Select gender', genders);
            if (v != null) form.setGender(v.toUpperCase());
          },
        ),
        TpButton('Save passenger', loading: state.loading, onTap: form.add),
      ],
    );
  }
}

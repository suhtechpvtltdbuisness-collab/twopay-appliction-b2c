import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_header.dart';
import 'app_text_field.dart';
import 'icon_badge.dart';

/// Shared from / to / date search layout for flights and buses.
class TripSearchForm extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final TextEditingController from;
  final TextEditingController to;
  final DateTime date;
  final VoidCallback onPickDate;
  final String searchLabel;
  final VoidCallback onSearch;

  const TripSearchForm({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.from,
    required this.to,
    required this.date,
    required this.onPickDate,
    required this.searchLabel,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dateText = MaterialLocalizations.of(context).formatMediumDate(date);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader(title: title, subtitle: subtitle),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: from,
                        label: 'From',
                        prefixIcon: icon,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: to,
                        label: 'To',
                        prefixIcon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: 16),
                      Text('Date', style: text.titleSmall),
                      const SizedBox(height: 8),
                      Material(
                        color: AppColors.soft,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onPickDate,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const IconBadge(
                                  icon: Icons.calendar_month_rounded,
                                  color: AppColors.primary,
                                  size: 36,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(dateText, style: text.bodyLarge),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(label: searchLabel, onPressed: onSearch),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

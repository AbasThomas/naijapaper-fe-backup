import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_theme.dart';

class TrackerDetailScreen extends StatelessWidget {
  final String type;
  final String itemId;
  const TrackerDetailScreen({super.key, required this.type, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final title = type == 'exam' ? 'Exam Item' : 'Scholarship Item';
    final officialUrl = Uri.parse('https://example.com/$type/$itemId');

    return Scaffold(
      appBar: AppBar(title: const Text('Tracker Item')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: HugeIcon(
                icon: type == 'exam'
                    ? HugeIcons.strokeRoundedCalendar01
                    : HugeIcons.strokeRoundedCourse,
                color: AppColors.primary,
                size: 28,
              ),
              title: Text(
                '$title • $itemId',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Countdown: 12 days left', style: TextStyle(color: AppColors.success)),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Key Dates', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const _DateRow('Registration Open', 'May 10'),
                  const _DateRow('Registration Close', 'June 2'),
                  const _DateRow('Main Date', 'June 20'),
                  const _DateRow('Results', 'July 15'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Eligibility / Requirements', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ...List.generate(
                    5,
                    (i) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: i == 0,
                      onChanged: (_) {},
                      title: Text('Requirement ${i + 1} (mock)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () async {
              final ok = await launchUrl(officialUrl, mode: LaunchMode.externalApplication);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
              }
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedLink01,
              color: Colors.white,
              size: 20,
            ),
            label: const Text('Visit Official Website'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add to calendar (.ics) - wire later.')));
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedCalendarAdd01,
              color: AppColors.primary,
              size: 20,
            ),
            label: const Text('Add to Calendar'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Share item - wire later.')));
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedShare01,
              color: AppColors.primary,
              size: 20,
            ),
            label: const Text('Share Opportunity'),
          ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final String value;
  const _DateRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

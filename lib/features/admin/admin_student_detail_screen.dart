import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_theme.dart';

class AdminStudentDetailScreen extends StatelessWidget {
  final String studentId;
  const AdminStudentDetailScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    // Mock detail (replace with GET /admin/students/{id})
    return Scaffold(
      appBar: AppBar(title: const Text('Student Detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedUser,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              title: Text(
                'Student $studentId',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Read-only admin view'),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionTitle('Heatmap (Preview)'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(
                  36,
                  (i) => Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: i % 3 == 0
                          ? AppColors.heatmapGreen
                          : i % 3 == 1
                              ? AppColors.heatmapAmber
                              : AppColors.heatmapRed,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionTitle('Mock History'),
          const SizedBox(height: 8),
          ...List.generate(
            5,
            (i) => Card(
              child: ListTile(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedTask01,
                  color: AppColors.primary,
                  size: 24,
                ),
                title: Text('Mock Exam • ${70 - i * 7}%'),
                subtitle: Text('${i + 1} week(s) ago'),
                trailing: HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onTap: () {},
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _SectionTitle('Actions'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Remove student - wire to backend later.')),
              );
            },
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedUserRemove01,
              color: AppColors.error,
              size: 20,
            ),
            label: const Text('Remove Student From Institution'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold));
  }
}

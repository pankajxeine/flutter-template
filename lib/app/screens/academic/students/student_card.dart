import 'package:shadcn_flutter/shadcn_flutter.dart';

import '/core/layouts/responsive.dart';
import 'student_item_model.dart';

class StudentInfoCard extends StatelessWidget {
  const StudentInfoCard({super.key, required this.student});
  final StudentItem student;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBuilder.isMobile(context);
    final isActive = student.status == 'Active';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.gray.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildMobileLayout(isActive),
      ),
    );
  }

  Widget _buildMobileLayout(bool isActive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with Avatar and Status Badge
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Avatar(initials: _initials(student.name), size: 64),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    student.rollNo,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const Gap(4),
                  isActive
                      ? const PrimaryBadge(child: Text('Active'))
                      : const OutlineBadge(child: Text('Inactive')),
                ],
              ),
            ),
          ],
        ),
        const Gap(16),
        const Divider(),
        const Gap(12),
        // Info in Column Layout for Mobile
        _infoField('Class', '${student.className} - ${student.section}'),
        const Gap(12),
        _infoField('Attendance', student.attendance),
        const Gap(16),
        const Divider(),
        const Gap(12),
        // Action Buttons
        _buildActionButtons(),
      ],
    );
  }

  // Widget _buildDesktopLayout(bool isActive) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       // Header Row
  //       Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Row(
  //             crossAxisAlignment: CrossAxisAlignment.center,
  //             children: [
  //               Avatar(initials: _initials(student.name), size: 84),
  //               const Gap(16),
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     student.name,
  //                     style: const TextStyle(
  //                       fontWeight: FontWeight.w700,
  //                       fontSize: 16,
  //                     ),
  //                   ),
  //                   const Gap(4),
  //                   Text(
  //                     student.rollNo,
  //                     style: const TextStyle(
  //                       fontWeight: FontWeight.w700,
  //                       fontSize: 14,
  //                     ),
  //                   ),
  //                   const Gap(8),
  //                   isActive
  //                       ? const PrimaryBadge(child: Text('Active'))
  //                       : const OutlineBadge(child: Text('Inactive')),
  //                 ],
  //               ),
  //             ],
  //           ),
  //           _buildActionButtons(),
  //         ],
  //       ),
  //       const Gap(16),
  //       const Divider(),
  //       const Gap(12),
  //       // Info in Row Layout for Desktop
  //       Row(
  //         children: [
  //           Expanded(
  //             child: _infoField(
  //               'Class',
  //               '${student.className} - ${student.section}',
  //             ),
  //           ),
  //           const Gap(20),
  //           Expanded(child: _infoField('Roll No', student.rollNo)),
  //           const Gap(20),
  //           Expanded(child: _infoField('Attendance', student.attendance)),
  //           const Gap(20),
  //           Expanded(child: _infoField('Email', student.email)),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  Widget _infoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.gray.shade500,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const Gap(4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlineButton(
          density: ButtonDensity.normal,
          shape: ButtonShape.circle,
          onPressed: () {},
          child: const Icon(Icons.edit, size: 16),
        ),
        const Gap(8),
        OutlineButton(
          density: ButtonDensity.normal,
          shape: ButtonShape.circle,
          onPressed: () {},
          child: const Icon(LucideIcons.view, size: 16),
        ),
        const Gap(8),
        OutlineButton(
          density: ButtonDensity.normal,
          shape: ButtonShape.circle,
          onPressed: () {},
          child: const Icon(Icons.delete, size: 16),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) {
      return 'ST';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

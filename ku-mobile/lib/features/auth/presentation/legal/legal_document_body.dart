import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_text.dart';

/// หนึ่งข้อในเอกสารนโยบาย/ข้อกำหนด (หัวข้อ + ย่อหน้า)
class LegalDocumentSection {
  const LegalDocumentSection({
    required this.heading,
    required this.paragraphs,
  });

  final String heading;
  final List<String> paragraphs;
}

/// เนื้อหาเลื่อนได้: หัวข้อแต่ละข้อ + ย่อหน้า + ท้ายเอกสาร (ถ้ามี)
class LegalDocumentBody extends StatelessWidget {
  const LegalDocumentBody({
    super.key,
    required this.sections,
    this.footerParagraphs = const [],
  });

  final List<LegalDocumentSection> sections;
  final List<String> footerParagraphs;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    for (var i = 0; i < sections.length; i++) {
      final s = sections[i];
      if (i > 0) {
        children.add(SizedBox(height: 20.h));
      }
      children.add(
        Text(
          s.heading,
          style: AppText.bodyMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      for (final p in s.paragraphs) {
        children.add(SizedBox(height: 10.h));
        children.add(
          Text(
            p,
            style: AppText.bodyMedium(context),
          ),
        );
      }
    }

    if (footerParagraphs.isNotEmpty) {
      children.add(SizedBox(height: 24.h));
      for (final p in footerParagraphs) {
        children.add(SizedBox(height: 10.h));
        children.add(
          Text(
            p,
            style: AppText.bodyMedium(context).copyWith(
              color: AppText.secondaryTextColor(context),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

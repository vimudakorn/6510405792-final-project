import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_text.dart';
import '../legal/legal_document_body.dart';
import '../legal/legal_documents_copy.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ข้อกำหนดการใช้บริการ', style: AppText.h6(context)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: LegalDocumentBody(
            sections: buildTermsOfServiceSections(AppConfig.appName),
            footerParagraphs: kLegalDocumentFooterDisclaimer,
          ),
        ),
      ),
    );
  }
}

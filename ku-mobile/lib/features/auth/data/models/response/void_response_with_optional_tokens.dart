import 'package:mobile_app/core/models/response_vo.dart';

import 'token_response.dart';

/// API envelope with optional session tokens in `data` (e.g. after role registration).
class VoidResponseWithOptionalTokens {
  const VoidResponseWithOptionalTokens({
    required this.response,
    this.inlineTokens,
  });

  final ResponseVo<void> response;
  final TokenResponse? inlineTokens;
}


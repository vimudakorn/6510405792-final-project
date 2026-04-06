import 'package:mobile_app/features/profile/domain/entities/profile.dart';

/// Minimum behavior score required for customer add-to-cart and checkout.
const int kCustomerMinimumBehaviorScore = 50;

/// Thai message when the user cannot shop due to low behavior score.
const String kCustomerLowBehaviorScoreMessage =
    'คะแนนพฤติกรรมต่ำกว่า 50 คะแนน ไม่สามารถเพิ่มสินค้าหรือสั่งอาหารได้';

bool customerMeetsMinimumBehaviorScore(Profile? profile) {
  return (profile?.behaviorScore ?? 0) >= kCustomerMinimumBehaviorScore;
}

enum MembershipTier { free, premium, vip, unknown }

class MembershipTierParser {
  MembershipTierParser._();

  static MembershipTier fromString(String? raw) {
    switch (raw) {
      case 'FREE':
        return MembershipTier.free;
      case 'PREMIUM':
        return MembershipTier.premium;
      case 'VIP':
        return MembershipTier.vip;
      default:
        return MembershipTier.unknown;
    }
  }
}

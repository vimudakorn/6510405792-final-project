/// Expiry info for a job offer sent to riders (WebSocket event job_offer).
/// Matches backend [JobOfferExpiry] (expires_at_unix, expires_in_seconds).
class JobOfferExpiry {
  const JobOfferExpiry({
    required this.expiresAtUnix,
    required this.expiresInSeconds,
  });

  final int expiresAtUnix;
  final int expiresInSeconds;

  /// Seconds until expiry from a given Unix timestamp (e.g. DateTime.now().millisecondsSinceEpoch ~/ 1000).
  int secondsUntilFromUnix(int nowUnix) {
    final diff = expiresAtUnix - nowUnix;
    return diff > 0 ? diff : 0;
  }
}

import 'package:app_core/core/data/interceptors/ssl_pinning.dart';
import 'package:dio/dio.dart';

/// Pinning is configured per host and per Dio instance.
/// Never reuse an interceptor across different hosts.
class PinningPolicy {
  final List<String> certificateFingerprints;
  final List<String> spkiHashes;
  const PinningPolicy.none()
      : certificateFingerprints = const [],
        spkiHashes = const [];
  const PinningPolicy.certificateFingerprints(this.certificateFingerprints)
      : spkiHashes = const [];
  const PinningPolicy.spkiHashes(this.spkiHashes)
      : certificateFingerprints = const [];

  void applyTo(Dio dio) {
    if (certificateFingerprints.isNotEmpty) {
      final interceptor = buildCertPinningInterceptor(certificateFingerprints);
      if (interceptor != null) dio.interceptors.add(interceptor);
    }
    if (spkiHashes.isNotEmpty) applySpkiPinning(dio, spkiHashes);
  }
}

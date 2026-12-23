import '../abstractions/offline_feature.dart';

class OfflineFeatureRegistry {
  final Map<String, OfflineFeature> _features = {};

  void register(OfflineFeature feature) {
    if (_features.containsKey(feature.id)) {
      throw StateError('Offline feature already registered: ${feature.id}');
    }
    _features[feature.id] = feature;
  }

  OfflineFeature? operator [](String id) => _features[id];
  Iterable<OfflineFeature> get features => _features.values;
}

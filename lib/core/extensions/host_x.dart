import '../../data/models/models.dart';

extension HostX on Host {
  /// "Ravi" from "Ravi · Koliwada Walks".
  String get shortName => displayName.split(' · ').first;
}

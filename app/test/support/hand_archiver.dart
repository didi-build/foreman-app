import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';

/// A phone and a GitHub that a test sets by hand.
class HandArchiver implements Archiver {
  HandArchiver({this.isPhone = true, this.hasKey = true});

  final bool isPhone;
  bool hasKey;
  bool backsOut = false;
  Setup setup = Setup.done;
  Problem? refuses;

  /// The repositories that are archived on GitHub.
  final archivedOnes = <String>{};

  @override
  bool get canHoldKey => isPhone;

  @override
  Future<bool> get isReady async => hasKey;

  @override
  Future<Setup?> setUp(String appId) async {
    if (refuses case final problem?) throw problem;
    hasKey = true;
    return setup;
  }

  @override
  Future<void> forget() async => hasKey = false;

  @override
  Future<bool> isArchived(String repository) async =>
      archivedOnes.contains(repository);

  @override
  Future<bool> setArchived(String repository, {required bool archived}) async {
    if (backsOut) return false;
    archived ? archivedOnes.add(repository) : archivedOnes.remove(repository);
    return true;
  }
}

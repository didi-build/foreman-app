import 'package:flutter/foundation.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/types.dart';

/// Archives a project in Foreman and its repository on GitHub together, and restores both.
class ProjectArchiving {
  const ProjectArchiving(this._client, this._archiver);

  final ForemanClient _client;

  /// Null on sample data, whose projects have no repositories.
  final Archiver? _archiver;

  /// The repository that goes along with a project, or null.
  String? repositoryOf(Project project) => switch (project.repository) {
    final repository? when _archiver != null && mayArchive(repository) =>
      repository,
    _ => null,
  };

  /// Whether the project's repository is as it should be now. Foreman's part is done either way.
  Future<bool> archive(Project project) async {
    await _client.archiveProject(project.id, archived: true);
    final repository = repositoryOf(project);
    if (repository == null) return true;
    try {
      return await _archiver!.isReady && await archiveRepository(repository);
    } on Exception catch (error) {
      debugPrint('The repository was not archived: $error');
      return false;
    }
  }

  /// Whether it is archived now. False when Didi backs out.
  Future<bool> archiveRepository(String repository) async =>
      await _archiver!.isArchived(repository) ||
      await _archiver.setArchived(repository, archived: true);

  /// The repository first: the team cannot work in one that is archived. Does nothing when Didi
  /// backs out.
  Future<void> restore(Project project) async {
    final repository = repositoryOf(project);
    if (repository != null && await _archiver!.isArchived(repository)) {
      if (!await _archiver.isReady) {
        throw Problem(
          _archiver.canHoldKey
              ? 'Its repository is archived on GitHub. Set up Repositories on GitHub in Settings '
                    'first, or restore it on GitHub.'
              : 'Its repository is archived on GitHub, and only your phone can bring it back. '
                    'Restore this project in the Android app.',
        );
      }
      if (!await _archiver.setArchived(repository, archived: false)) return;
    }
    await _client.archiveProject(project.id, archived: false);
  }

  /// The ones of these archived projects whose repository is still open on GitHub.
  Future<Set<String>> stillOpen(Iterable<Project> archived) async {
    Future<String?> look(Project project) async {
      final repository = repositoryOf(project);
      if (repository == null) return null;
      try {
        return await _archiver!.isArchived(repository) ? null : project.id;
      } on Exception catch (error) {
        debugPrint('$repository could not be read: $error');
        return null;
      }
    }

    return (await Future.wait(archived.map(look))).nonNulls.toSet();
  }

  Future<bool> get isReady async => await _archiver?.isReady ?? false;

  bool get canHoldKey => _archiver?.canHoldKey ?? false;
}

/// Métadonnées décrivant une vidéo. Les champs inconnus restent `null`.
class VideoMetadata {
  const VideoMetadata({
    required this.id,
    this.title,
    this.author,
    this.duration,
  });

  final String id;
  final String? title;
  final String? author;
  final Duration? duration;
}

/// Fichier vidéo directement téléchargeable.
class ResolvedVideoSource {
  const ResolvedVideoSource({
    required this.fileUrl,
    required this.metadata,
    required this.providerId,
    this.quality,
  });

  final Uri fileUrl;
  final VideoMetadata metadata;
  final String providerId;
  final String? quality;
}

enum ResolveFailure {
  invalidUrl,
  unsupportedUrl,
  notAccessible,
  formatChanged,
  network,
  notOperational,
}

class ResolveException implements Exception {
  const ResolveException(this.failure, this.message);

  final ResolveFailure failure;
  final String message;

  @override
  String toString() => 'ResolveException(${failure.name}): $message';
}

/// Transforme une URL de page en fichier téléchargeable.
/// Ne dépend ni de Flutter ni de l'interface utilisateur.
abstract interface class VideoSourceResolver {
  String get id;

  /// Test purement syntaxique, sans accès réseau.
  bool supports(Uri url);

  /// Lève [ResolveException] si aucune source n'est accessible.
  Future<ResolvedVideoSource> resolve(Uri url);
}

/// Choisit le premier fournisseur compatible avec l'URL.
class ResolverRegistry {
  const ResolverRegistry(this.resolvers);

  final List<VideoSourceResolver> resolvers;

  Future<ResolvedVideoSource> resolve(String input) async {
    final url = Uri.tryParse(input.trim());
    if (url == null || url.scheme != 'https' || url.host.isEmpty) {
      throw const ResolveException(
        ResolveFailure.invalidUrl,
        "L'adresse doit être une URL https valide.",
      );
    }
    for (final r in resolvers) {
      if (r.supports(url)) return r.resolve(url);
    }
    throw ResolveException(
      ResolveFailure.unsupportedUrl,
      'Aucun fournisseur ne gère $url',
    );
  }
}

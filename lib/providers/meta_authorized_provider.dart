import '../domain/video_source.dart';

/// NON OPÉRATIONNEL. Emplacement prévu pour l'API Graph officielle, qui exige
/// une application Meta validée et un compte administrateur de la Page.
class MetaAuthorizedProvider implements VideoSourceResolver {
  const MetaAuthorizedProvider();

  @override
  String get id => 'meta_authorized';

  @override
  bool supports(Uri url) => false;

  @override
  Future<ResolvedVideoSource> resolve(Uri url) async =>
      throw const ResolveException(
        ResolveFailure.notOperational,
        "MetaAuthorizedProvider n'est pas implémenté.",
      );
}

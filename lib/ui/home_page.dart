import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../domain/download.dart';
import 'app_controller.dart';
import 'format.dart';
import 'login_page.dart';
import 'social_spiral_loader.dart';
import 'soft_widgets.dart';
import 'video_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _link = TextEditingController();

  AppController get _app => widget.controller;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _toggleLogin() async {
    if (_app.loggedIn) {
      await _app.logOut();
      return;
    }
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(session: _app.session, bridge: _app.android),
      ),
    );
    if (ok == true) await _app.refreshLogin();
  }

  void _submit() {
    if (_link.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    _app.add(_link.text);
    _link.clear();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    _link.text = data?.text ?? '';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _app,
    builder: (context, _) => Scaffold(
      body: SafeArea(child: _app.busy ? _loading() : _form()),
      // Comme sur la maquette, l'écran d'attente n'a pas de boutons.
      bottomNavigationBar: _app.busy
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    CircleButton(
                      tooltip: _app.loggedIn
                          ? 'Se déconnecter de Facebook'
                          : 'Se connecter à Facebook',
                      icon: _app.loggedIn ? Icons.logout : Icons.login,
                      onPressed: _toggleLogin,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        label: 'Télécharger',
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    ),
  );

  Widget _form() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    children: [
      const Center(child: PillLabel('ReelDrop')),
      const SizedBox(height: 40),
      const Text(
        'Gardez vos Reels',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      const Text(
        'Dans Facebook, touchez Partager puis choisissez ReelDrop, '
        'ou collez un lien ci-dessous.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textSecondary, height: 1.5),
      ),
      const SizedBox(height: 32),
      _linkCard(),
      const SizedBox(height: 16),
      _message(),
      if (_app.records.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 24),
          child: Text(
            'Téléchargez seulement les vidéos que vous avez le droit '
            'de conserver.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        )
      else ...[
        const SizedBox(height: 16),
        const Text(
          'Téléchargements',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        for (final r in _app.records)
          _RecordTile(key: ValueKey(r.videoId), record: r, app: _app),
      ],
    ],
  );

  Widget _linkCard() => Container(
    padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
    decoration: const BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.all(Radius.circular(28)),
      boxShadow: softShadow,
    ),
    child: Column(
      children: [
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            hintText: 'Collez le lien du Reel…',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Lien Facebook public',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            IconButton.filled(
              tooltip: 'Coller',
              onPressed: _paste,
              icon: const Icon(Icons.content_paste, size: 20),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _message() {
    final error = _app.error;
    final info = _app.info;
    if (error == null && info == null) return const SizedBox.shrink();
    return Text(
      error ?? info!,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: error == null ? AppColors.textSecondary : AppColors.error,
      ),
    );
  }

  Widget _loading() {
    final t = _app.task;
    final total = t?.totalBytes;
    final waiting = _app.waiting;
    final detail = t == null
        ? 'Analyse du lien'
        : formatSize(t.receivedBytes) +
              (total == null ? '' : ' sur ${formatSize(total)}');
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SocialSpiralLoader(),
          const SizedBox(height: 24),
          Text(
            t == null ? 'Recherche de la vidéo…' : 'Téléchargement…',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            detail + (waiting == 0 ? '' : ' · $waiting en attente'),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 160,
            child: LinearProgressIndicator(
              value: t == null || total == null
                  ? null
                  : t.receivedBytes / total,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordTile extends StatefulWidget {
  const _RecordTile({super.key, required this.record, required this.app});

  final DownloadRecord record;
  final AppController app;

  @override
  State<_RecordTile> createState() => _RecordTileState();
}

class _RecordTileState extends State<_RecordTile> {
  late final Future<Uint8List?> _thumbnail = widget.app.android.thumbnail(
    widget.record.uri,
  );

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        boxShadow: softShadow,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(
              dimension: 56,
              child: FutureBuilder(
                future: _thumbnail,
                builder: (context, s) => s.data == null
                    ? const ColoredBox(
                        color: AppColors.surfaceMuted,
                        child: Icon(Icons.movie_outlined),
                      )
                    : Image.memory(s.data!, fit: BoxFit.cover),
              ),
            ),
          ),
          title: Text(
            r.title ?? 'Vidéo ${r.videoId}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${r.author == null ? '' : '${r.author} · '}'
            '${formatDate(r.downloadedAt)} · ${formatSize(r.sizeBytes)}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => VideoPage(record: r, app: widget.app),
            ),
          ),
        ),
      ),
    );
  }
}

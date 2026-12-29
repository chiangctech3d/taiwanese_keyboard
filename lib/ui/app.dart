import 'package:flutter/material.dart';

import '../keyboard_state/keyboard_state.dart';
import '../typing/clipboard_fallback.dart';
import '../typing/typer.dart';
import '../update/update_checker.dart';
import '../window/window_sizer.dart';
import 'keyboard_grid.dart';
import 'font_choice.dart';
import 'zoom.dart';

class TecladoApp extends StatefulWidget {
  const TecladoApp({
    super.key,
    required this.typer,
    required this.keyboardState,
    required this.isMac,
    this.onOpenSettings,
    this.zoom,
    this.font,
    this.windowSizer,
    this.checkForUpdates,
    this.openUrl,
  });

  final Typer typer;
  final KeyboardState keyboardState;
  final bool isMac;

  /// Abre os Ajustes de Acessibilidade (só no Mac).
  final Future<void> Function()? onOpenSettings;

  /// Tamanho do teclado (A− / A+); a janela acompanha via [windowSizer].
  final ZoomController? zoom;

  /// Fonte do texto (linha do topo); o que se digita segue ela.
  final FontController? font;
  final WindowSizer? windowSizer;

  /// Consulta de atualização ao abrir e abertura da página de download. Sem
  /// eles o app não verifica.
  final Future<UpdateResult> Function()? checkForUpdates;
  final Future<void> Function(String url)? openUrl;

  @override
  State<TecladoApp> createState() => _TecladoAppState();
}

class _TecladoAppState extends State<TecladoApp> {
  @override
  void initState() {
    super.initState();
    widget.zoom?.addListener(_resize);
  }

  @override
  void dispose() {
    widget.zoom?.removeListener(_resize);
    super.dispose();
  }

  void _resize() {
    final zoom = widget.zoom;
    if (zoom != null) widget.windowSizer?.setContentSize(zoom.contentSize);
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1D2A44);
    return MaterialApp(
      title: 'Teclado Taiwanês',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      home: _Home(
        typer: widget.typer,
        keyboardState: widget.keyboardState,
        isMac: widget.isMac,
        onOpenSettings: widget.onOpenSettings,
        zoom: widget.zoom,
        font: widget.font,
        checkForUpdates: widget.checkForUpdates,
        openUrl: widget.openUrl,
      ),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home({
    required this.typer,
    required this.keyboardState,
    required this.isMac,
    required this.onOpenSettings,
    required this.zoom,
    required this.font,
    required this.checkForUpdates,
    required this.openUrl,
  });

  final Typer typer;
  final KeyboardState keyboardState;
  final bool isMac;
  final Future<void> Function()? onOpenSettings;
  final ZoomController? zoom;
  final FontController? font;
  final Future<UpdateResult> Function()? checkForUpdates;
  final Future<void> Function(String url)? openUrl;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    _checkUpdates();
  }

  /// Avisa uma vez, ao abrir, se há versão nova; não diz nada nos outros casos.
  Future<void> _checkUpdates() async {
    final check = widget.checkForUpdates;
    if (check == null) return;
    final result = await check();
    if (!mounted || result is! UpdateAvailable) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nova versão ${result.version}'),
        duration: const Duration(seconds: 8),
        action: widget.openUrl == null
            ? null
            : SnackBarAction(
                label: 'Baixar',
                onPressed: () => widget.openUrl!(result.url),
              ),
      ),
    );
  }

  Future<void> _fallback(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    await copyFallback(text);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copiado — cole com ${widget.isMac ? '⌘V' : 'Ctrl+V'}'),
          duration: const Duration(seconds: 3),
          action: widget.isMac && widget.onOpenSettings != null
              ? SnackBarAction(
                  label: 'Permitir',
                  onPressed: widget.onOpenSettings!,
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // O teclado é desenhado em 100% e escalado para caber na janela.
      body: SizedBox.expand(
        child: FittedBox(
          child: SizedBox.fromSize(
            size: baseContentSize,
            child: KeyboardGrid(
              typer: widget.typer,
              keyboardState: widget.keyboardState,
              onFallback: _fallback,
              zoom: widget.zoom,
              font: widget.font,
            ),
          ),
        ),
      ),
    );
  }
}

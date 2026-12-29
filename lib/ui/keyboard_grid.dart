import 'dart:async';

import 'package:flutter/material.dart';

import '../data/poj_chars.dart';
import '../data/poj_fonts.dart';
import '../keyboard_state/keyboard_state.dart';
import '../typing/typer.dart';
import 'font_choice.dart';
import 'zoom.dart';

/// Estado do ⇧ da tela: um toque arma para uma letra; dois toques seguidos
/// travam; outro toque solta.
enum ShiftState { off, armed, locked }

/// Teclado de três linhas (Keyboard Rows Rule do design_louvor): acentos,
/// letras com o ⁿ, e ⇧ e ⌫ embaixo.
///
/// O acento é tecla morta: clique nele e depois na letra. Sem acento, a letra
/// sai simples. Maiúsculas vêm do ⇧ da tela, do Shift ou do Caps Lock físico.
class KeyboardGrid extends StatefulWidget {
  const KeyboardGrid({
    super.key,
    required this.typer,
    required this.keyboardState,
    required this.onFallback,
    this.zoom,
    this.font,
    this.pollInterval = const Duration(milliseconds: 30),
  });

  final Typer typer;
  final KeyboardState keyboardState;

  /// Chamado com o texto quando [Typer.type] falha.
  final void Function(String text) onFallback;

  /// Se presente, mostra A− / A+ na linha de baixo, entre ⇧ e ⌫.
  final ZoomController? zoom;

  /// Se presente, mostra no topo a fonte do texto; o que se digita segue ela.
  final FontController? font;
  final Duration pollInterval;

  @override
  State<KeyboardGrid> createState() => _KeyboardGridState();
}

class _KeyboardGridState extends State<KeyboardGrid> {
  static const _doubleTap = Duration(milliseconds: 400);
  static const _repeatDelay = Duration(milliseconds: 400);
  static const _repeatEvery = Duration(milliseconds: 80);

  /// Coluna do tom escolhido em [toneHeaders], ou `null`.
  int? _tone;
  ShiftState _shift = ShiftState.off;
  DateTime _lastShiftTap = DateTime.fromMillisecondsSinceEpoch(0);
  bool _physicalUpper = false;
  Timer? _poll;
  Timer? _repeat;

  /// Lista de fontes aberta no lugar das teclas.
  bool _fontListOpen = false;

  @override
  void initState() {
    super.initState();
    _physicalUpper = _readPhysical();
    _poll = Timer.periodic(widget.pollInterval, (_) {
      final upper = _readPhysical();
      if (upper != _physicalUpper) setState(() => _physicalUpper = upper);
    });
    widget.font?.addListener(_onFontChanged);
  }

  PojFont get _font => widget.font?.value ?? pojFonts.first;

  /// As fontes antigas não têm o tom 9 nem o til.
  bool _toneEnabled(int column) => !(_font.legacy && column >= 5);

  void _onFontChanged() => setState(() {
    if (_tone != null && !_toneEnabled(_tone!)) _tone = null;
  });

  /// "tom 5", ou "til" (que não é tom).
  String _toneName(int column) =>
      column == toneMarks.length - 1 ? 'til' : 'tom ${_toneNumber(column)}';

  String _toneNumber(int column) => toneHeaders[column].split(' ').first;

  @override
  void dispose() {
    widget.font?.removeListener(_onFontChanged);
    _poll?.cancel();
    _repeat?.cancel();
    super.dispose();
  }

  bool _readPhysical() =>
      widget.keyboardState.isShiftDown() || widget.keyboardState.isCapsOn();

  bool get _upper => _shift != ShiftState.off || _physicalUpper;

  PojKey _letterKey(int row) =>
      _tone == null ? baseLetters[row] : pojRows[row][_tone!];

  void _onToneTap(int column) =>
      setState(() => _tone = _tone == column ? null : column);

  void _onShiftTap() {
    final now = DateTime.now();
    setState(() {
      _shift = switch (_shift) {
        ShiftState.off => ShiftState.armed,
        ShiftState.armed when now.difference(_lastShiftTap) < _doubleTap =>
          ShiftState.locked,
        _ => ShiftState.off,
      };
      _lastShiftTap = now;
    });
  }

  Future<void> _send(PojKey key) async {
    // Lê o teclado físico agora: o valor do polling pode ter até 30 ms.
    final text = _font.encode(
      key.of(upperCase: _readPhysical() || _shift != ShiftState.off),
    );
    setState(() {
      _tone = null;
      if (_shift == ShiftState.armed) _shift = ShiftState.off;
    });
    final ok = await widget.typer.type(text);
    if (!ok) widget.onFallback(text);
  }

  Future<void> _backspace() => widget.typer.backspace();

  void _startRepeat() {
    _repeat?.cancel();
    _repeat = Timer(_repeatDelay, () {
      _backspace();
      _repeat = Timer.periodic(_repeatEvery, (_) => _backspace());
    });
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _padX, vertical: _padY),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.font case final font?) ...[
              _FontRow(
                font: font,
                open: _fontListOpen,
                onTap: () => setState(() => _fontListOpen = !_fontListOpen),
              ),
              const SizedBox(height: _gap),
            ],
            if (widget.font case final font? when _fontListOpen)
              _FontList(
                font: font,
                onPick: (f) {
                  font.select(f);
                  setState(() => _fontListOpen = false);
                },
              )
            else ...[
              _row([
                for (var c = 0; c < toneMarks.length; c++)
                  _Key(
                    key: Key('tone-$c'),
                    width: _keyWidth,
                    tooltip: _toneEnabled(c)
                        ? _toneName(c)
                              .replaceRange(0, 1, _toneName(c)[0].toUpperCase())
                        : 'A fonte ${_font.name} não tem o ${_toneName(c)}',
                    armed: _tone == c,
                    onTap: _toneEnabled(c) ? () => _onToneTap(c) : null,
                    child: _ToneGlyph(
                      mark: toneMarks[c],
                      // O til não é tom: sem número.
                      number: c == toneMarks.length - 1 ? '' : _toneNumber(c),
                    ),
                  ),
              ]),
              const SizedBox(height: _gap),
              _row([
                for (var r = 0; r < baseLetters.length; r++)
                  _LetterKey(
                    key: Key('letter-$r'),
                    text: _letterKey(r).of(upperCase: _upper),
                    hint: _tone == null ? null : _toneName(_tone!),
                    onTap: () => _send(_letterKey(r)),
                  ),
                _LetterKey(
                  key: const Key('nasal'),
                  text: nasal.of(upperCase: _upper),
                  hint: _tone == null ? 'nasalização' : 'não recebe acento',
                  // Desativado enquanto há acento escolhido.
                  onTap: _tone == null ? () => _send(nasal) : null,
                ),
              ]),
              const SizedBox(height: _gap),
              SizedBox(
                width: _rowWidth,
                child: Row(
                  children: [
                    _Key(
                      key: const Key('shift'),
                      width: _wideKeyWidth,
                      tooltip: switch (_shift) {
                        ShiftState.off => 'Maiúscula',
                        ShiftState.armed => 'Maiúscula (duplo toque trava)',
                        ShiftState.locked => 'Maiúscula travada',
                      },
                      armed: _shift != ShiftState.off,
                      locked: _shift == ShiftState.locked,
                      onTap: _onShiftTap,
                      child: const _KeyIcon(Icons.arrow_upward),
                    ),
                    const Spacer(),
                    if (widget.zoom case final zoom?)
                      ListenableBuilder(
                        listenable: zoom,
                        builder: (context, _) => Row(
                          children: [
                            _ZoomKey(
                              key: const Key('zoom-out'),
                              label: 'A−',
                              fontSize: 13,
                              tooltip: 'Diminuir',
                              onTap: zoom.canZoomOut ? zoom.zoomOut : null,
                            ),
                            _ZoomKey(
                              key: const Key('zoom-in'),
                              label: 'A+',
                              fontSize: 17,
                              tooltip: 'Aumentar',
                              onTap: zoom.canZoomIn ? zoom.zoomIn : null,
                            ),
                          ],
                        ),
                      ),
                    const Spacer(),
                    // ⌫ apertado apaga de novo depois de 400 ms, a cada 80 ms.
                    Listener(
                      onPointerDown: (_) => _startRepeat(),
                      onPointerUp: (_) => _stopRepeat(),
                      onPointerCancel: (_) => _stopRepeat(),
                      child: _Key(
                        key: const Key('backspace'),
                        width: _wideKeyWidth,
                        tooltip: 'Apagar',
                        onTap: _backspace,
                        child: const _KeyIcon(Icons.backspace_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(List<Widget> keys) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < keys.length; i++) ...[
        if (i > 0) const SizedBox(width: _gap),
        keys[i],
      ],
    ],
  );
}

const double _keyWidth = 48;
const double _wideKeyWidth = 72;
const double _keyHeight = 44;
const double _gap = 4;
const double _padX = 12;
const double _padY = 8;
const double _fontRowHeight = 28;

/// Altura das três linhas de teclas, que a lista de fontes ocupa.
const double _keysHeight = _keyHeight * 3 + _gap * 2;

/// Largura da linha de letras: 9 teclas e os vãos entre elas.
const double _rowWidth = _keyWidth * 9 + _gap * 8;
final _radius = BorderRadius.circular(4);

/// Tecla de 44 px: folha com linha forte; armada, tinta (sem ponto); travada,
/// sublinhada; sem ação, desativada: mais escura, sem borda, caractere apagado.
class _Key extends StatefulWidget {
  const _Key({
    super.key,
    required this.width,
    required this.child,
    required this.onTap,
    this.tooltip,
    this.armed = false,
    this.locked = false,
    this.height = _keyHeight,
  });

  final double width;
  final double height;
  final Widget child;

  /// `null` desativa a tecla: sem hover, sem clique.
  final VoidCallback? onTap;
  final String? tooltip;
  final bool armed;
  final bool locked;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onTap != null;
    final armed = enabled && widget.armed;
    // Desativada: afunda no fundo (mais escura que as outras teclas, sem
    // borda) e o caractere quase some, para ler como "aqui não".
    final Color fill = !enabled
        ? Color.alphaBlend(
            scheme.onSurface.withValues(alpha: 0.10),
            scheme.surfaceContainerHigh,
          )
        : armed
        ? scheme.onSurface
        : scheme.surface;
    final Color fg = !enabled
        ? scheme.onSurface.withValues(alpha: 0.30)
        : armed
        ? scheme.surface
        : scheme.onSurface;
    final Color border = !enabled
        ? Colors.transparent
        : armed
        ? scheme.onSurface
        : _hover
        ? scheme.onSurfaceVariant
        : scheme.outline;
    Widget key = MouseRegion(
      onEnter: (_) => setState(() => _hover = enabled),
      onExit: (_) => setState(() => _hover = false),
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: _KeyColors(
          color: fg,
          hover: _hover && enabled,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: border),
              borderRadius: _radius,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                widget.child,
                if (widget.locked)
                  Positioned(
                    bottom: 7,
                    child: Container(width: 18, height: 2, color: fg),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      key = Tooltip(
        message: widget.tooltip!,
        waitDuration: const Duration(milliseconds: 600),
        child: key,
      );
    }
    return key;
  }
}

/// Repassa a cor e o hover da tecla para o conteúdo.
class _KeyColors extends InheritedWidget {
  const _KeyColors({
    required this.color,
    required this.hover,
    required super.child,
  });

  final Color color;
  final bool hover;

  static _KeyColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KeyColors>()!;

  @override
  bool updateShouldNotify(_KeyColors old) =>
      color != old.color || hover != old.hover;
}

class _KeyIcon extends StatelessWidget {
  const _KeyIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: 20, color: _KeyColors.of(context).color);
}

/// Tecla de tom: o sinal desenhado no centro e o número no canto de cima.
class _ToneGlyph extends StatelessWidget {
  const _ToneGlyph({required this.mark, required this.number});

  final String mark;
  final String number;

  @override
  Widget build(BuildContext context) {
    final colors = _KeyColors.of(context);
    // Ocupa a tecla inteira: o número fica no canto da tecla, e não no canto
    // do sinal. O sinal desce 3 px para deixar a faixa de cima ao número;
    // mesmo crescido no hover (1,2×), não encosta nele.
    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned.fill(
            top: 6,
            child: Center(
              child: AnimatedScale(
                scale: colors.hover ? 1.2 : 1,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 120),
                child: CustomPaint(
                  size: const Size(28, 28),
                  painter: _SignPainter(mark, colors.color),
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 5,
            child: Text(
              number,
              style: TextStyle(
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                // Acompanha a tecla (normal, armada, desativada), mais fraco.
                color: colors.color.withValues(alpha: colors.color.a * 0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Traços de cada sinal num quadro de 24×24 (os mesmos do design_louvor).
const Map<String, List<List<Offset>>> _strokes = {
  '´': [
    [Offset(9, 16), Offset(15, 8)],
  ],
  '`': [
    [Offset(9, 8), Offset(15, 16)],
  ],
  'ˆ': [
    [Offset(7, 15), Offset(12, 8), Offset(17, 15)],
  ],
  '¯': [
    [Offset(5, 12), Offset(19, 12)],
  ],
  'ˈ': [
    [Offset(12, 5), Offset(12, 19)],
  ],
  // Tom 9: caron, um V.
  'ˇ': [
    [Offset(6, 9), Offset(12, 16), Offset(18, 9)],
  ],
  // Til: uma volta de seno; os segmentos curtos somem no traço grosso.
  '˜': [
    [
      Offset(5.0, 12.0),
      Offset(6.2, 10.9),
      Offset(7.3, 10.1),
      Offset(8.5, 9.8),
      Offset(9.7, 10.1),
      Offset(10.8, 10.9),
      Offset(12.0, 12.0),
      Offset(13.2, 13.1),
      Offset(14.3, 13.9),
      Offset(15.5, 14.2),
      Offset(16.7, 13.9),
      Offset(17.8, 13.1),
      Offset(19.0, 12.0),
    ],
  ],
};

class _SignPainter extends CustomPainter {
  _SignPainter(this.mark, this.color);

  final String mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    for (final line in _strokes[mark] ?? const <List<Offset>>[]) {
      path.moveTo(line.first.dx * k, line.first.dy * k);
      for (final p in line.skip(1)) {
        path.lineTo(p.dx * k, p.dy * k);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.mark != mark || old.color != color;
}

class _LetterKey extends StatelessWidget {
  const _LetterKey({
    super.key,
    required this.text,
    required this.onTap,
    this.hint,
  });

  final String text;

  /// `null` = tecla desativada (o ⁿ não recebe acento).
  final VoidCallback? onTap;

  /// Vai no tooltip entre o caractere e o código (ex.: "tom 5").
  final String? hint;

  String get _codes => text.runes
      .map((r) => 'U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')}')
      .join(' ');

  @override
  Widget build(BuildContext context) {
    return _Key(
      width: _keyWidth,
      tooltip: [text, ?hint, _codes].join(' · '),
      onTap: onTap,
      child: Builder(
        builder: (context) {
          final color = _KeyColors.of(context).color;
          // O ponto do o͘ (U+0358) é desenhado aqui, maior que o da fonte e
          // sempre no mesmo lugar: na fonte ele é miúdo e varia de PC para PC.
          final base = text.replaceAll('\u0358', '');
          final letter = Text(
            base,
            style: TextStyle(fontSize: 16, height: 1, color: color),
          );
          if (base == text) return letter;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              letter,
              Positioned(
                right: -6,
                // Na altura do topo da letra: minúscula ou maiúscula.
                top: base == base.toLowerCase() ? 4 : 1,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A− / A+: texto sem moldura, para não competir com as teclas; no limite da
/// escala fica desativado.
class _ZoomKey extends StatelessWidget {
  const _ZoomKey({
    super.key,
    required this.label,
    required this.fontSize,
    required this.tooltip,
    required this.onTap,
  });

  final String label;
  final double fontSize;
  final String tooltip;

  /// `null` no limite da escala.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
        cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: _keyHeight,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: onTap == null
                      ? scheme.onSurface.withValues(alpha: 0.45)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto na cor da tecla em que está.
class _KeyText extends StatelessWidget {
  const _KeyText(this.text, {this.weight});

  final String text;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 12,
      height: 1,
      fontWeight: weight,
      color: _KeyColors.of(context).color,
    ),
  );
}

/// "Fonte do texto" e o campo com a fonte escolhida; o campo abre a lista.
class _FontRow extends StatelessWidget {
  const _FontRow({required this.font, required this.open, required this.onTap});

  final FontController font;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: _rowWidth,
      height: _fontRowHeight,
      child: Row(
        children: [
          Text(
            'Fonte do texto',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const Spacer(),
          ListenableBuilder(
            listenable: font,
            builder: (context, _) => _Key(
              key: const Key('font-button'),
              width: 176,
              height: _fontRowHeight,
              tooltip: 'Escolha a fonte que você usa no texto',
              armed: open,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _KeyText(font.value.name, weight: FontWeight.w600),
                    ),
                    Builder(
                      builder: (context) => Icon(
                        open ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        size: 18,
                        color: _KeyColors.of(context).color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de fontes em 3 colunas, no lugar das teclas: cabe inteira na janela e
/// acompanha o zoom (um menu flutuante não faria nenhum dos dois).
class _FontList extends StatelessWidget {
  const _FontList({required this.font, required this.onPick});

  final FontController font;
  final void Function(PojFont) onPick;

  static const _columns = 3;

  @override
  Widget build(BuildContext context) {
    final rows = (pojFonts.length / _columns).ceil();
    return SizedBox(
      width: _rowWidth,
      height: _keysHeight,
      child: Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final f in pojFonts)
            _Key(
              key: Key('font-${f.name}'),
              width: (_rowWidth - _gap * (_columns - 1)) / _columns,
              height: (_keysHeight - _gap * (rows - 1)) / rows,
              tooltip: f.legacy
                  ? 'Fonte de 2001: o teclado troca os códigos para ela '
                        'desenhar certo. Não tem o tom 9 nem o til.'
                  : null,
              armed: f == font.value,
              onTap: () => onPick(f),
              child: _KeyText(f.name),
            ),
        ],
      ),
    );
  }
}

/// Fontes em que o teclado funciona, para o usuário dizer qual está usando.
library;

class PojFont {
  const PojFont(this.name, {this.legacy = false});

  final String name;

  /// Fonte antiga (Taiwanese Serif/Fixed, 2001): não é Unicode. Desenha o POJ
  /// em cima de códigos do Windows-1252 (ex.: `ã` aparece como a̍) e não tem o
  /// tom 9 nem o til.
  final bool legacy;

  /// O que digitar para [text] aparecer certo nesta fonte.
  String encode(String text) => legacy ? (_legacyCodes[text] ?? text) : text;
}

/// A primeira é a padrão. Nas fontes Unicode o que se digita é igual; a lista
/// serve para o usuário saber quais mostram certo o tom 8 e o ponto do o͘.
///
/// Só entram fontes conferidas na tela (docs/DESENVOLVIMENTO.md, "Fontes"):
/// as 4 primeiras vêm no Windows; as 6 seguintes são livres e precisam estar
/// instaladas. Arial, Times New Roman e Tahoma ficaram de fora: o ponto do o͘
/// some atrás da letra seguinte.
const List<PojFont> pojFonts = [
  PojFont('Calibri'),
  PojFont('Cambria'),
  PojFont('Consolas'),
  PojFont('Segoe UI'),
  PojFont('Noto Sans'),
  PojFont('Noto Serif'),
  PojFont('DejaVu Sans'),
  PojFont('DejaVu Serif'),
  PojFont('Linux Libertine G'),
  PojFont('Linux Biolinum G'),
  PojFont('Taiwanese Serif', legacy: true),
  PojFont('Taiwanese Fixed', legacy: true),
];

/// POJ em Unicode -> código que desenha o mesmo glifo nas fontes antigas.
/// Gerado do cmap de tws.ttf (twf.ttf é igual). O que não está aqui (á, ā, ḿ,
/// ⁿ…) a fonte já aceita em Unicode.
const Map<String, String> _legacyCodes = {
  'a\u030D': '\u00E3', // a̍ = alinevert (ã)
  'A\u030D': '\u00C3', // A̍ = Alinevert (Ã)
  'e\u030D': '\u00E7', // e̍ = elinevert (ç)
  'E\u030D': '\u00C7', // E̍ = Elinevert (Ç)
  'i\u030D': '\u2026', // i̍ = ilinevert (…)
  'I\u030D': '\u0192', // I̍ = Ilinevert (ƒ)
  'o\u030D': '\u00F5', // o̍ = olinevert (õ)
  'O\u030D': '\u00D5', // O̍ = Olinevert (Õ)
  'o\u0358': '\u00AC', // o͘ = odot (¬)
  'ó\u0358': '\u00AF', // ó͘ = odotacute (¯)
  'ò\u0358': '\u00B1', // ò͘ = odotgrave (±)
  'ô\u0358': '\u00B2', // ô͘ = odotcircumflex (²)
  'ō\u0358': '\u00B3', // ō͘ = odotmacron (³)
  'o\u030D\u0358': '\u00B4', // o̍͘ = odotlinevert (´)
  'O\u0358': '\u00A5', // O͘ = Odot (¥)
  'Ó\u0358': '\u00A6', // Ó͘ = Odotacute (¦)
  'Ò\u0358': '\u00A7', // Ò͘ = Odotgrave (§)
  'Ô\u0358': '\u00A8', // Ô͘ = Odotcircumflex (¨)
  'Ō\u0358': '\u00AA', // Ō͘ = Odotmacron (ª)
  'O\u030D\u0358': '\u00AB', // O̍͘ = Odotlinevert («)
  'u\u030D': '\u00FD', // u̍ = ulinevert (ý)
  'U\u030D': '\u00DD', // U̍ = Ulinevert (Ý)
  'm\u0300': '\u2013', // m̀ = mgrave (–)
  'm\u0302': '\u2014', // m̂ = mcircumflex (—)
  'm\u0304': '\u02DC', // m̄ = mmacron (˜)
  'm\u030D': '\u2122', // m̍ = mlinevert (™)
  'M\u0300': '\u2030', // M̀ = Mgrave (‰)
  'M\u0302': '\u0160', // M̂ = Mcircumflex (Š)
  'M\u0304': '\u2039', // M̄ = Mmacron (‹)
  'M\u030D': '\u0152', // M̍ = Mlinevert (Œ)
  'n\u0302': '\u00A3', // n̂ = ncircumflex (£)
  'n\u0304': '\u00A4', // n̄ = nmacron (¤)
  'n\u030D': '\u00F1', // n̍ = nlinevert (ñ)
  'N\u0302': '\u0153', // N̂ = Ncircumflex (œ)
  'N\u0304': '\u0178', // N̄ = Nmacron (Ÿ)
  'N\u030D': '\u00D1', // N̍ = Nlinevert (Ñ)
  '\u1D3A': '\u207F', // ᴺ = nsuperior (ⁿ)
};

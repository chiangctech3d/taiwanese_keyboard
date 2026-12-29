<p align="center">
  <img src="assets/icon/app_icon.png" width="96" alt="Ícone do Teclado Taiwanês">
</p>

<h1 align="center">Teclado Taiwanês</h1>

<p align="center">
  Um teclado na tela para escrever taiwanês em <b>Pe̍h-ōe-jī</b> (POJ)<br>
  em qualquer programa, no Windows e no Mac.
</p>

<p align="center">
  <a href="https://github.com/chiangctech3d/taiwanese_keyboard/releases/latest"><b>⬇ Baixar para Mac</b></a> · <a href="https://apps.microsoft.com/detail/9N82CD435GDR"><b>Windows: Microsoft Store</b></a>
</p>

<p align="center">
  <img src="docs/teclado.png" width="448" alt="O teclado: uma linha de acentos e uma linha de letras">
</p>

---

## Para que serve

Escrever **Tâi-oân-ōe** exige letras que o teclado comum não tem:
**á à â ā a̍ ǎ**, o **o͘**, o **ⁿ**…

O Teclado Taiwanês é uma janelinha que fica por cima das outras. Você
clica no acento, depois na letra, e o caractere aparece **direto onde você
está escrevendo**: Word, navegador, WhatsApp Web, bloco de notas, o que
for. Não precisa copiar e colar, e o cursor continua no seu texto.

## Como usar

<p align="center">
  <img src="docs/teclado-tom-8.png" width="448" alt="Com o tom 8 escolhido, as letras mostram a̍ e̍ i̍ o̍…">
</p>

1. **Clique no acento** (linha de cima). Os números são os tons do POJ.
2. **Clique na letra** (linha de baixo). Ela já mostra como vai ficar.
3. Pronto: o caractere aparece no seu texto, e o acento é desmarcado.

| Tom | Acento | Exemplo |
|:---:|:---:|:---|
| 1 e 4 | sem acento | a, ah |
| 2 | ´ | á |
| 3 | ` | à |
| 5 | ^ | â |
| 7 | ¯ | ā |
| 8 | ˈ | a̍ |
| 9 | ˇ | ǎ |

**Dicas**

- **Letra sem acento:** clique só na letra (útil para o **o͘**).
- **Mudou de ideia?** Clique de novo no acento para desmarcar.
- **Maiúsculas:** toque em **⇧** (vale para uma letra; dois toques travam) ou use o Shift ou o Caps Lock do seu teclado.
- **A− / A+** diminuem ou aumentam o teclado. O tamanho fica salvo.
- **⌫** apaga no programa em que você escreve; segurado, repete.
- Ao abrir, o app avisa se há versão nova.
- **ⁿ** (nasal) nunca leva acento.
- **~ (til):** a última tecla da linha de acentos. Não é tom do POJ; serve para ã, õ, ñ.
- **Fonte do texto:** no topo do teclado, clique no campo e escolha a fonte que você usa no documento. A lista só tem fontes que mostram certo o tom 8 e o ponto do o͘: **Calibri, Cambria, Consolas e Segoe UI** (já vêm no Windows) e Noto Sans, Noto Serif, DejaVu Sans, DejaVu Serif, Linux Libertine G e Linux Biolinum G (gratuitas, precisam estar instaladas). A escolha fica salva.
- **Taiwanese Serif e Taiwanese Fixed** (fontes antigas, de 2001): escolhidas na lista, o teclado digita os códigos próprios delas, então o texto só aparece certo nessa fonte. Elas não têm o tom 9 nem o til.
- **Arial, Times New Roman e Tahoma** mostram o tom 8, mas o ponto do o͘ some atrás da letra seguinte. Verdana, Georgia e Courier New não mostram os sinais. Prefira uma fonte da lista.

## Instalar

### Windows

Pela [**Microsoft Store**](https://apps.microsoft.com/detail/9N82CD435GDR): clique
em Instalar. É a forma mais simples e a única que o Windows 11 não bloqueia.

> Programas abertos **como administrador** não aceitam a digitação de
> outros programas. Neles o teclado não funciona.

### Mac

Na página [**Releases**](https://github.com/chiangctech3d/taiwanese_keyboard/releases/latest):

1. Baixe `teclado-taiwanes-macos.dmg`, abra e arraste o app para
   **Aplicativos**.
2. Na primeira vez o Mac bloqueia a abertura. Tente abrir, depois vá em
   **Ajustes do Sistema → Privacidade e Segurança** e clique em
   **Abrir Mesmo Assim**.
3. Permita o app em **Ajustes do Sistema → Privacidade e Segurança →
   Acessibilidade**. É isso que deixa ele digitar nos outros programas.
   Sem essa permissão, o caractere é copiado e você cola com ⌘V.

> Depois de atualizar, se o teclado parar de digitar, remova o app da
> lista de Acessibilidade (botão **−**) e adicione de novo.

## Privacidade

O app **não coleta nem envia nenhum dado seu**. Ele só digita os caracteres
em que você clica.

A única conexão com a internet é para ver se há versão nova: ao abrir, ele pergunta à Microsoft Store
(no Windows) ou ao GitHub (no Mac) qual é a última versão publicada.

## Encontrou um problema? Tem uma ideia?

Abra uma [**issue**](https://github.com/chiangctech3d/taiwanese_keyboard/issues)
contando o que aconteceu, em qual sistema (Windows ou Mac) e em qual
programa você estava escrevendo. Sugestões também são bem-vindas.

Quer mexer no código? Veja o [guia técnico](docs/DESENVOLVIMENTO.md).

## Licença

Software livre, sob a licença [GPL-3.0](LICENSE).

## Code signing policy

Free code signing provided by [SignPath.io](https://about.signpath.io),
certificate by [SignPath Foundation](https://signpath.org).

- Autor, revisor e aprovador: [chiangctech3d](https://github.com/chiangctech3d)
- Só o executável `teclado_taiwanes.exe`, compilado a partir deste
  repositório pelo GitHub Actions, é assinado.

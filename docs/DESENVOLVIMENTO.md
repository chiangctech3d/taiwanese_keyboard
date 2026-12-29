# Guia técnico

Para quem quer modificar o código, gerar versões ou publicar o app.

## Rodar no seu computador

Requisitos: Flutter (canal stable) e VS Code com a extensão Flutter.

- Windows: Visual Studio 2022 com **Desenvolvimento para desktop com C++**
  e o **Modo de Desenvolvedor** ligado (exigido por plugins do Flutter).
- Mac: Xcode.

```bash
flutter pub get
flutter test
flutter run -d windows   # ou -d macos
```

A tabela de caracteres fica em `lib/data/poj_chars.dart`.

## Gerar os executáveis (GitHub Actions)

- `CI` roda `flutter analyze` e `flutter test` a cada push.
- `Release` compila Windows e Mac. Para publicar uma versão:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Os arquivos aparecem em **Releases** em ~10 minutos. Também dá para rodar
o workflow à mão em **Actions → Release → Run workflow**; os arquivos ficam
como *artifacts* da execução (sem publicar um Release).

## Checklist de teste manual

- [ ] Windows: com o Bloco de Notas em foco, clicar em teclas digita nele e
      o cursor continua lá.
- [ ] Windows: Word e navegador recebem a̍ e o̍͘ corretamente.
- [ ] Segurar Shift físico: letras em maiúsculas; clique digita maiúscula
      sem selecionar texto no app.
- [ ] Caps Lock físico liga as maiúsculas.
- [ ] Acento + letra digita a combinação; letra sozinha sai simples.
- [ ] Com acento escolhido, o ⁿ fica desativado.
- [ ] ⇧ da tela: um toque vale para uma letra; dois toques travam.
- [ ] A+ / A−, entre ⇧ e ⌫, mudam o tamanho da janela; ao reabrir o app o tamanho volta.
- [ ] ⌫ apaga um caractere no app em foco e repete ao segurar.
- [ ] Com versão nova, aparece "Nova versão X" com o botão Baixar.
- [ ] Mac sem permissão: aparece "Copiado — cole com ⌘V" e o botão
      *Permitir* abre os Ajustes.
- [ ] Mac com permissão: digita no TextEdit sem tirar o foco dele.
- [ ] Mac: passar o mouse mostra a dica; fechar a janela encerra o app.
- [ ] Windows: minimizar e restaurar pela barra de tarefas.

## Assinatura do .exe (SignPath)

1. Peça o plano gratuito para open source em <https://signpath.org/apply>.
2. Ative MFA na conta do SignPath e no GitHub.
3. No SignPath: crie o projeto, conecte o *Trusted Build System* do
   GitHub e cole o conteúdo de
   [`.signpath/artifact-configuration.xml`](../.signpath/artifact-configuration.xml)
   como configuração de artefato.
4. No GitHub, em **Settings → Secrets and variables → Actions**:
   - segredo `SIGNPATH_API_TOKEN` (token de API do SignPath);
   - variáveis `SIGNPATH_ORGANIZATION_ID`, `SIGNPATH_PROJECT_SLUG` e
     `SIGNPATH_SIGNING_POLICY_SLUG`.
5. A próxima tag `v*` gera o `.zip` do Windows com o `.exe` assinado. Se a
   política exigir aprovação, aprove o pedido no SignPath em até 1 hora.

Sem essas variáveis, o workflow continua gerando o `.zip` sem assinatura.

## Microsoft Store

1. Crie a conta de desenvolvedor individual (grátis) em
   <https://storedeveloper.microsoft.com> e conclua a verificação de
   identidade.
2. No Partner Center, reserve o nome **Teclado Taiwanês**.
3. Em **Gerenciamento de produto → Identidade do produto**, copie:
   *Package/Identity/Name*, *Package/Identity/Publisher* (começa com
   `CN=`) e *Package/Properties/PublisherDisplayName*.
4. No GitHub, crie as variáveis `MSIX_IDENTITY_NAME`, `MSIX_PUBLISHER` e
   `MSIX_PUBLISHER_DISPLAY_NAME` com esses valores.
5. Rode o workflow **Release** (tag `v*` ou manualmente) e baixe o
   artifact **msix-store**.
6. No Partner Center, crie uma submissão, envie o `teclado-taiwanes.msix`
   em **Pacotes**, preencha a listagem e envie para certificação. Como o
   app usa `runFullTrust` (simula digitação), explique na nota para os
   certificadores que ele digita os caracteres clicados no programa em
   uso, a pedido do usuário.

## Fontes

O teclado digita Unicode; quem encaixa o tom 8 (U+030D) e o ponto do o͘
(U+0358) na letra é a fonte do documento. A lista "Fonte do texto"
(`lib/data/poj_fonts.dart`) só tem fontes aprovadas nos três testes abaixo.
Regra do autor: **nenhum caractere pode encostar no ponto do o͘**; ficar
perto ("quase") pode.

Conferido em 2026-12-29, Windows 11.

**1. Glifos e posição (olho).** Das ~215 famílias instaladas, 22 têm todos os
sinais no `cmap`. Cada uma foi desenhada com as letras de tom 8 e os tons do
o͘ e olhada uma a uma. Reprovadas aqui: Courier New, Liberation Mono e
Liberation Serif (tom 8 ao lado da letra); Segoe UI Variable (ponto em cima do
o); DejaVu Sans Mono (ponto solto, longe); as outras ~190 não têm os sinais
(Verdana, Georgia, Trebuchet MS…).

**2. Ponto x letra seguinte (pixels).** Para cada fonte, o o͘ em todos os tons
(minúsculo e maiúsculo) seguido de cada letra a–z, A–Z e ⁿ: 560 pares, a
160 px. Conta-se as "ilhas" de tinta: se `o͘X` tem menos ilhas que `o͘` + `X`,
a letra encosta no ponto. "Quase" = encosta depois de engordar a tinta 3 px
(folga menor que ~4% do tamanho da letra; em texto de 11 pt parece colado).

| Fonte | Encosta | Quase | Na lista |
|---|---:|---:|:---:|
| Cambria | 0 | 0 | sim |
| Segoe UI | 0 | 0 | sim |
| Noto Sans | 0 | 0 | sim |
| Linux Biolinum G | 0 | 0 | não (teste 3) |
| Calibri | 0 | 29 | sim |
| Consolas | 0 | 41 | sim |
| DejaVu Sans | 14 | 14 | não |
| DejaVu Serif | 21 | 70 | não |
| Noto Serif | 28 | 7 | não |
| Linux Libertine G | 165 | 93 | não |
| Times New Roman | 280 | 14 | não |
| Arial | 294 | 7 | não |

Tahoma, Microsoft Sans Serif e Liberation Sans se comportam como Arial.

**3. Sinais no lugar (pixels).** Cada letra com cada sinal, a 200 px: o sinal
tem de ficar solto da letra e centrado nela. Reprovada: Linux Biolinum G, em
que o traço e o til de m/n saem para a direita ou atravessam a letra (m̄, m̃, M̄,
M̃, N̄) e o tom 8 gruda em A̍ e I̍. As outras da lista passam; na
Taiwanese Serif só o acento do Ó͘ fica um pouco à direita (desenho da fonte).

Limite dos testes: o desenho foi feito pelo Flutter (HarfBuzz), não pelo Word.
Os dois leem as mesmas tabelas da fonte, mas o Word não foi conferido.

**Taiwanese Serif** (2001) não é Unicode: redesenha códigos do Windows-1252.
A tabela `_legacyCodes` foi gerada do `cmap` de `tws.ttf`. Nela o ponto faz
parte do glifo e nenhuma letra encosta (0 de 480 pares; 168 "quase"). A Taiwanese Fixed (`twf.ttf`, mesma tabela)
ficou de fora: 17 pares de maiúsculas encostam.

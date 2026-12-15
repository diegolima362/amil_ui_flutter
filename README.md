# amil_ui

Tema para os widgets nativos do Flutter. Você escolhe a cor, o estilo, a densidade e a fonte, e o `FilledButton`, o `TextField`, o `Card` e os outros já saem com ele, no claro e no escuro. O contraste do texto é calculado a partir da sua cor.

**[Abrir o criador de temas](https://diegolima362.github.io/amil_ui_flutter/)**

Precisa do Flutter 3.44 e do Dart 3.14 ou mais novos. O pacote está na versão 0.1.0, e a API ainda pode mudar. Para atualizar só quando quiser, fixe um commit em `ref` no `pubspec.yaml`.

## Do zero ao app rodando

**1. Instale.** Na pasta do app:

```bash
flutter pub add material_ui material_symbols_icons
```

```bash
flutter pub add amil_ui --git-url=https://github.com/diegolima362/amil_ui_flutter.git
```

Estes dois são opcionais. O `google_fonts` é para usar uma fonte do Google, e o `mix` é para criar componentes próprios. Os widgets nativos não precisam do Mix.

```bash
flutter pub add google_fonts mix
```

No `pubspec.yaml`, confira `uses-material-design: true` dentro de `flutter:`, para os ícones dos widgets nativos. Nos arquivos Dart, importe `package:material_ui/material_ui.dart`, e não `package:flutter/material.dart`.

**2. Crie o tema.** No [criador](#criador), escolha um tema, ajuste e copie o arquivo em **Get code** para `lib/app_theme.dart`. Também dá para escrever só o que muda:

```dart
// lib/app_theme.dart
import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

final appTheme = AmilTheme(
  brand: const Color(0xFF0F766E),
  vibe: AmilVibe.tinted,
  density: AmilDensity.standard,
  font: GoogleFonts.inter,
  radius: 10,
  light: {$background: const Color(0xFFF7F8FA)},
);
```

Use `final`, e não `const`, quando `light`, `dark`, `text` ou `sizes` tiverem valor. Os tokens não podem ser chave de um mapa constante.

**3. Ligue no app.** O `AmilScope` vai no `builder`, para rotas, menus e diálogos também receberem o tema. Não passe `theme` nem `darkTheme` ao `MaterialApp`, porque o `AmilScope` fica por cima deles.

```dart
// lib/main.dart
import 'package:amil_ui/amil_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    builder: (context, child) => AmilScope(theme: appTheme, child: child!),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => AmilNavigation(
    items: const [
      AmilNavItem(label: 'Início', icon: Symbols.home_rounded),
      AmilNavItem(label: 'Ajustes', icon: Symbols.settings_rounded),
    ],
    selected: _tab,
    onSelect: (tab) => setState(() => _tab = tab),
    child: Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'Início' : 'Ajustes')),
      body: ListView(
        // Soma o recuo da barra, para o fim da lista não ficar atrás dela.
        padding: EdgeInsets.all(
          context.space(4),
        ).add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
        children: [
          const TextField(decoration: InputDecoration(labelText: 'Nome')),
          SizedBox(height: context.space(4)),
          FilledButton(onPressed: () {}, child: const Text('Salvar')),
        ],
      ),
    ),
  );
}
```

Com `go_router`, é igual: `MaterialApp.router(builder: ...)`. Num `StatefulShellRoute`, o `child` do `AmilNavigation` é o `navigationShell`.

**4. Use os widgets nativos.** `FilledButton`, `TextField`, `Card`, `Switch`, `showDialog` e os outros já saem com o tema. Para o resto:

| Preciso de | Uso |
|---|---|
| cor | `Theme.of(context).colorScheme` |
| estilo de texto | `Theme.of(context).textTheme` |
| espaço | `context.space(4)` |
| um token, como sucesso ou alerta | `$success.resolve(context)` |

**5. Claro e escuro.** Sem configurar nada, o app segue o aparelho. Para deixar a pessoa escolher, guarde um `ThemeMode` e passe `brightness`:

```dart
AmilScope(
  theme: appTheme,
  brightness: switch (themeMode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => null,
  },
  child: child!,
)
```

Para uma tela sempre escura, ponha outro `AmilScope` com `brightness: Brightness.dark` em volta dela.

**6. iOS e Android.** Também sem configurar: no iOS, barra e painéis flutuantes são de vidro, e no Android são sólidos, com a `NavigationBar` nativa. `surface` fixa um estilo para os dois.

**7. Fontes.** O `google_fonts` baixa a fonte na primeira abertura. No Android, a versão publicada precisa da permissão de internet em `android/app/src/main/AndroidManifest.xml`, que o Flutter só põe na de desenvolvimento:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Num app que precisa abrir sem internet, inclua os arquivos da fonte nos assets. Fonte própria também serve:

```dart
AmilTheme(font: ({textStyle}) => textStyle!.copyWith(fontFamily: 'Minha Fonte'))
```

Para o app parecer nativo em cada sistema, use a fonte do aparelho, San Francisco no iPhone e Roboto no Android. Ela não baixa nada e já traz o espaçamento de letras da Apple:

```dart
AmilTheme(font: systemFont)
```

**8. Ajuste o que o tema não cobre.** `customize` recebe o `ThemeData` pronto e devolve o seu. Serve para mudar um widget nativo ou somar cores que são só do app:

```dart
AmilScope(
  theme: appTheme,
  customize: (theme) => theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(centerTitle: false),
    // Mantenha as extensões do amil_ui e some a sua.
    extensions: [...theme.extensions.values, minhasCores],
  ),
  child: child!,
)
```

**9. Crie um componente próprio com o Mix**, só quando o Flutter não tiver um pronto. Os tokens entram direto no estilo:

```dart
import 'package:amil_ui/amil_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

class Painel extends StatelessWidget {
  const Painel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Box(
    style: BoxStyler()
        .color($card())
        .padding(.all($space4()))
        .borderRadius(.all($radiusLg())),
    child: child,
  );
}
```

**10. Nos testes**, envolva o widget com o `AmilScope`. Sem ele, `AmilNavigation`, `context.space` e os tokens dão erro:

```dart
await tester.pumpWidget(
  MaterialApp(
    builder: (_, child) => AmilScope(theme: appTheme, child: child!),
    home: const HomePage(),
  ),
);
```

## Opções do tema

O arquivo não precisa ter tudo. O token que faltar é calculado a partir destas opções do `AmilTheme`:

| Opção | Efeito | Sem valor |
|---|---|---|
| `brand` | cor principal | azul |
| `secondary` | cor do botão secundário | sai da principal |
| `vibe` | como a cor principal se espalha: `balanced`, `quiet`, `tinted`, `pastel`, `vivid`, `drenched` ou `earthy`. A cor principal não muda | `balanced` |
| `palette` | como seleção, link, foco e gráficos saem da principal: `tonal`, `muted`, `vibrant`, `monochrome`, `analogous` ou `complementary`. Fora de `tonal`, vale por cima de `vibe` | `tonal` |
| `base` | tom dos cinzas: `slate`, `neutral`, `stone`, `olive` ou `mauve`. Vale com `balanced`, `quiet` e `vivid` | `slate` |
| `contrast` | `standard` ou `high`, com 7:1 em texto e 4,5:1 em contorno | segue o sistema |
| `font` | fonte do corpo, como `GoogleFonts.inter` | Public Sans |
| `titleFont` | fonte de `display`, `title` e `heading` | a do corpo |
| `subtitleFont` | fonte de `subheading` | a do corpo |
| `text` | tamanho, peso e altura de linha de cada estilo | padrão |
| `density` | `compact`, `standard` ou `spacious`. Muda o espaço e a altura dos controles, que no toque nunca ficam abaixo de 48 | `standard` |
| `spacing` | unidade de espaço, para ajuste fino | 4 |
| `radius` | raio de botões e campos, com os outros em proporção | 8 |
| `controlRadius` | raio só de botões, campos e chips. 999 dá pílula | o de `radius` |
| `corner` | canto `rounded`, `squircle` (curva contínua) ou `bevel` (cortado) | `rounded` |
| `borderWidth` | borda de cards, menus e diálogos, de 0 a 3. Controles ficam com no mínimo 1 | 1 |
| `elevation` | força das sombras. Zero deixa só as bordas | 1 |
| `shadow` | `AmilShadow.soft()`, `.hard()` (cópia sólida deslocada) ou `.glow()` (brilho) | suave |
| `buttonFill` | botão principal `solid` ou `gradient` | `solid` |
| `background` | desenho no fundo do app: `AmilBackground` com `gradient`, `dots`, `grid` ou `lines`. Some no alto contraste | liso |
| `titleType`, `labelType` | `AmilType` com peso, espaço entre letras e escala dos títulos e dos botões | padrão |
| `iconWeight` | peso dos ícones da Material Symbols, de 100 a 700 | o da fonte |
| `surface` | `adaptive` é vidro no iOS e sólido nas outras plataformas. `glass` e `solid` fixam um estilo em todas. No alto contraste fica sólido | `adaptive` |
| `sizes` | altura dos controles e alvo de toque | padrão |
| `light`, `dark` | valor exato de um token, que vale por cima das opções acima | vazio |

`brightness` e `touch` ficam no próprio `AmilScope`. Sem valor, seguem o aparelho.

Nas telas, `context.space(5)` dá 5 vezes a unidade de espaço, como o `p-5` do Tailwind.

No alto contraste, `primary` continua a cor exata do app, e o texto sobre ela fica no mínimo de 4,5:1.

## Temas prontos

`package:amil_ui/themes.dart` traz `amilPresets`, os mesmos temas da galeria do criador. Para experimentar todos dentro do seu app, abra o seletor de qualquer botão:

```dart
import 'package:amil_ui/themes.dart';

FloatingActionButton(
  onPressed: () => showAmilThemes(context, themes: amilPresets),
  child: const Icon(Icons.palette),
)
```

O app inteiro muda ao tocar num tema, e **App theme** devolve o seu. A escolha não fica salva. Na versão publicada, a função não faz nada. Para ficar com um tema, abra ele na galeria e use **Get code**.

## Componentes próprios

Só o que o Flutter não tem pronto:

| Componente | Uso |
|---|---|
| `AmilNavigation` | no celular, barra de vidro sempre à vista no iOS e a `NavigationBar` nativa no Android. Em tela maior, painel lateral |
| `AmilBadge` | selo de status |
| `AmilGlass` | painel flutuante que segue `surface`, com o vidro do `liquid_glass_widgets`, como o conteúdo de uma folha com `backgroundColor` transparente |

## Criador

Está [no ar](https://diegolima362.github.io/amil_ui_flutter/), em inglês, e o código fica em `example`. Abre na aba Create. Ela muda cores, vibe, fontes, densidade, cantos, bordas, sombra, fundo, contraste e cada token, avisa quando o contraste fica abaixo do mínimo e mostra um app de exemplo em celular, tablet e desktop. **Get code** dá o arquivo Dart. A aba Gallery mostra os temas prontos, e tocar num deles abre o tema em Create. A aba Components mostra os widgets nativos com o tema em edição.

O criador guarda o tema em edição no navegador, e **Reset** volta ao padrão. Para usar em outro computador, leve o arquivo Dart. Para editar com hot reload, rode `flutter run -d chrome` em `example`. Para ver o vidro de verdade, rode no simulador do iPhone, porque a web mostra uma versão mais simples.

## Desenvolver o pacote

```bash
flutter test
```

Os valores padrão dos tokens ficam em `tool/tokens.json`. Depois de mudar um, gere o código:

```bash
dart run tool/generate_tokens.dart
```

Cada envio para a `main` roda os testes e, se passarem, atualiza o criador no GitHub Pages.

## Licença

MIT, no arquivo [LICENSE](LICENSE). As fontes Public Sans e JetBrains Mono têm licença própria, a SIL Open Font License, ao lado dos arquivos.

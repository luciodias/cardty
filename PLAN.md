# Planejamento — `cardty`

Biblioteca Typst para geração procedural de cartas personalizadas para jogos, com suporte a cartas individuais, decks, impressão e corte.

## 0. Estado atual

Legenda: `[x]` implementado, `[~]` parcial, `[ ]` planejado. Refere-se ao núcleo `0.1.0` já commitado no repositório público `luciodias/cardty`, ainda sem submissão ao `typst/packages`.

### Implementado no repositório

- `src/core`: `defaults.typ` (merge profundo, `omit`, `is-auto`), `geometry.typ` (tamanhos de carta, papéis, `to-mm`, frações e slots), `tokens.typ` (tokens, `tint`/`shade`/`mix`/`alpha`, resolução de cores e detecção de ciclos), `random.typ` (LCG determinístico, `make-rng`/`pick-weight`) e `schema.typ` (construtores, resolução de tema/`card-type`/layout/carta, `validate-theme` e `validate-card`).
- `src/style`: `paint.typ` (cores sólidas e gradientes linear/radial/cônico), `texture.typ` (fundos sólidos, gradientes e imagem; texturas procedurais `grain`, `dots`, `grid`, `lines`, `halftone`, `stars`; `tiling` de imagem), `border.typ` (solid, rounded, dashed, double, ornate, chamfered, hex, circle/oval, polygon), `typography.typ` (estilos e ajuste `shrink` por busca binária) e `icon.typ` (ícones de forma, `svg-path`, imagem/`path` e conteúdo Typst).
- `src/render`: `markdown.typ` (cmarker com `raw-typst` desligado por padrão e hooks de estilo) e `card.typ` (render CeTZ em camadas com bleed, clipping básico, slots, badges, pips, rarity-strip, footer, imagens e Markdown).
- `src/builtin`: 7 temas (`default`, `fantasy`, `sci-fi`, `minimal`, `tarot`, `noir`, `pastel`), 7 layouts (`classic`, `full-art`, `split`, `minimal`, `tarot`, `token`, `landscape`), ícones e texturas embutidos.
- `lib.typ` reexporta a API atual de cartas, temas, layouts, componentes, texturas, bordas, ícones, Markdown, geometria, tokens e validação. `typst.toml`, `LICENSE`, `README.md`, `AGENTS.md` e `assets/emblem.svg` foram criados.
- Carta individual compilada com sucesso em teste local usando Typst 0.15.1, CeTZ 0.5.3 e cmarker 0.1.10 (importando `lib.typ` localmente).

### Ainda não implementado

- `src/data/loaders.typ` (JSON/TOML/CSV/YAML/Markdown) e `src/data/deck.typ` (`generator`, `generate-cards`, `deck`, `deck-from`).
- Todo o módulo `src/print/` (imposição, marcas, duplex, provas e plano/lista de corte).
- Saídas de deck (`individual`, `sheet`, `proof`, `content`), metadados via `pdf.attach` e verso em fluxo duplex.
- `docs/manual.typ`, `docs/gallery.typ`, `examples/`, `gallery/` e `tests/` estão vazios; Tytanic, `typst-package-check` e testes automatizados ainda não foram configurados.
- Submissão ao `typst/packages`, auditoria de tamanho/licenças e congelamento da API `0.1.0`.

### Decisões de implementação que diferem da estrutura proposta

- Construtores e resolução de temas, `card-type`, `card-spec`, layouts e validação estão em `src/core/schema.typ`; `src/data/theme.typ` e `src/data/card.typ` não existem como módulos separados.
- Layouts embutidos são descritores de dados em `src/builtin/layouts.typ`; slots e componentes são renderizados em `src/render/card.typ`, sem os módulos separados `render/layers.typ`, `render/components.typ`, `render/layouts.typ` e `render/frame.typ`.
- O recorte básico é feito no canvas/render de `card.typ`; o `clip` do CeTZ ainda não foi isolado em um módulo de moldura nem testado em folhas N-up.
- `fit-text` público implementa apenas `policy: "shrink"`; as políticas `truncate`/`wrap`/`overflow` seguem planejadas.

## 1. Referências e versões alvo

- **Typst:** 0.15.1 atual; mínimo `0.15.0`.
- **CeTZ:** 0.5.3 (documentação oficial em `https://cetz-package.github.io/docs/`).
- **cmarker:** 0.1.10 para CommonMark/Markdown (exige Typst 0.15.0).
- **Diretrizes de pacote:** `https://github.com/typst/packages/blob/main/docs/`.

Recursos relevantes das versões atuais:

| Recurso | Onde | Uso no `cardty` |
| --- | --- | --- |
| `canvas`, `draw`, `content`, `group`, `scope`, `on-layer`, `floating` | CeTZ 0.5.3 | Composição das cartas em camadas com coordenadas e âncoras |
| `rect`, `circle`, `polygon`, `n-star`, `grid`, `line`, `svg-path`, `compound-path`, `merge-path` | CeTZ 0.5.3 | Fundos, bordas, ornamentos, texturas procedurais e ícones |
| `boolean` | CeTZ 0.5.1+ | Uniões, interseções e recortes de formas decorativas |
| `clip` | CeTZ 0.5.3 | Recortar texturas/imagens na forma da carta e da borda |
| `content.wrap` / estilo `wrap` | CeTZ 0.5.0+ | Aplicar tipografia e cor ao conteúdo renderizado |
| `register-mark`, `anchor`, `border-anchor`, coordenadas relativas | CeTZ 0.5.3 | Marcas customizadas, posicionamento por âncoras e slots |
| `styles` (`set-style`, herança, `resolve`) | CeTZ 0.5.3 | Sistema de estilos reutilizáveis e sobrescritas |
| `make-ctx` | CeTZ 0.5.3 | Reutilizar contexto de desenho fora de um canvas |
| `tiling` | Typst 0.15 | Texturas repetidas nativas, substituindo `pattern` |
| `curve` | Typst 0.15 | Curvas nativas, substituindo `path` |
| `page(bleed:)` + `TrimBox` | Typst 0.15 | Sangria e caixa de corte em PDF |
| `path` | Typst 0.15 | Permitir que o pacote acesse imagens/arquivos externos do usuário |
| `pdf.attach` | Typst 0.15 | Opcional: embutir manifesto do deck/lista de corte no PDF |
| `cmarker.render` | 0.1.10 | Textos ricos em Markdown |

## 2. Objetivos e escopo

### Objetivos

1. Definir cartas por dados e temas reutilizáveis, com padrões em camadas e sobrescritas pontuais.
2. Renderizar cartas individuais em tamanho exato, com sangria, área segura e opção de marcas.
3. Gerar decks procedurais determinísticos a partir de funções, dados JSON/TOML/CSV/YAML e Markdown.
4. Oferecer componentes e layouts reutilizáveis, além de permitir layouts e componentes do usuário.
5. Fornecer fluxo de impressão e corte: imposição em folhas, marcas de corte/sangria/registro, frente e verso, provas e calibração.
6. Publicar como pacote em `@preview/cardty`, seguindo as regras de `typst/packages`.

### Não objetivos

- Motor de regras de jogos, balanceamento ou simulação.
- Edição de imagens, separação de cores profissional ou garantia de PDF/X.
- Driver de impressora ou integração direta com plotters de corte.
- Distribuição de fontes ou bibliotecas grandes de arte (restrições do Typst/packages).

### Critérios de sucesso

- Exemplo mínimo compila e gera uma carta com dimensões exatas e sangria correta.
- Um deck de pelo menos 100 cartas compila em tempo aceitável e gera folhas imposicionadas corretas.
- Todos os recursos pedidos (fundos, texturas, cores, bordas, ícones, imagens, fontes, Markdown, padrões, tamanhos, decks, impressão/corte) têm API documentada e exemplo compilável.
- Testes automatizados cobrem geometria, mesclagem de padrões, Markdown, marcas e duplex.
- Pacote passa em `typst-package-check` e nos limites de tamanho (bundle 15 MiB, arquivo 30 MiB).

## 3. Arquitetura do pacote

Fluxo principal:

```
dados (Typst/JSON/TOML/CSV/YAML/Markdown)
  -> normalização e validação
  -> resolução de tema, tokens e padrões
  -> posicionamento em slots/layout
  -> renderização em camadas com CeTZ
  -> página única | folha de impressão | deck
  -> PDF/PNG (prova)
```

Estrutura de módulos atual/proposta (`[x]` implementado, `[ ]` planejado):

```
cardty/
  typst.toml                  # [x] metadados do pacote
  LICENSE                     # [x] MIT
  README.md                   # [x] status público atual
  AGENTS.md                   # [x] guia de desenvolvimento
  lib.typ                     # [x] somente reexportações públicas
  assets/emblem.svg           # [x] arte vetorial de teste/demonstração
  src/
    core/
      defaults.typ            # [x] merge profundo, omit, is-auto
      tokens.typ              # [x] cores, aliases, derivações, detecção de ciclos
      geometry.typ            # [x] mm, tamanhos, papéis, frações, slots
      schema.typ              # [x] construtores e resolução/validação
      random.typ              # [x] PRNG determinístico com seed
    data/
      loaders.typ             # [ ] JSON/TOML/CSV/YAML e Markdown
      deck.typ                # [ ] generator, deck, paginação e metadados
    style/
      paint.typ               # [x] cores, gradientes, preenchimentos e traços
      texture.typ             # [x] tiling, imagens repetidas, texturas procedurais
      border.typ              # [x] formas, raios, bordas múltiplas e ornamentos
      typography.typ          # [x] estilos de texto e ajuste a caixas
      icon.typ                # [x] registro de ícones e renderização
    render/
      markdown.typ            # [x] adaptador cmarker + mapeamento de estilos
      card.typ                # [x] render CeTZ, slots, componentes e bleed
    print/
      sheet.typ               # [ ] imposição N-up
      marks.typ               # [ ] corte, sangria, registro, dobra e barra de cor
      duplex.typ              # [ ] alinhamento frente/verso e espelhamento
      proof.typ               # [ ] provas, guias e folha de calibração
      plan.typ                # [ ] cálculo de plano/lista de corte sem renderizar
    builtin/
      themes.typ              # [x]
      layouts.typ             # [x]
      icons.typ               # [x]
      textures.typ            # [x]
  docs/                       # [ ] vazio; manual e galeria
  examples/                   # [ ] vazio
  gallery/                    # [ ] vazio
  tests/                      # [ ] vazio; tytanic
```

Nota: `core/schema.typ` concentra o que a proposta inicial distribuía entre `data/theme.typ` e `data/card.typ`; `render/card.typ` concentra slots/componentes/frame.

Regra: `lib.typ` importa apenas os símbolos públicos. Módulos internos usam nomes com prefixo ou não são reexportados.

## 4. Modelo de dados

São dicionários Typst normalizados por funções construtoras. O modelo é imutável e funcional: registro e tema são passados como dados, sem estado global mutável, garantindo compilação determinística e reutilização.

### 4.1 Tema (`theme`)

```typst
#let tema = cardty.theme(
  base: cardty.themes.fantasy,
  palette: (
    accent: rgb("#c9a227"),
    ink: rgb("#1b1b1f"),
    paper: rgb("#f4ecd8"),
  ),
  tokens: (
    title-color: "@accent",
    frame-color: "@ink",
  ),
  card: (
    size: "poker",
    bleed: 3mm,
    safe: 4mm,
    background: (kind: "gradient", from: "@paper", to: rgb("#d8c7a3")),
    texture: (kind: "tiling", name: "paper-grain", opacity: 12%),
    border: (kind: "ornate", paint: "@frame-color", thickness: 0.8pt),
  ),
  typography: (
    title: (font: "Libertinus Serif", size: 13pt, weight: "bold"),
    body: (font: "Libertinus Serif", size: 8pt, leading: 0.55em),
    footer: (font: "Libertinus Sans", size: 6pt),
  ),
  layouts: (default: "classic"),
  components: (
    title: (align: center, inset: 2mm),
  ),
  icons: (
    sword: (source: "svg-path", path: "M ... Z", paint: "@accent"),
  ),
)
```

Campos do tema:

- `base`: tema pai opcional; herança por cópia profunda.
- `palette`: cores nomeadas; aceita hex, `rgb`, `luma` e, quando suportado, `cmyk`.
- `tokens`: aliases e derivações resolvidos sob demanda; strings `"@nome"` e helper `token("nome")`; suporte a `tint(token("accent"), 20%)`, `shade(...)`, `mix(...)`; detecção de ciclo com erro claro.
- `card`: padrões de tamanho, sangria, área segura, fundo, textura, borda e orientação.
- `typography`: estilos nomeados de texto.
- `layouts` / `components`: referências nomeadas e padrões por componente.
- `icons`: registro de ícones do tema; também pode referenciar o registro global embutido.

### 4.2 Tipo de carta / template (`card-type`)

```typst
#let magia = cardty.card-type(
  name: "Spell",
  theme: tema,
  layout: "classic",
  defaults: (
    cost: 1,
    rarity: "common",
    art: (fit: "cover", focus: 50%),
    text: (flow: "shrink", min-size: 6pt),
  ),
  slots: (
    cost: (anchor: "north-west", inset: 2mm),
    title: (anchor: "north", inset: 2mm),
    art: (anchor: "center", height: 42%),
    body: (anchor: "south", height: 34%),
  ),
  generate: dados => (
    title: dados.name,
    body: dados.effect,
  ),
)
```

Um `card-type` define padrões, layout, slots e transformação opcional dos dados de entrada.

### 4.3 Carta (`card`)

```typst
#cardty.card(
  magia,
  (
    id: "fireball-001",
    name: "Bola de Fogo",
    cost: 3,
    rarity: "rare",
    flavor: "**Dano:** 2d6 de fogo. _O ar estala._",
    art: image("art/fireball.png"),
  ),
  overrides: (
    background: (kind: "image", image: image("art/bg.jpg"), fit: "cover"),
    border: (kind: "double", paint: "@accent"),
  ),
)
```

Campos reservados: `id`, `slug`, `size`, `orientation`, `bleed`, `safe`, `theme`, `layout`, `layers`, `components`, `overrides`. Campos livres alimentam slots, componentes e textos Markdown.

Camadas ordenadas (z crescente):

1. Fundo com sangria (`bleed`) e recorte na forma externa.
2. Textura/overlay procedural ou de imagem.
3. Arte/imagem principal e molduras internas.
4. Borda e ornamentos (podem ser interna ou externa).
5. Slots de conteúdo (título, custo, tipo, texto, atributos, rodapé).
6. Overlays de acabamento (faixas de raridade, selos, brilho).
7. Marcas de impressão somente no modo folha/slug, fora da área da carta.

Cada camada deve poder ser:

- um descritor de estilo embutido (`kind`), ou
- um componente nomeado/descritor `component`, ou
- uma função `(ctx, regiao) => ...` avançada que desenha com CeTZ.

### 4.4 Primitivas visuais

- **`paint`:** cor sólida, gradiente linear/radial/cônico, tiling, referência a token, com opacidade.
- **`background`:** `fill`, `gradient`, `image` (`fit`, `focus`, `position`), `tiling`, `procedural`; sempre recortado pela forma da carta e estendido até a sangria.
- **`texture`:** `tiling` nativo do Typst 0.15, imagem repetida com escala em mm, textura procedural CeTZ (`grid`, linhas, pontos, estrelas, ruído determinístico), `opacity`, `transform`, `clip: "trim" | "bleed"`.
- **`border`:** forma (`rect`, `rounded`, `chamfered`, `circle`, `hex`, `svg-path`), espessura, cor, tracejado, raio, `inset`, bordas duplas/múltiplas, ornamentos de canto/âncora; clipping da arte pela borda quando desejado.
- **`icon`:** `svg-path` CeTZ, ativo SVG/PNG via `path` ou `content`, ou conteúdo Typst; tamanho, cor/tinta, `fit`, âncora, rotação; registro nomeado com fallback de erro claro.
- **`typography`:** família, tamanho, peso, estilo, tracking, leading, alinhamento, cor, versalete, caixa alta, margens; políticas de ajuste (`fit`: `shrink`, `truncate`, `wrap`, `overflow`) com medição via `measure`/`layout`.
- **`markdown`:** string CommonMark processada por `cmarker.render`, com escopo de show rules e mapeamento de tags/classes para o estilo do card. Suporte planejado: ênfase, forte, riscado, `<mark>`, `<sub>`, `<sup>`, `<br>`, listas, citações, tabelas e links; imagens Markdown resolvidas por caminho/asset seguro. `raw-typst` desabilitado por padrão para dados não confiáveis; habilitável explicitamente. Aceitar também `content` Typst diretamente.

### 4.5 Padrões e precedência

Mesclagem profunda de dicionários; listas substituem por padrão, com helpers explícitos `append`/`prepend` para camadas e componentes.

Ordem de precedência (menor para maior):

1. Padrões da biblioteca.
2. Preset de tamanho.
3. Tema base e tema derivado.
4. `card-type` / template.
5. Layout.
6. Padrões de componente.
7. Dados da instância.
8. `overrides` da carta.
9. Argumentos da chamada de renderização.

Valores `auto`/`inherit` resolvem pela camada anterior. Referências a tokens são resolvidas após o merge para permitir que um tema sobrescreva apenas a paleta.

### 4.6 Deck e geração procedural

**Status:** planejado; `src/data/deck.typ` e `src/data/loaders.typ` ainda não existem. O PRNG determinístico (`make-rng`/`pick-weight`) já está implementado em `src/core/random.typ`.

```typst
#let gerador = cardty.generator(
  type: magia,
  seed: 2026,
  pool: (name: ("Bola de Fogo", "Escudo Arcano"), cost: (1, 2, 3)),
  build: dados => (body: "**Dano:** " + str(dados.cost) + "d6"),
)

#cardty.deck(
  gerador,
  count: 60,
  mode: "sheet",
  paper: "a4",
  columns: 3,
  rows: 3,
  bleed: 3mm,
  safe: 4mm,
  gutter: 4mm,
  marks: (crop: true, bleed: true, registration: true),
)
```

- PRNG determinístico implementado em Typst com `seed`; mesma seed e dados geram o mesmo deck.
- Restrições: unicidade de `id`, pools ponderados, raridade, limites de cópia, validação de campos obrigatórios.
- Entrada externa: `deck-from(path)` lê JSON/TOML/CSV/YAML e arquivos Markdown usando o tipo `path` do Typst 0.15; caminhos resolvidos no momento da criação do `path`, sem depender de strings internas do pacote.
- Modos de saída: `individual` (uma carta por página), `sheet` (N-up), `proof` (folha de contato), `content` (apenas conteúdo para embutir).
- Metadados do deck: título, autor, edição, seed, versão, lista de cartas; opcionalmente anexar JSON via `pdf.attach`.

### 4.7 Validação e diagnóstico

**Status:** `validate-theme` e `validate-card` já estão implementados e retornam `(ok: bool, errors: (...), warnings: (...))`. `plan` e diagnósticos de impressão/texto dependem dos módulos de print e de tipografia ainda pendentes.

- `validate-card` e `validate-theme` retornam diagnóstico com `ok`, lista de erros e lista de avisos.
- `plan` calcula sem renderizar: dimensões finais, linhas/colunas, páginas, se a carta cabe na folha, se `gutter < 2 * bleed`, se área segura é maior que a carta, se textos podem estourar.
- Erros com contexto: caminho do campo, valor recebido e valor esperado.
- Avisos de compatibilidade: fonte ausente não é detectável de forma confiável, então documentar fontes recomendadas e fornecer fallback explícito.

## 5. Renderização com CeTZ

- Coordenadas internas em mm, origem no canto inferior esquerdo da área de corte (trim), eixo Y para cima, como no CeTZ; helpers para converter de coordenadas de página/topo quando necessário.
- Dimensões: `trim` = tamanho final; `bleed` expande o fundo; `safe` define a área de conteúdo; `slug` é a margem externa para marcas.
- Usar `canvas` com largura/altura explícitas e contentores `block`/`place` para garantir que o canvas ocupe exatamente a página, sem margens automáticas.
- Agrupar cada carta em `group` nomeado e usar âncoras para slots; evitar depender de nomes globais conflitantes entre cartas na mesma folha (prefixar nomes por ID/slug).
- Usar `clip` do CeTZ 0.5.3 para recortar texturas, imagens e fundos na forma da borda; testar custo de performance em decks grandes.
- Usar `content(..., anchor: ...)` com `wrap` para aplicar estilo ao conteúdo Markdown.
- Borda desenhada em coordenadas de corte; arte estendida até bleed; elementos decorativos que extrapolam devem ser recortados no limite de bleed.
- Sombra/brilho: simular com cópias deslocadas ou gradientes estáticos, sem depender de filtros inexistentes.
- Layouts embutidos iniciais: `classic`, `full-art`, `split`, `minimal`, `tarot`, `token`, `landscape`; todos expressos como dados + componentes, não como funções monolíticas.
- Componentes iniciais: `title`, `cost`, `art`, `type-line`, `body`, `stat`, `pip-row`, `badge`, `rarity-strip`, `footer`, `divider`, `ribbon`, `flavor`, `collector-info`.

## 6. API pública proposta

```typst
#import "@preview/cardty:0.1.0"

#cardty.theme(...)
#cardty.card-type(...)
#cardty.layout(...)
#cardty.component(...)
#cardty.icon(...)
#cardty.texture(...)
#cardty.border(...)
#cardty.card(type, data, overrides: (:))
#cardty.deck(source, mode: "sheet", ..args)
#cardty.print-sheet(cards, paper: "a4", ..args)
#cardty.markdown(text, style: (:))
#cardty.fit-text(content, box, policy: "shrink")
#cardty.proof(sheet)
#cardty.calibration-page(paper: "a4")
#cardty.cut-list(sheet)
#cardty.plan(sheet)
#cardty.deck-from(path)
```

Implementado atualmente em `lib.typ`: `theme`, `card-type`, `layout`, `component`, `icon`, `texture`, `border`, `card-spec`, `resolve-card`, `card`, `markdown`, `fit-text`, `validate-theme`, `validate-card`, além dos aliases de builtins (`themes`, `layouts`, `icons`, `textures`) e helpers de geometria/tokens. Planejados e ainda não exportados: `generator`, `generate-cards`, `deck`, `deck-from`, `print-sheet`, `proof`, `calibration-page`, `cut-list` e `plan`.

Acesso a builtins via `cardty.themes`, `cardty.layouts`, `cardty.icons`, `cardty.textures`.

## 7. Tamanhos de carta

Presets iniciais em mm (valores exatos configuráveis):

| Nome | Largura × Altura |
| --- | --- |
| `poker` | 63,5 × 88,9 |
| `bridge` | 57,15 × 88,9 |
| `euro` | 59 × 91 |
| `tarot` | 70 × 120 |
| `mini` | 44 × 64 |
| `square` | 70 × 70 |
| `jumbo` | 88 × 125 |
| `business` | 85 × 55 |
| `token` | 50 × 50 |

- Tamanho customizado: `(width: 80mm, height: 120mm)` ou par de comprimentos.
- `orientation: "portrait" | "landscape"` troca largura/altura; `auto-rotate` na folha pode girar 90° para melhor aproveitamento, registrando a rotação no plano de corte.
- `page-size` do pacote é sempre independente da folha de impressão.

## 8. Impressão e corte

### 8.1 Geometria

- `trim`: retângulo final da carta.
- `bleed`: extensão além do trim, padrão 3 mm; fundo/arte preenchem até o limite.
- `safe`: recuo interno para texto e elementos críticos, padrão 3–4 mm.
- `gutter`: espaço entre cartas na folha; deve considerar corte e sangria.
- `slug`: espaço externo para marcas, rótulos e barras de cor.
- Modos de página:
  - **Trim/POD:** página do tamanho da carta, usando `page(bleed:)` para gerar `TrimBox` em PDF quando não há marcas externas.
  - **Folha com marcas:** página do tamanho do papel (ou mídia customizada), posições explícitas, marcas desenhadas no slug. Em PDF, `TrimBox` é por página; em folhas N-up a definição do corte é feita pelas marcas, não por múltiplos TrimBox.

### 8.2 Imposição de folha

```typst
#cardty.print-sheet(
  cartas,
  paper: "a4",
  margin: 10mm,
  columns: 3,
  rows: 3,
  gutter: 4mm,
  bleed: 3mm,
  safe: 4mm,
  orientation: "auto",
  align: center,
  marks: (
    crop: true,
    bleed: true,
    safe: false,
    registration: true,
    color-bar: true,
    fold: false,
    labels: true,
  ),
  cut-mode: "auto",
  proof: false,
)
```

- Cálculo automático de linhas/colunas quando omitido; relatório de aproveitamento.
- Centralização do bloco na folha; margem mínima para marcas.
- `cut-mode`:
  - `per-card`: marcas de corte por carta, exige espaço no gutter.
  - `grid`: linhas compartilhadas para cortes alinhados; válido com gutter zero/pequeno, mas exige tratamento de bleed compartilhado.
  - `auto`: escolhe por carta/grade e emite avisos quando `gutter < 2 * bleed` ou quando sangrias vizinhas conflitam.
- Quebra automática em várias folhas; ordem de preenchimento configurável (linha/coluna).
- Para decks, ordem de corte e empilhamento (`cut-and-stack`) e lista de cartas por folha.

### 8.3 Marcas e provas

- Marcas de corte (crop) posicionadas fora do bleed, comprimento/offset/espessura configuráveis; padrão próximo de 5 mm de comprimento, 3,175 mm de offset e 0,1–0,25 pt.
- Marcas de sangria (outline), área segura (outline), linha de dobra, marcas de registro nos quatro lados e barra de cor CMYK/cinza.
- Knockout branco/transparente ao redor das marcas para não imprimir sobre arte.
- `proof: true` adiciona guias coloridas, rótulos de slot, ID da carta, seed e avisos; nunca usar em produção.
- Folha de calibração: régua de 100 mm, quadrado de 25 mm, círculo, linha de 1 pt, gradiente, escala de cinza, marcas de corte e cantos arredondados para testar escala 100% da impressora.
- Rótulos de slug: nome do deck, versão, seed, página, intervalo de cartas.

### 8.4 Frente e verso (duplex)

- `duplex: none | "long-edge" | "short-edge"`.
- Cada carta pode ter `back` próprio (tema, arte, texto ou layout) ou um verso padrão do deck.
- Cálculo de pares frente/verso respeitando orientação da folha, espelhamento horizontal/vertical e offset de registro.
- Marcas de registro frente/verso alinhadas; verso com bleed próprio.
- Validação de quantidade ímpar e de cartas sem verso; geração de páginas em branco quando necessário.
- Lista de corte indica frente e verso por posição.

### 8.5 Ajudas avançadas

- `plan(...)`: retorna dimensões, grade, páginas, alertas e uso de papel sem desenhar.
- `cut-list(...)`: retorna estrutura por folha com coordenadas de corte, IDs, rotação e lado.
- `grid-guides(...)`: grades de corte compartilhadas.
- `calibration-page(...)`: página de teste de escala e cor.
- `proof(...)`: sobreposição de guias e rótulos.
- `card-sheet(...)` / `back-sheet(...)`: composição explícita para fluxos customizados.
- Funções puras de geometria para usuários avançados: `sheet-layout`, `card-positions`, `mirror-for-duplex`.

### 8.6 Limitações documentadas

- O Typst não define múltiplos `TrimBox` por página; em folhas N-up o corte é guiado pelas marcas.
- O pacote não garante conformidade PDF/X, perfis ICC ou separação de cores; documentar fluxo recomendado de impressão e teste com a gráfica.
- Impressoras podem escalar PDFs; a folha de calibração deve ser usada com escala 100%.

## 9. Estrutura de repositório e conformidade com `typst/packages`

Para submissão, copiar o conteúdo para `packages/preview/cardty/0.1.0/` no repositório `typst/packages` (sem submódulos Git).

### `typst.toml` inicial

Arquivo já criado no repositório com os metadados reais:

```toml
[package]
name = "cardty"
version = "0.1.0"
entrypoint = "lib.typ"
authors = ["Lucio Dias <https://github.com/luciodias>"]
license = "MIT"
description = "Compose print-ready cards and decks procedurally."
repository = "https://github.com/luciodias/cardty"
compiler = "0.15.0"
keywords = ["cards", "deck", "print", "cetz", "markdown"]
categories = ["visualization"]
exclude = ["/docs/*", "/tests/*", "/examples/*", "/gallery/*", "*.pdf"]
```

- `name`: `cardty`, sem a palavra "typst" e sem nome canônico genérico.
- `version`: SemVer; começar em `0.1.0`, incrementar minor por recursos e patch por correções.
- `entrypoint`: `lib.typ` apenas reexporta API pública.
- `description`: uma frase curta, imperativa, sem "Typst"/"package".
- `compiler`: `0.15.0` mínimo devido a `tiling`, `page(bleed:)`, `path` e `cmarker`.
- `categories`: validar contra `CATEGORIES.md` do repositório antes de submeter.
- `exclude`: documentação, testes, exemplos e PDFs não vão para o bundle, mas continuam no archive desde que commitados.
- Licença: código em MIT (ou MIT-0); assets de exemplo em CC0/CC-BY; verificar compatibilidade com CeTZ (LGPL-3.0-or-later) e cmarker (MIT) e incluir avisos/atribuições necessárias.

### Arquivos obrigatórios e documentação

- `README.md` com descrição, exemplos atualizados e compiláveis usando import absoluto `@preview/cardty:0.1.0` (criado; ainda descreve apenas o núcleo de cartas).
- `LICENSE` coerente com o campo `license` (criado, MIT).
- Manual em `docs/manual.typ` e galeria em `docs/gallery.typ`; linkar no README (pendente; `docs/` vazio).
- `AGENTS.md` com instruções de desenvolvimento e armadilhas do Typst (criado).
- Fontes não podem ser distribuídas pelo pacote: usar fontes padrão do Typst nos exemplos e documentar fontes OFL recomendadas, instalação com `--font-path` e uso no app web.
- Imagens e arquivos do usuário: aceitar `content` (por exemplo `image("...")`) ou `path` do Typst 0.15; nunca tentar resolver strings de caminho dentro do pacote.
- Tamanho: manter bundle bem abaixo de 15 MiB e archive abaixo de 30 MiB; incluir apenas ícones/recursos mínimos e de licença clara.

### Padrões de código

- Kebab-case para funções e variáveis, indentação de 2 espaços.
- Exemplos e README com import absoluto; imports internos relativos.
- Testes e ferramentas de build fora do bundle.
- Não usar submódulos; não commitar artefatos de compilação.

## 10. Testes e QA

- **Tytanic** para testes de compilação e regressão visual (PNG/SVG em PPI fixa).
- **typst-package-check** antes de cada release.
- Testes unitários de geometria: tamanhos, bleed, safe, grid, páginas, rotação, duplex.
- Testes de merge/precedência e resolução de tokens (incluindo ciclos e tokens ausentes).
- Testes de Markdown: cada elemento suportado, tabelas, links, imagens, `raw-typst` desligado, fallback e texto longo com shrink/truncate.
- Testes visuais: carta clássica, full-art, tarot, textura procedural, clipping de borda, ícone SVG, borda dupla, tema derivado.
- Testes de impressão: folha A4 3×3, corte por carta vs grade, `gutter < 2 * bleed`, frente/verso, marcas, prova e calibração.
- Testes de deck: seed determinístico, unicidade de IDs, 100+ cartas, entrada JSON/CSV/Markdown.
- Matriz de compatibilidade: Typst 0.15.0 e 0.15.1 com CeTZ 0.5.3 e cmarker 0.1.10.
- Checklist manual: abrir PDFs em visualizador, conferir `TrimBox`, tamanho físico com régua após impressão em escala 100%, comparação de cores e margens de corte.

## 11. Roadmap

### Marco 0 — Fundação

- [x] Criar `typst.toml`, `lib.typ`, licença, README inicial e estrutura de módulos.
- [x] Implementar geometria, presets de tamanho, merge profundo, tokens e validação inicial.
- [x] Renderizar uma carta mínima via CeTZ com fundo, borda e página no tamanho exato (compilação verificada localmente).
- [ ] Configurar Tytanic e `typst-package-check`.

### Marco 1 — Sistema visual

- [x] Fundos sólidos, gradientes (linear/radial/cônico) e fundos de imagem.
- [x] Texturas procedurais (`grain`, `dots`, `grid`, `lines`, `halftone`, `stars`) e imagens repetidas via `tiling`.
- [~] Bordas e formas (solid, rounded, dashed, double, ornate, chamfered, hex, circle/oval, polygon), raios e ornamentos; recorte básico no render, faltando validar `clip` CeTZ em todos os casos.
- [x] Ícones via forma, `svg-path`, imagem/`path` e conteúdo Typst.
- [~] Tipografia e Markdown com cmarker (`raw-typst` desligado por padrão); ajuste `shrink` implementado, políticas `truncate`/`wrap`/`overflow` pendentes.
- [x] Layout `classic` e componentes essenciais; layouts adicionais (`full-art`, `split`, `minimal`, `tarot`, `token`, `landscape`) e componentes de badge/pips/raridade também implementados.

### Marco 2 — Dados, temas e decks

- [x] `card-type`, herança de temas, `overrides` e registros nomeados.
- [ ] Loaders JSON/TOML/CSV/YAML/Markdown.
- [ ] Gerador procedural com seed e validação de unicidade/restrições (PRNG base já existe em `src/core/random.typ`).
- [x] Layouts adicionais e componentes de atributos/raridade.
- [ ] Modos de saída `individual`, `sheet`, `proof` e `content` (o render de carta individual já existe via `card`).

### Marco 3 — Impressão e corte

- [ ] Imposição N-up, margens, gutter, rotação e múltiplas folhas.
- [ ] Marcas de corte/sangria/segurança/registro/barra de cor.
- [ ] `page(bleed:)` para modo POD e folha com slug para modo gráfico.
- [ ] Frente/verso, duplex, espelhamento e registro.
- [ ] `plan`, `cut-list`, `proof` e folha de calibração.

### Marco 4 — Estabilização e publicação

- [x] Estrutura inicial do repositório público, `typst.toml`, `README.md`, `LICENSE` e `AGENTS.md` preparados.
- [ ] Documentação completa, manual PDF, galeria e exemplos compiláveis.
- [ ] Testes de regressão visual e de performance com decks grandes.
- [ ] Auditoria de tamanho, licenças, acessibilidade básica e compatibilidade.
- [ ] Revisão de API e congelamento para `0.1.0`.
- [ ] Submissão ao `typst/packages` via PR com sparse checkout.

## 12. Riscos e decisões abertas

**Status das decisões abertas:**

- Item 1: recorte básico já funciona no render; validação de performance e em folhas N-up pendente.
- Itens 2, 3 e 5: pendentes junto com os módulos de impressão e a documentação.
- Item 4: `page(bleed:)` foi validado localmente em página única no Typst 0.15.1; folhas N-up pendentes.
- Item 6: `raw-typst: false` já é o padrão em `markdown`; definição do subconjunto seguro e mensagens de erro pendente.
- Item 7: o bundle atual é pequeno; auditoria final de tamanho e recursos pendente.
- Item 8: `LICENSE` MIT criada; auditar avisos/atribuições de CeTZ e cmarker antes da submissão.

1. **Recorte com CeTZ `clip`:** validar performance e comportamento em cartas com muitas camadas e em folhas N-up. Fallback: limitar recortes ao fundo/textura e usar formas nativas para conteúdo.
2. **Bleed compartilhado em grade:** definir política padrão para `gutter < 2 * bleed`; recomendação inicial é exigir gutter suficiente ou avisar e recortar sangria no ponto médio.
3. **Fontes:** não podem ser empacotadas; exemplos devem funcionar com fontes padrão. Definir fallback explícito e documentar.
4. **Metadados de impressão:** `TrimBox` via `page(bleed:)` cobre página única; folhas N-up dependem de marcas. Confirmar comportamento no Typst 0.15.1 e documentar.
5. **Cor:** avaliar suporte real a CMYK no Typst atual; se insuficiente, documentar fluxo RGB + prova física e deixar barra de cor/calibração como auxílio.
6. **Markdown não confiável:** manter `raw-typst` desligado por padrão; definir subconjunto seguro e mensagens de erro.
7. **Tamanho do pacote:** limitar recursos embutidos a ícones vetoriais pequenos e exemplos sem imagens pesadas; usar assets gerados proceduralmente nos testes.
8. **Compatibilidade de licenças:** CeTZ é LGPL-3.0-or-later; o pacote pode depender dela, mas a licença e a documentação devem deixar claro o uso e não copiar código sem atribuição.

# GTA VI Story Mode v1.1.1

> **Want to replay the story but don't feel like crossing the whole map again? Use Story Mode and jump straight into your missions.**

A Luau script for **VISE** that makes GTA VI's story easier to play: a menu with the missions **currently available** in your save and a teleport to each mission's start, plus "call my car" and "go home to sleep".

---
☕ **[BUY ME A COFFEE](https://buymeacoffee.com/marcelohcoe)**

You can buy me a coffee to support and keep developing GTA VI Story Mode. Remember, the mod is free and will always remain free!
## Features

- **Available missions:** only the missions the game marks as unlocked in your save. Main missions come first (story order), then optional ones. Pick one and you are teleported to its start. Missions with several start points let you choose one.
- **Doesn't touch your progress:** the script only reads the story state and teleports. The mission starts normally at its marker.
- **Call car** (free, no app, no money):
  - *Call my car:* brings your character's car to a nearby street. Jason's default is the '70 Vapid Ganado. Sit in any car and pick **"Mark this car as mine"** to use that one instead. It is saved per character.
  - *Call last car:* brings the last vehicle you used.
  - It never spawns a new car; it moves your existing one, mods included.
- **Go home:** teleports you to the current chapter's safehouse, to sleep or save.
- **Your game's language:** menus and messages follow the game language automatically: English, Português (Brasil), Español, Français, Deutsch, Italiano, Polski, Русский, 日本語, 한국어, 简体中文 and 繁體中文. Other languages fall back to English. Mission names stay in English.

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Open / close menu | `Page Up` | Hold **D-pad left** + **Y** (Triangle on PS) |
| Go to next main mission | `Page Down` | (from the menu) |
| Navigate / select / back | Arrows / Enter / Esc | D-pad / A / B |

## Requirements

- GTA VI (Xbox Series build 1.0.2.1) running on **Vodka Continued** or **Larp More Better**, with **VISE** installed.
- The **`vise-luau.asi`** plugin in `plugins`.
- **`enable_luau_watch = true`** in `vise.ini`, otherwise scripts won't load.

## Install

1. Copy this package's `scripts` folder into the launcher folder (next to `vise.ini` and `vise_core.dll`), merging with the existing `scripts` folder.
2. Start the game. Check `vise.log` for `GTA VI Story Mode v1.1.1: 136 missoes no catalogo`.

## Notes

- **Back up your saves** first.
- Teleport works **on foot only** and is blocked **during a mission**.
- Greyed missions ("no location") start from a phone call, an ATM or automatically, so they have no fixed start point.
- A car that is far away or stored is not loaded by the game and can't be called.

## Credits

- Mission coordinates: **VISE menu** POI catalog, plus **LeonidaMap** (gamersky) map markers.
- `scripts/lib/list_menu_helpers.luau`: from **VISE** (MIT, © 2026 letilav0), license in `licenses/`.
- Mod by **CapraCoding**.

---

# GTA VI Story Mode v1.1.1 (Português)

Script Luau para o **VISE** que deixa a história do GTA VI mais prática: um menu com as missões **disponíveis agora** no seu save e teleporte direto para o início de cada uma, além de chamar seu carro e voltar para casa para dormir.

## Recursos

- **Missões disponíveis:** o menu lista só as missões que o jogo marca como liberadas no seu save, com as principais primeiro (na ordem da história) e depois as opcionais. Escolheu, teleporta para o ponto de início. Algumas missões têm mais de um ponto de início (ex.: Dubious Provenance); nesse caso você escolhe qual.
- **Não mexe no progresso:** o mod só lê a história e teleporta. A missão começa do jeito normal quando você chega no marcador.
- **Chamar carro** (grátis, sem app e sem dinheiro):
  - *Chamar meu carro:* traz o carro do personagem para uma rua ao lado. O padrão do Jason é o '70 Vapid Ganado. Para usar outro carro, entre nele e escolha **"Marcar este carro como meu"**. Cada personagem guarda o seu.
  - *Chamar o último carro:* traz o último veículo que você usou.
  - Nunca cria carro novo, só traz um que já existe no mundo, com as suas modificações.
- **Ir para casa:** teleporta para a casa do capítulo atual (casa do Jason, motel, apartamento em Vice City, Ocean Beach ou cobertura), para dormir ou salvar.
- **No idioma do seu jogo:** menus e mensagens seguem o idioma do jogo automaticamente: inglês, português (Brasil), espanhol, francês, alemão, italiano, polonês, russo, japonês, coreano, chinês simplificado e chinês tradicional. Outros idiomas usam inglês. Os nomes das missões ficam em inglês.

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Abrir / fechar o menu | `Page Up` | Segurar **seta para a esquerda** + **Y** (Triângulo no PS) |
| Ir direto para a próxima missão principal | `Page Down` | (pelo menu) |
| Navegar / escolher / voltar | Setas / Enter / Esc | D-pad / A / B |

## Requisitos

- GTA VI (build Xbox Series 1.0.2.1) rodando no **Vodka Continued** ou no **Larp More Better**, com o **VISE** instalado.
- O plugin **`vise-luau.asi`** na pasta `plugins`.
- No `vise.ini`, a opção **`enable_luau_watch = true`**, senão os scripts não carregam.

## Instalação

1. Copie a pasta `scripts` deste pacote para a pasta do launcher (onde estão o `vise.ini` e o `vise_core.dll`). Se perguntar, mescle com a pasta `scripts` que já existe.
   - O resultado deve ser `scripts\gta_vi_story_mode.luau` e `scripts\lib\list_menu_helpers.luau`.
   - Se você já tem o `list_menu_helpers.luau` (vem com o VISE), pode manter o seu.
2. Abra o jogo. O script carrega sozinho. No `vise.log` deve aparecer `GTA VI Story Mode v1.1.1: 136 missoes no catalogo`.

## Avisos

- **Faça backup dos saves** antes de usar qualquer mod.
- O teleporte só funciona **a pé** e fica bloqueado **durante uma missão**, para não quebrar nada.
- Missões em cinza ("SEM LOCAL") começam por ligação, caixa eletrônico ou sozinhas depois da anterior, e não têm ponto fixo.
- Se o seu carro estiver longe ou guardado, o jogo não o mantém carregado e ele não pode ser chamado. Vá até ele uma vez.
- Algumas coordenadas são aproximadas (lojas e marcadores do mapa); você pode chegar perto, mas não exatamente no marcador.

## Créditos

- Coordenadas das missões: catálogo de POIs do **VISE menu**, complementado pelos marcadores de mapa do pacote **LeonidaMap** (gamersky).
- `scripts/lib/list_menu_helpers.luau`: do **VISE** (MIT, © 2026 letilav0). Licença em `licenses/`.
- Lista de missões: comunidade do GTA VI.
- Mod: **CapraCoding**.

---

## Changelog

- **1.1.1** — Language is checked every time the menu opens, so changing the game language works without restarting. / O idioma é conferido sempre que o menu abre, então trocar o idioma do jogo funciona sem reiniciar.
- **1.1.0** — Menus and messages translated into 12 languages, picked automatically from the game language. / Menus e mensagens traduzidos para 12 idiomas, escolhidos automaticamente pelo idioma do jogo.
- **1.0.0** — First release. / Primeira versão.

---

`portwatch-verify-jrfz2ymxcx3n`

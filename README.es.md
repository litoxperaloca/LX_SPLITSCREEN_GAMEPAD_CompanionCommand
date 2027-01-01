<div align="center">

[English](README.md) · **Español** · [Русский](README.ru.md)

`Project Zomboid B42.23+` · `CC0` · [Novedades](CHANGELOG.md)

</div>

# LX Companion Command Split-Screen + Gamepad

[Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756) en pantalla dividida: cada jugador de la misma PC manda su propia cuadrilla de sobrevivientes, cada uno con su mando.

<p align="center"><img src=".github/img/pantalla.es.png" alt="La ventana de la cuadrilla del jugador 1 y la rueda de órdenes del jugador 2" width="100%"></p>

<table>
  <tr>
    <td width="33%" valign="top">Tu cuadrilla, tus órdenes, tus contratos y tu ventana, en tu mitad de la pantalla.</td>
    <td width="33%" valign="top">Rueda de órdenes: reclutar, quedarse, seguir, hacer guardia. A dos botones.</td>
    <td width="33%" valign="top">Los reclutas siguen obedeciendo después de un viaje, y vuelven con sus armas.</td>
  </tr>
</table>

> [!NOTE]
> **Versión temprana (0.1.0).** Por ahora probada fuera del juego, con su motor de Lua, el código real de Companion Command y dos mandos simulados, a 1280x720 y 1920x1080. Está hecha para hasta cuatro jugadores locales, pero se probó con dos. No se probó en un servidor.

## Qué hace

- **Una cuadrilla cada uno.** En el original todo es del jugador 1. Acá cada uno recluta, elige, ordena, toma contratos y gasta sus puntos por su lado.
- **Una ventana que entra.** La original mide 960x650 y es solo para mouse. Esta tiene las mismas ocho solapas, se abre dentro de la parte de cada jugador y se maneja entera con mando o con mouse.
- **Rueda de órdenes.** Está dentro de la de gestos del juego, con el nombre del recluta al que le hablás.
- **Apodos con el mando.** El teclado en pantalla del juego, angostado para entrar en media pantalla.
- **Base y dinero compartidos.** Son de la partida, así que sobreviven a una muerte. Se puede apagar.
- **Comercio en el mismo sillón.** Las cosas pasan de mano en mano.
- **Reclutas que siguen escuchando.** Después de alejarte y volver quedaban sordos a las órdenes. También perdían las armas de fuego si estaban en cuerpo a cuerpo, y su filtro de búsqueda.
- **Quedarse es quedarse.** Defienden su lugar, vuelven a él, y ya no cruzan el mapa por un zombi del piso de arriba.
- **Contratos que se terminan o se dejan.** Los aceptados ya no desaparecen, lo de la mochila cuenta y las escoltas se cierran bien.
- **Primero los jugadores.** Un recluta no ocupa el último asiento si otro jugador está al lado del auto.
- **Liviano.** Con seis reclutas y 250 zombis cerca, el mod pasa de unas 2250 llamadas al motor por cuadro a unas 63.
- **No se redistribuye nada de Companion Command.** Sus archivos se leen de tu copia instalada, se parchean en memoria y se ejecutan desde ahí. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla.

La lista completa de arreglos está en [Novedades](CHANGELOG.md).

## Con el mando

| Dónde | Qué hacer |
|---|---|
| Jugando | Mantener la cruceta abajo (rueda de gestos), marcar **Companion Command** con el stick derecho y soltar. |
| En la rueda | Stick derecho y <kbd>A</kbd>. <kbd>B</kbd> vuelve. |
| En la ventana | Cruceta para moverse y cambiar valores, <kbd>A</kbd> elige, <kbd>B</kbd> vuelve, <kbd>LB</kbd> y <kbd>RB</kbd> cambian de solapa. |
| <kbd>X</kbd> e <kbd>Y</kbd> | Cambian según el renglón. La línea de abajo dice qué hacen. |

Con teclado: <kbd>F9</kbd> abre la rueda, o mantené <kbd>Q</kbd>. Con mouse: el botón CC.

## Instalación

**Necesita:** [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204) y [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369), que le da a cada jugador su identidad en Bandits.

1. Suscribite a los originales en Steam.
2. [Descargá este](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip). Todavía no está en Steam.
3. En **Mods**, en el menú principal, activá todos y dejá este último. Las partidas guardadas tienen su propia lista: cambiala también ahí.

<details>
<summary><b>Instalar a mano</b></summary>

1. Descargá [el ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip) y descomprimilo.
2. Cambiale el nombre a la carpeta `LX_SPLITSCREEN_GAMEPAD_CompanionCommand-main` por `LX_SPLITSCREEN_GAMEPAD_CompanionCommand` y copiala a tu carpeta de mods:
   - Windows: `C:\Users\<vos>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Tiene que quedar `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_CompanionCommand\42\mod.info`.

</details>

## Opciones

En **Opciones > Mods > LX Companion Command**: compartir base y dinero, dejar asiento a los jugadores, botón CC, ventana original si jugás en solitario con mouse, registro de diagnóstico y la tecla de la rueda. El tamaño de la cuadrilla y lo demás siguen en la página de Companion Command de las opciones de la partida.

## ¿Encontraste un error?

[Contalo acá](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/issues) y sumá el final de tu archivo `console.txt`.

Más mods LX para dos: [github.com/litoxperaloca](https://github.com/litoxperaloca?tab=repositories). Si te arreglaron el coop, podés [invitarme un café](https://ko-fi.com/T2O829VMQJ).

### Licencia

**CC0 1.0 Universal**, dominio público. Ver [`LICENSE`](LICENSE).

<details>
<summary><b>Cómo está hecho</b></summary>

- `42/media/lua/**/CC_*.lua`: parches de texto sobre los archivos del original. Los genera `_claude_work/scripts/gen_companioncommand_split.py`; no se editan a mano.
- `LXCC_Core.lua` carga los parches y sabe para qué jugador corre el código (`LXCC.as`). `LXCC_Rhythm.lua` es el único reloj.
- `LXCC_Players.lua`: las cuadrillas y lo que sobrevive a una recarga. `LXCC_Threat.lua`, `LXCC_Loot.lua`, `LXCC_Squad.lua`, `LXCC_Home.lua` (base, mercado, comercio), `LXCC_Jobs.lua` (contratos, veteranos, pánico, mapa) y `LXCC_Net.lua`.
- `LXCC_Window.lua` dibuja la ventana, `LXCC_Pages.lua` dice qué lleva; `LXCC_Wheel.lua`, `LXCC_Talk.lua`, `LXCC_Hud.lua` y `LXCC_Options.lua`.
- `LXCC_Patch.lua`, `LXCC_Notice.lua` y `Translate/*/UI.json` también son generados (los textos salen de `textos.json`).

Desde `_claude_work`:

    python scripts/gen_companioncommand_split.py
    bash scripts/test_companioncommand_split.sh

La segunda corre también el original sin parches y verifica que cada error se reproduzca.

</details>

<p align="center"><sub>Mods hechos por <a href="https://github.com/litoxperaloca">litoxperaloca</a>, sin relación con The Indie Stone. Project Zomboid es de ellos y cada mod original es de su autor.</sub></p>

<p align="center"><a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/portada.es.jpg" alt="Companion Command. Una cuadrilla para cada uno." width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip"><img src=".github/img/b-zip.es.svg" alt="Descargar ZIP"></a>
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756"><img src=".github/img/b-orig.es.svg" alt="Mod original"></a>
  <a href="#mods"><img src=".github/img/b-todos.es.svg" alt="Todos los mods LX"></a>
</p>

<div align="center">

[English](README.md) · **Español** · [Русский](README.ru.md)

`Project Zomboid B42.23+` · `CC0` · [Novedades](CHANGELOG.md)

</div>

# LX Companion Command Split-Screen + Gamepad

[Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756) en pantalla dividida: cada jugador de la misma PC manda su propia cuadrilla de sobrevivientes, cada uno con su mando.

<table>
  <tr>
    <td width="33%" valign="top">Tu cuadrilla, tus órdenes, tus contratos y tu ventana, en tu mitad de la pantalla.</td>
    <td width="33%" valign="top">Rueda de órdenes: reclutar, quedarse, seguir, hacer guardia. A dos botones.</td>
    <td width="33%" valign="top">Los reclutas siguen obedeciendo después de un viaje, y vuelven con sus armas.</td>
  </tr>
</table>

> [!NOTE]
> **Versión temprana (0.1.0).** Por ahora probada fuera del juego, con su motor de Lua, el código real de Companion Command y dos mandos simulados, a 1280x720 y 1920x1080. Está hecha para hasta cuatro jugadores locales, pero se probó con dos. No se probó en un servidor.

<h3><img src=".github/img/t-hace.es.svg" alt="Qué hace" width="100%"></h3>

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

### Cómo se ve

<p align="center"><img src=".github/img/pantalla.es.png" alt="La ventana de la cuadrilla del jugador 1 y la rueda de órdenes del jugador 2" width="100%"></p>

<h3><img src=".github/img/t-mando.es.svg" alt="Con el mando" width="100%"></h3>

| Dónde | Qué hacer |
|---|---|
| Jugando | Mantener la cruceta abajo (rueda de gestos), marcar **Companion Command** con el stick derecho y soltar. |
| En la rueda | Stick derecho y <kbd>A</kbd>. <kbd>B</kbd> vuelve. |
| En la ventana | Cruceta para moverse y cambiar valores, <kbd>A</kbd> elige, <kbd>B</kbd> vuelve, <kbd>LB</kbd> y <kbd>RB</kbd> cambian de solapa. |
| <kbd>X</kbd> e <kbd>Y</kbd> | Cambian según el renglón. La línea de abajo dice qué hacen. |

Con teclado: <kbd>F9</kbd> abre la rueda, o mantené <kbd>Q</kbd>. Con mouse: el botón CC.

<h3><img src=".github/img/t-instalar.es.svg" alt="Instalación" width="100%"></h3>

**Necesita:** [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204), [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369).

1. **Bajá el ZIP.** Todavía no está en Steam: [descargalo de acá](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip), descomprimilo y copiá la carpeta a tus mods, como se explica más abajo. En Steam, suscribite a [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204) y [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369).
2. **Poné el LX abajo.** En **Mods**, en el menú principal, activá todos y dejá este después de Companion Command, PZPlus, Bandits 2 y LX Bandits Split-Screen Fix. El `mod.info` ya lo declara. Con activarlo una vez alcanza para todos los jugadores. Las partidas guardadas tienen su propia lista: cambiala también ahí.

<details>
<summary><b>Instalar a mano</b></summary>

1. Descargá [el ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip) y descomprimilo.
2. Cambiale el nombre a la carpeta `LX_SPLITSCREEN_GAMEPAD_CompanionCommand-main` por `LX_SPLITSCREEN_GAMEPAD_CompanionCommand` y copiala a tu carpeta de mods:
   - Windows: `C:\Users\<vos>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Tiene que quedar `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_CompanionCommand\42\mod.info`. Abrí el juego, entrá a **Mods** y activalo.

</details>

<h3><img src=".github/img/t-opciones.es.svg" alt="Opciones" width="100%"></h3>

En **Opciones > Mods > LX Companion Command**: compartir base y dinero, dejar asiento a los jugadores, botón CC, ventana original si jugás en solitario con mouse, registro de diagnóstico y la tecla de la rueda. El tamaño de la cuadrilla y lo demás siguen en la página de Companion Command de las opciones de la partida.

### Notas

La lista completa de arreglos está en [Novedades](CHANGELOG.md).

<a name="mods"></a>

<h3><img src=".github/img/t-suite.es.svg" alt="Más mods para dos" width="100%"></h3>

**Los mods preguntan por «el jugador». Siempre contesta el 1.** La pantalla dividida es la modalidad con más bugs de la B42 estable, y los mods que valen la pena están pensados para un jugador o para online. Con mando es peor: el apuntado nuevo ni siquiera deja dispararle a un zombi en el suelo. Los mods LX cierran esa brecha. Casi todos funcionan por separado (este necesita LX Bandits Split-Screen Fix): instalá solo los que precises.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Volvé a pegarle al que está en el piso." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Los bandidos ya saben que son dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Entren los dos. Salgan los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Pedí un taxi en pleno apocalipsis." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. Matamos a sus seres queridos. ¿En qué le puedo servir?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. Los NPC ven a los dos. Y actúan en consecuencia." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. El parche que hay que poner primero." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. El jugador 2 también vuela." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. Uno maneja. El otro dispara desde el techo." width="15%"></a>
<img src=".github/img/m-companion-command-aca.jpg" alt="Companion Command. Una cuadrilla para cada uno." width="15%">
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Construí sin abrir la ventana gigante." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Escopeta, machete y mochila desde el minuto uno." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Arrancá peleando, no subiendo niveles." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/m-nextgen-npc.jpg" alt="NextGen NPC Split. Amy cocina para los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Dos familias. Una pantalla." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. Un botón para levantar a tu amigo." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Herido en la pierna, al hombro del otro." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. La misma historia, contada a los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/m-stay-with-me.jpg" alt="Stay With Me Split. Ella se queda con los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. Una pareja para cada uno." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Tu hijo por fin los ve a los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. El mapa se sigue poblando mientras viajan." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Bajen los dos. Cada uno con su máscara." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. Aparece un auto y la pantalla no se congela." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. La granada cae donde apuntás." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Bailen juntos. El mundo ya se terminó." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. El jugador 2 vuelve tal como lo dejaste." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. Vienen en auto. Y ahora van por los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Que la pila de muertos no te frene el juego." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. El juego pinta todo dos veces. Este mod lo reparte." width="15%"></a>
</p>

<details>
<summary><b>Qué hace cada uno</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Volvé a pegarle al que está en el piso.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Los bandidos ya saben que son dos.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Entren los dos. Salgan los dos.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Pedí un taxi en pleno apocalipsis.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). Matamos a sus seres queridos. ¿En qué le puedo servir?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). Los NPC ven a los dos. Y actúan en consecuencia.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). El parche que hay que poner primero.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). El jugador 2 también vuela.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). Uno maneja. El otro dispara desde el techo.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Construí sin abrir la ventana gigante.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Escopeta, machete y mochila desde el minuto uno.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Arrancá peleando, no subiendo niveles.
- [LX NextGen NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_NextGenNPCSplit). Amy cocina para los dos.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Dos familias. Una pantalla.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). Un botón para levantar a tu amigo.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Herido en la pierna, al hombro del otro.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). La misma historia, contada a los dos.
- [LX Stay With Me Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me). Ella se queda con los dos.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). Una pareja para cada uno.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Tu hijo por fin los ve a los dos.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). El mapa se sigue poblando mientras viajan.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Bajen los dos. Cada uno con su máscara.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). Aparece un auto y la pantalla no se congela.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). La granada cae donde apuntás.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Bailen juntos. El mundo ya se terminó.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). El jugador 2 vuelve tal como lo dejaste.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). Vienen en auto. Y ahora van por los dos.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Que la pila de muertos no te frene el juego.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). El juego pinta todo dos veces. Este mod lo reparte.

</details>

¿Encontraste un error? [Contalo acá](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/issues) y sumá el final de tu archivo `console.txt`.

Si estos mods te arreglaron el coop, podés invitarme un café.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.es.svg" alt="Invitame un café"></a>

### Licencia

**CC0 1.0 Universal**, dominio público. Hacé lo que quieras: copialo, modificalo, metelo en un modpack, publicalo, vendelo. No hace falta permiso ni crédito (aunque siempre se agradece). Ver [`LICENSE`](LICENSE).

<details>
<summary><b>Cómo está hecho</b></summary>

- `42/media/lua/**/CC_*.lua`: parches de texto sobre los archivos del original. Los genera `_claude_work/scripts/gen_companioncommand_split.py`; no se editan a mano.
- `LXCC_Core.lua` carga los parches y sabe para qué jugador corre el código (`LXCC.as`). `LXCC_Rhythm.lua` es el único reloj.
- `LXCC_Players.lua`: las cuadrillas y lo que sobrevive a una recarga. `LXCC_Threat.lua`, `LXCC_Loot.lua`, `LXCC_Squad.lua`, `LXCC_Home.lua` (base, mercado, comercio), `LXCC_Jobs.lua` (contratos, veteranos, pánico, mapa) y `LXCC_Net.lua`.
- `LXCC_Window.lua` dibuja la ventana, `LXCC_Pages.lua` dice qué lleva; `LXCC_Wheel.lua`, `LXCC_Talk.lua`, `LXCC_Hud.lua` y `LXCC_Options.lua`.
- `LXCC_Patch.lua`, `LXCC_Notice.lua` y `Translate/*/UI.json` también son generados (los textos salen de `textos.json`).

#### Probar

Desde `_claude_work`:

    python scripts/gen_companioncommand_split.py
    bash scripts/test_companioncommand_split.sh

La segunda corre también el original sin parches y verifica que cada error se reproduzca.

</details>

<p align="center"><sub>Mods hechos por <a href="https://github.com/litoxperaloca">litoxperaloca</a>, sin relación con The Indie Stone. Project Zomboid es de ellos y cada mod original es de su autor.</sub></p>

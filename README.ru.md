<p align="center"><a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/portada.ru.jpg" alt="Companion Command. По отряду на каждого." width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip"><img src=".github/img/b-zip.ru.svg" alt="Скачать ZIP"></a>
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756"><img src=".github/img/b-orig.ru.svg" alt="Оригинальный мод"></a>
  <a href="#mods"><img src=".github/img/b-todos.ru.svg" alt="Все моды LX"></a>
</p>

<div align="center">

[English](README.md) · [Español](README.es.md) · **Русский**

`Project Zomboid B42.23+` · `CC0` · [Что нового](CHANGELOG.md)

</div>

# LX Companion Command Split-Screen + Gamepad

[Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756) на разделённом экране: каждый игрок на одном ПК командует своим отрядом выживших со своего геймпада.

<table>
  <tr>
    <td width="33%" valign="top">Свой отряд, приказы, контракты и окно на своей половине экрана.</td>
    <td width="33%" valign="top">Колесо приказов: нанять, стоять, за мной, охранять. Два нажатия.</td>
    <td width="33%" valign="top">Рекруты слушаются и после дальней поездки и возвращаются со своим оружием.</td>
  </tr>
</table>

> [!NOTE]
> **Ранняя версия (0.1.0).** Пока проверена только вне игры: настоящий движок Lua, настоящий код Companion Command и два симулированных геймпада, 1280x720 и 1920x1080. Рассчитана на четырёх локальных игроков, проверена с двумя. На серверах не проверялась.

<h3><img src=".github/img/t-hace.ru.svg" alt="Что делает" width="100%"></h3>

- **Отряд у каждого.** В оригинале всё принадлежит игроку 1. Здесь каждый сам нанимает, приказывает, берёт контракты и тратит очки навыков.
- **Окно, которое помещается.** Оригинальное имеет размер 960x650 и работает только с мышью. Это открывается на части экрана своего игрока, содержит те же восемь вкладок и полностью управляется геймпадом или мышью.
- **Колесо приказов.** Находится внутри игрового колеса жестов.
- **Прозвища с геймпада.** Экранная клавиатура игры, суженная до половины экрана.
- **Общие база и деньги рынка.** Они принадлежат сохранению и переживают смерть персонажа. Можно отключить.
- **Обмен за одним экраном.** Вещи передаются из рук в руки.
- **Рекруты продолжают слушаться.** После поездки они переставали выполнять приказы, а в режиме ближнего боя теряли огнестрельное оружие.
- **«Стоять» значит стоять.** Они защищают своё место, возвращаются на него и не бегут через всю карту из-за зомби этажом выше.
- **Контракты можно завершить или бросить.** Принятые больше не исчезают, вещи в рюкзаке засчитываются.
- **Места сначала игрокам.** Рекрут не займёт последнее место, если рядом с машиной стоит другой игрок.
- **Лёгкий.** С шестью рекрутами и 250 зомби рядом: около 63 обращений к движку за кадр вместо 2250.
- **Код Companion Command не распространяется.** Его файлы читаются из вашей установленной копии и исправляются в памяти.

### Как это выглядит

<p align="center"><img src=".github/img/pantalla.ru.png" alt="Окно отряда игрока 1 и колесо приказов игрока 2" width="100%"></p>

<h3><img src=".github/img/t-mando.ru.svg" alt="С геймпада" width="100%"></h3>

| Где | Что делать |
|---|---|
| В игре | Удерживайте крестовину вниз (колесо жестов), выберите **Companion Command** правым стиком и отпустите. |
| В колесе | Правый стик и <kbd>A</kbd>. <kbd>B</kbd> назад. |
| В окне | Крестовина: перемещение и смена значений, <kbd>A</kbd> выбрать, <kbd>B</kbd> назад, <kbd>LB</kbd> и <kbd>RB</kbd> вкладки. |
| <kbd>X</kbd> и <kbd>Y</kbd> | Зависят от строки. Нижняя строка подсказывает, что они делают. |

С клавиатурой: <kbd>F9</kbd> или удерживайте <kbd>Q</kbd>. С мышью: кнопка CC.

<h3><img src=".github/img/t-instalar.ru.svg" alt="Установка" width="100%"></h3>

**Требует:** [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204), [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369).

1. **Скачайте ZIP.** В Steam мода пока нет: [скачайте его здесь](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip), распакуйте и скопируйте папку к своим модам, как описано ниже. В Steam подпишитесь на [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204) и [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369).
2. **LX ставьте ниже.** В разделе **Mods** главного меню включите все, этот после Companion Command, PZPlus, Bandits 2 и LX Bandits Split-Screen Fix. В `mod.info` это уже указано. Достаточно включить один раз для всех игроков. У сохранений свой список модов: измените его и там.

<details>
<summary><b>Установка вручную</b></summary>

1. Скачайте [ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip) и распакуйте его.
2. Переименуйте папку `LX_SPLITSCREEN_GAMEPAD_CompanionCommand-main` в `LX_SPLITSCREEN_GAMEPAD_CompanionCommand` и скопируйте её в папку модов:
   - Windows: `C:\Users\<вы>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Должно получиться `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_CompanionCommand\42\mod.info`. Запустите игру, откройте **Mods** и включите мод.

</details>

<h3><img src=".github/img/t-opciones.ru.svg" alt="Настройки" width="100%"></h3>

**Настройки > Моды > LX Companion Command**: общая база и деньги, места для игроков, кнопка CC, оригинальное окно при игре в одиночку с мышью, журнал диагностики и клавиша колеса.

### Примечания

Полный список исправлений: [CHANGELOG](CHANGELOG.md) (на испанском).

<a name="mods"></a>

<h3><img src=".github/img/t-suite.ru.svg" alt="Ещё моды для двоих" width="100%"></h3>

**Моды спрашивают, кто «игрок». Всегда отвечает первый.** Разделённый экран — режим с наибольшим числом ошибок в стабильной B42, а лучшие моды рассчитаны на одного игрока или на онлайн. С геймпадом ещё хуже: новое прицеливание не даёт даже выстрелить в лежащего зомби. Моды LX закрывают этот разрыв. Почти все работают отдельно (этому нужен LX Bandits Split-Screen Fix): ставьте только то, что нужно.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Снова попадайте по тому, кто ползёт у ваших ног." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Бандиты наконец знают, что вас двое." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Вошли вдвоём. Вышли вдвоём." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Такси посреди апокалипсиса." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. Убиваем ваших близких. Чем могу помочь?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. NPC видят вас обоих. И действуют соответственно." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. Этот мод ставьте первым." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. Второй игрок тоже летает." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. Один ведёт. Другой стреляет с крыши." width="15%"></a>
<img src=".github/img/m-companion-command-aca.jpg" alt="Companion Command. По отряду на каждого." width="15%">
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Стройте без гигантского окна." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Дробовик, мачете и рюкзак с первой минуты." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Начните с боя, а не с прокачки." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/m-nextgen-npc.jpg" alt="NextGen NPC Split. Эми готовит на вас обоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Две семьи. Один экран." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. Одна кнопка, чтобы поднять друга." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Рана в ноге? Забирайся на плечо." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. Одна история на двоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/m-stay-with-me.jpg" alt="Stay With Me Split. Она остаётся с вами обоими." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. Каждому своя пара." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Ваш сын наконец видит вас обоих." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. Карта заселяется, пока вы путешествуете." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Спускайтесь вдвоём. У каждого своя маска." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. Появилась машина, а экран не замер." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. Граната падает туда, куда вы целитесь." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Танцуйте вместе. Мир уже кончился." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. Второй игрок вернётся таким, каким вы его оставили." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. Они едут на машинах. И теперь за вами обоими." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Пусть гора трупов не тормозит игру." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. Игра рисует всё дважды. Мод распределяет эту работу." width="15%"></a>
</p>

<details>
<summary><b>Что делает каждый</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Снова попадайте по тому, кто ползёт у ваших ног.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Бандиты наконец знают, что вас двое.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Вошли вдвоём. Вышли вдвоём.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Такси посреди апокалипсиса.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). Убиваем ваших близких. Чем могу помочь?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). NPC видят вас обоих. И действуют соответственно.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). Этот мод ставьте первым.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). Второй игрок тоже летает.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). Один ведёт. Другой стреляет с крыши.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Стройте без гигантского окна.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Дробовик, мачете и рюкзак с первой минуты.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Начните с боя, а не с прокачки.
- [LX NextGen NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_NextGenNPCSplit). Эми готовит на вас обоих.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Две семьи. Один экран.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). Одна кнопка, чтобы поднять друга.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Рана в ноге? Забирайся на плечо.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). Одна история на двоих.
- [LX Stay With Me Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me). Она остаётся с вами обоими.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). Каждому своя пара.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Ваш сын наконец видит вас обоих.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). Карта заселяется, пока вы путешествуете.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Спускайтесь вдвоём. У каждого своя маска.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). Появилась машина, а экран не замер.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). Граната падает туда, куда вы целитесь.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Танцуйте вместе. Мир уже кончился.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). Второй игрок вернётся таким, каким вы его оставили.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). Они едут на машинах. И теперь за вами обоими.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Пусть гора трупов не тормозит игру.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). Игра рисует всё дважды. Мод распределяет эту работу.

</details>

Нашли ошибку? [Напишите здесь](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/issues) и приложите конец файла `console.txt`.

Если эти моды починили ваш кооп, можете угостить меня кофе.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.ru.svg" alt="Угостить кофе"></a>

### Лицензия

**CC0 1.0 Universal**, общественное достояние. Делайте что угодно: копируйте, меняйте, добавляйте в сборки, публикуйте, продавайте. Разрешение и указание автора не нужны, но всегда приятны. См. [`LICENSE`](LICENSE).

<p align="center"><sub>Моды сделал <a href="https://github.com/litoxperaloca">litoxperaloca</a>, без связи с The Indie Stone. Project Zomboid принадлежит им, а каждый оригинальный мод — его автору.</sub></p>

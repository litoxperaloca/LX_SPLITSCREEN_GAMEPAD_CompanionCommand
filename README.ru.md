<div align="center">

[English](README.md) · [Español](README.es.md) · **Русский**

`Project Zomboid B42.23+` · `CC0` · [Изменения](CHANGELOG.md)

</div>

# LX Companion Command Split-Screen + Gamepad

[Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756) на разделённом экране: каждый игрок на одном ПК командует своим отрядом выживших со своего геймпада.

<p align="center"><img src=".github/img/pantalla.ru.png" alt="Окно отряда игрока 1 и колесо приказов игрока 2" width="100%"></p>

<table>
  <tr>
    <td width="33%" valign="top">Свой отряд, приказы, контракты и окно на своей половине экрана.</td>
    <td width="33%" valign="top">Колесо приказов: нанять, стоять, за мной, охранять.</td>
    <td width="33%" valign="top">Рекруты слушаются и после дальней поездки и возвращаются со своим оружием.</td>
  </tr>
</table>

> [!NOTE]
> **Ранняя версия (0.1.0).** Пока проверена только вне игры: настоящий движок Lua, настоящий код Companion Command и два симулированных геймпада, 1280x720 и 1920x1080. Рассчитана на четырёх локальных игроков, проверена с двумя. На серверах не проверялась.

## Что делает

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

Полный список исправлений: [CHANGELOG](CHANGELOG.md) (на испанском).

## С геймпадом

| Где | Что делать |
|---|---|
| В игре | Удерживайте крестовину вниз (колесо жестов), выберите **Companion Command** правым стиком и отпустите. |
| В колесе | Правый стик и <kbd>A</kbd>. <kbd>B</kbd> назад. |
| В окне | Крестовина: перемещение и смена значений, <kbd>A</kbd> выбрать, <kbd>B</kbd> назад, <kbd>LB</kbd> и <kbd>RB</kbd> вкладки. |
| <kbd>X</kbd> и <kbd>Y</kbd> | Зависят от строки. Нижняя строка подсказывает, что они делают. |

С клавиатурой: <kbd>F9</kbd> или удерживайте <kbd>Q</kbd>. С мышью: кнопка CC.

## Установка

**Нужны:** [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204) и [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369).

1. Подпишитесь на оригиналы в Steam.
2. [Скачайте этот мод](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip). В Steam его пока нет.
3. В меню **Моды** включите все, этот поставьте последним. У существующих сохранений свой список модов: измените его и там.

<details>
<summary><b>Установка вручную</b></summary>

1. Скачайте [ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip) и распакуйте.
2. Переименуйте папку `LX_SPLITSCREEN_GAMEPAD_CompanionCommand-main` в `LX_SPLITSCREEN_GAMEPAD_CompanionCommand` и скопируйте её в папку модов:
   - Windows: `C:\Users\<вы>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Должен получиться путь `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_CompanionCommand\42\mod.info`.

</details>

## Настройки

**Настройки > Моды > LX Companion Command**: общая база и деньги, места для игроков, кнопка CC, оригинальное окно при игре в одиночку с мышью, журнал диагностики и клавиша колеса.

## Нашли ошибку?

[Сообщите здесь](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/issues) и приложите конец файла `console.txt`.

Другие моды LX: [github.com/litoxperaloca](https://github.com/litoxperaloca?tab=repositories). Поддержать автора: [ko-fi](https://ko-fi.com/T2O829VMQJ).

### Лицензия

**CC0 1.0 Universal**, общественное достояние. См. [`LICENSE`](LICENSE).

<p align="center"><sub>Автор модов: <a href="https://github.com/litoxperaloca">litoxperaloca</a>, без связи с The Indie Stone. Project Zomboid принадлежит им, а каждый оригинальный мод принадлежит своему автору.</sub></p>

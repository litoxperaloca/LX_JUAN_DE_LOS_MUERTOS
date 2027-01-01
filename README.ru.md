<p align="center"><a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/portada.ru.jpg" alt="Juan de los Muertos. Убиваем ваших близких. Чем могу помочь?" width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS/archive/refs/heads/main.zip"><img src=".github/img/b-zip.ru.svg" alt="Скачать ZIP"></a>
  <a href="#mods"><img src=".github/img/b-todos.ru.svg" alt="Все моды LX"></a>
</p>

<div align="center">

[English](README.md) · [Español](README.es.md) · **Русский**

`Project Zomboid B42.23+` · `CC0` · [Что нового](CHANGELOG.md)

</div>

# LX Juan de los Muertos

Вызовите Хуана по рации **изнутри здания**. Подъедет фургон, выйдут четверо кубинцев с АК-47, зайдут и перебьют там всех зомби. Потом возьмут плату вещами. Не заплатите, и они попробуют убить вас.

<table>
  <tr>
    <td width="33%" valign="top">Вызовите Хуана по рации изнутри здания.</td>
    <td width="33%" valign="top">Фургон привезёт четверых кубинцев с АК-47, и они зачистят всё.</td>
    <td width="33%" valign="top">Плату берут вещами. Не заплатите, и придут за вами.</td>
  </tr>
</table>

> [!NOTE]
> **Ранняя версия.** Проверена только вне игры.

<h3><img src=".github/img/t-hace.ru.svg" alt="Как пользоваться" width="100%"></h3>

1. Находитесь внутри здания, которое нужно зачистить, с включённой рацией или радио. Подходит любое радио, которое подходит для LX Taxi Driver, в том числе стоящее в мире.
2. Выберите **Вызвать Хуана** в круговом меню (из меню жестов или клавишей **F8**) или правой кнопкой по рации. Он назовёт улицу, время и тариф.
3. Не мешайте работать. Они осмотрят все этажи. За тех, кого убили вы сами, платить не нужно.
4. Хуан подойдёт к вам, и откроется окно оплаты, где нужное уже выбрано. Вещи уйдут в багажник фургона.

### Счёт

15 жетонов за выезд и 2 за каждого убитого ими зомби, не больше 150. Вещи стоят столько же, сколько в LX Taxi Driver: пачка в 100 долларов 10 жетонов, пачка сигарет 6. Переплата останется на следующий раз.

Платить можно частями, и другие игроки могут добавить своё. Хуан ждёт 90 секунд, не считая времени, пока окно открыто, и дважды предупреждает. Если его терпение кончится, если вы откажетесь или уйдёте дальше 45 клеток, за вами придут все четверо, и 24 игровых часа он не будет отвечать. Ключи от фургона при нём.

Один шальной выстрел прощается. Второй нет.

<h3><img src=".github/img/t-mando.ru.svg" alt="Управление" width="100%"></h3>

Всё доступно с геймпада, мышью или с клавиатуры и мыши, от одного до четырёх игроков на одном экране.

| | Геймпад | Клавиатура и мышь |
|---|---|---|
| Круговое меню | Меню жестов (крестовина вниз), правый стик и A, B назад | F8 (или свободная клавиша, если её занял другой мод) или меню жестов, клик, правая кнопка назад |
| Оплата | Крестовина, A ещё один, X всё или ничего, LB подобрать, Y заплатить, B выйти | Клик ещё один, правая кнопка убрать один, кнопки внизу; или стрелки, Enter заплатить, Escape выйти |

<h3><img src=".github/img/t-instalar.ru.svg" alt="Установка" width="100%"></h3>

**Требует:** [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver), [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204).<br>
**По желанию:** [Guns of Marz](https://steamcommunity.com/sharedfiles/filedetails/?id=3722134990).

1. **Скачайте оба ZIP.** Ни этого мода, ни LX Taxi Driver в Steam пока нет: скачайте [этот](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS/archive/refs/heads/main.zip) и [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver/archive/refs/heads/main.zip) 0.3.1 или новее и скопируйте их к своим модам, как описано ниже. В Steam подпишитесь на [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) и [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204).
2. **LX ставьте ниже.** В разделе **Mods** главного меню включите все, этот после LX Taxi Driver, ZombieBuddy и Bandits 2. В `mod.info` это уже указано. Достаточно включить один раз для всех игроков. У сохранений свой список модов: измените его и там.
3. **Разрешите загрузку в ZombieBuddy.** В первый раз он спросит, можно ли загрузить Java-часть LX Taxi Driver. Без неё фургон не поедет.

<details>
<summary><b>Установка вручную</b></summary>

1. Скачайте [ZIP](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS/archive/refs/heads/main.zip) и распакуйте его.
2. Переименуйте папку `LX_JUAN_DE_LOS_MUERTOS-main` в `LX_JUAN_DE_LOS_MUERTOS` и скопируйте её в папку модов:
   - Windows: `C:\Users\<вы>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Должно получиться `...\Zomboid\mods\LX_JUAN_DE_LOS_MUERTOS\42\mod.info`. Запустите игру, откройте **Mods** и включите мод.

</details>

<h3><img src=".github/img/t-opciones.ru.svg" alt="Настройки" width="100%"></h3>

Настройки → МОДЫ → **Juan de los Muertos**:

- Уровень цен (от 0 до 300) и терпение Хуана
- Своя бригада у каждого игрока
- Чистить и улицу, до 30 клеток вокруг здания
- Предел работы, до 30 минут или без предела
- Стрелять издали по недоступным зомби или не включать их в счёт
- Часы без услуг после ссоры, от 0 до 168
- Достанется ли вам фургон, если вы их убьёте
- Панель, реплики и клавиша

### Примечания

- У всех четверых меткость, перезарядка и реакция 10. АК-47 из мода Guns of Marz; без него у них M16 из самой игры.
- На всех игроков экрана одна бригада. Настройка даёт каждому свою, в разных зданиях.
- Небольшая панель показывает, чем они заняты, сколько зомби убито и сколько осталось. Точки это они сами: зелёная на ногах, серая в фургоне, красная убит. Её можно передвинуть или скрыть в круговом меню.
- Если до зомби не добраться за 15 секунд, пробует другой, потом один из них попадает внутрь незаметно, а в крайнем случае в него стреляют издали, если вы это не отключили.
- Они остаются не дольше семи минут, и это можно изменить. Если зомби всё идут, они берут плату за сделанное и уезжают.
- Текущая работа сохраняется вместе с игрой.
- Игра не рисует людей внутри машин: вы увидите их, когда они выйдут.
- Одиночная игра и разделённый экран. Не для сетевых серверов.

<a name="mods"></a>

<h3><img src=".github/img/t-suite.ru.svg" alt="Ещё моды для двоих" width="100%"></h3>

**Моды спрашивают, кто «игрок». Всегда отвечает первый.** Разделённый экран — режим с наибольшим числом ошибок в стабильной B42, а лучшие моды рассчитаны на одного игрока или на онлайн. С геймпадом ещё хуже: новое прицеливание не даёт даже выстрелить в лежащего зомби. Моды LX закрывают этот разрыв. Почти все работают отдельно (этому нужен LX Taxi Driver): ставьте только то, что нужно.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Снова попадайте по тому, кто ползёт у ваших ног." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Бандиты наконец знают, что вас двое." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Вошли вдвоём. Вышли вдвоём." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Такси посреди апокалипсиса." width="15%"></a>
<img src=".github/img/m-juan-de-los-muertos-aca.jpg" alt="Juan de los Muertos. Убиваем ваших близких. Чем могу помочь?" width="15%">
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. NPC видят вас обоих. И действуют соответственно." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. Этот мод ставьте первым." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. Второй игрок тоже летает." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. Один ведёт. Другой стреляет с крыши." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/m-companion-command.jpg" alt="Companion Command. По отряду на каждого." width="15%"></a>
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
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). NPC видят вас обоих. И действуют соответственно.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). Этот мод ставьте первым.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). Второй игрок тоже летает.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). Один ведёт. Другой стреляет с крыши.
- [LX Companion Command Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand). По отряду на каждого.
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

Нашли ошибку? [Напишите здесь](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS/issues) и приложите конец файла `console.txt`.

Если эти моды починили ваш кооп, можете угостить меня кофе.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.ru.svg" alt="Угостить кофе"></a>

### Благодарности

Дань фильму *Juan de los Muertos* (2011), кубинской картине Алехандро Бругеса. Без связи с её авторами.

Фургон использует модель из самой игры с вариантом её текстуры: эта часть принадлежит The Indie Stone.

### Лицензия

**CC0 1.0 Universal**, общественное достояние. Делайте что угодно: копируйте, меняйте, добавляйте в сборки, публикуйте, продавайте. Разрешение и указание автора не нужны, но всегда приятны. См. [`LICENSE`](LICENSE).

<p align="center"><sub>Моды сделал <a href="https://github.com/litoxperaloca">litoxperaloca</a>, без связи с The Indie Stone. Project Zomboid принадлежит им, а каждый оригинальный мод — его автору.</sub></p>

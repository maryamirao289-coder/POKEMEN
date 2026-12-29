# 回声钟塔 · 精灵原稿

使用内置 ImageGen 生成 13 张透明图集。每行从左至右是两对幼体和进化形态。图集 01–12 每张包含 8 个家族，图集 13 取上半张的 4 个家族。下半张为配饰草图，未纳入图鉴。总计 100 个家族、200 个独立形态。

| 原稿 | 导入编号 | 家族 ID | 图鉴编号 |
| --- | --- | --- | --- |
| [tower-01.png](tower-01.png) | 101 | 457–464 | 883–898 |
| [tower-02.png](tower-02.png) | 102 | 465–472 | 899–914 |
| [tower-03.png](tower-03.png) | 103 | 473–480 | 915–930 |
| [tower-04.png](tower-04.png) | 104 | 481–488 | 931–946 |
| [tower-05.png](tower-05.png) | 105 | 489–496 | 947–962 |
| [tower-06.png](tower-06.png) | 106 | 497–504 | 963–978 |
| [tower-07.png](tower-07.png) | 107 | 505–512 | 979–994 |
| [tower-08.png](tower-08.png) | 108 | 513–520 | 995–1010 |
| [tower-09.png](tower-09.png) | 109 | 521–528 | 1011–1026 |
| [tower-10.png](tower-10.png) | 110 | 529–536 | 1027–1042 |
| [tower-11.png](tower-11.png) | 111 | 537–544 | 1043–1058 |
| [tower-12.png](tower-12.png) | 112 | 545–552 | 1059–1074 |
| [tower-13.png](tower-13.png) | 113 | 553–556 | 1075–1082 |

## 重新导入

运行以下命令会覆盖以上家族在 `assets/spirits/` 下的像素图。单张重建时只运行相应的导入编号。仅预览时用 `--preview` 替换 `--write`。导入脚本读取 `design/spirits.csv` 中的家族名，源文件名采用「家族 ID 加一、A 或 B、形态名称」的组合。请保持图集、编号和物种表顺序一致。

```powershell
101..113 | ForEach-Object { godot --headless --path . --script tools/slice-atlas.gd -- $_ --write }
```

以不透明像素的连通区域截取完整轮廓，保留触须、角、尾饰。导入时按幼体 52 像素、进化形态 68 像素的最长边缩放到 80 × 80 透明画布，统一朝右和脚下基线。每张使用至多 20 种量化颜色和 1 种深色描边，透明度只有 0 和 255。

## 生成提示词

### tower-01

Make one square transparent PNG 4-by-4 monster sprite atlas. This is original pixel art for a Chinese handheld fantasy adventure about a coastal bell tower. STRICT LAYOUT: four horizontal rows, exactly FOUR characters per row in four equal columns, total 16 individual full-body creatures. Each sprite isolated and CENTERED inside its own equal square cell, invisible 4 by 4 grid, generous transparent gutter BETWEEN all creatures, with no pixel extending outside its cell. One creature in each cell. Every adjacent pair is a baby monster and its evolution. Pose them in 3/4 view facing RIGHT. Full body from tip to toe. The first and third of each row are younger forms, only moderately smaller than the even-numbered evolved creatures. Each monster should be readable as a roughly 52 by 52 pixel sprite enlarged nearest neighbor. Hard chunky square pixels everywhere including eyes, consistent single dark violet stepped outline. 12-18 solid colors per creature. Compact silhouettes, crisp stylized shapes, high saturation, cute and memorable, early 2000s handheld JRPG fantasy battle sprite style. NO antialiasing, NO smooth curves, NO glow, NO gradient, NO lettering/numbers, NO grid lines, NO background objects, NO ground shadow, NO border, NO floating objects. All extra details must connect directly to its sprite.
Order from left to right:
Top row: (1) smiling tiny moss-green snail with two leaves and a polished copper coil as its shell. (2) guardian forest snail, leaf crown with spring-shaped bronze shell and a mantle of dark teal leaves. (3) tiny round azure and orange kingfisher fledgling with ivory belly and short blue feather crest. (4) ocean-blue kingfisher spirit in flight with curved wave-shaped blue-and-white wings and a single orange crest.
Second row: (1) cute golden beetle larva with a tiny fork shaped horn, dark steel belly. (2) formidable electric yellow and black stag beetle, twin upright tuning fork mandibles and angular golden forearms. (3) sandy beige meerkat pup with dark eye mask sitting upright holding amber crystal. (4) tall regal desert meerkat with a large hourglass-shaped amber gem on chest and a long curved tail curling behind into a single golden ring.
Third row: (1) round adorable coral red and jade rooster chick with vane-shaped green tail. (2) imposing fire pheasant with long emerald curling arrow-shaped wind-vane tail, flame red crest and wings. (3) plump dark teal baby river otter with one copper rivet on its nose and silver forepaws. (4) steel-armored navy giant otter blacksmith with oversized brass bell-shaped fists and a wide flat tail.
Bottom row: (1) coral and gold glowing silkworm chrysalis with a face peeking out, tiny folded wings. (2) majestic sunrise butterfly, symmetrical spread vivid scarlet and yellow wings having solar disk patterns, slim black body. (3) smiling floating deep purple ghost with a golden pendulum bob attached to the tail and a white crescent eye mask. (4) a large hovering dark purple guardian clock spirit wearing a jagged sweeping cloak and a crescent crown, gold clock hands on the chest, attached swinging pendulum tail.
Preserve all sixteen, centered equal spacing, clear gaps, one sprite per quarter width and quarter height. Original creatures only.

### tower-02 至 tower-13 共用的开头

Make one square transparent PNG 4-by-4 monster sprite atlas. This is original pixel art for a Chinese handheld fantasy adventure about a coastal bell tower and its many magical habitats. STRICT LAYOUT: four horizontal rows, exactly FOUR characters per row in four equal columns, total 16 individual full-body creatures. Each sprite isolated and CENTERED inside its own equal square cell, invisible 4 by 4 grid, generous transparent gutter BETWEEN all creatures, with no pixel extending outside its cell. One creature in each cell. Every adjacent pair is a baby monster and its evolution. Pose them in 3/4 view facing RIGHT. Full body from tip to toe. The first and third of each row are younger forms, only moderately smaller than the even-numbered evolved creatures. Each monster should be readable as a roughly 52 by 52 pixel sprite enlarged nearest neighbor. Hard chunky square pixels everywhere including eyes, consistent single dark violet stepped outline. 12-18 solid colors per creature. Compact silhouettes, crisp stylized shapes, high saturation, cute and memorable, early 2000s handheld JRPG fantasy battle sprite style. NO antialiasing, NO smooth curves, NO glow, NO gradient, NO lettering/numbers, NO grid lines, NO background objects, NO ground shadow, NO border, NO floating objects. All extra details must connect directly to its sprite.
 Each creature must fit inside its own grid cell with at least 8% transparent margin all around, especially at page edges. Rows read left to right, each row contains two evolution pairs.

### tower-02 至 tower-13 共用的结尾

Exactly sixteen complete connected original monster sprites on one transparent square sheet. Keep wide gaps and regular grid.

### 各图的中间段

#### tower-02

Row 1 left to right: (1) tiny shell hermit crab. (2) armored anchor-shell hermit crab. (3) cyan glowfin deep-sea fish. (4) giant blue anglerfish with warm lantern antenna.

Row 2 left to right: (1) fluffy white sea slug bunny. (2) foamy sea hare with soft blue frills. (3) blue tiled baby turtle. (4) sea turtle with wooden waterwheel mounted on its shell.

Row 3 left to right: (1) red shrimp with magnet horns. (2) magnetic red compass lobster. (3) little green reed frog. (4) plump bagpipe frog with twin cheek balloons.

Row 4 left to right: (1) pastel crystal shell snail. (2) rainbow prism nautilus. (3) tiny ink spotted octopus. (4) violet octopus tangled in loose ochre ropes.

#### tower-03

Row 1 left to right: (1) gray stone-wing manta ray. (2) giant manta with miniature purple coral reef on back. (3) cute pink bell jellyfish. (4) glowing star lantern jellyfish.

Row 2 left to right: (1) teal fawn with pink coral buds. (2) glorious sea deer with branching coral antlers. (3) slim silver eel. (4) coiled electric eel with yellow lightning marks.

Row 3 left to right: (1) reed brown duckling. (2) long-neck diving duck with reed panpipes on back. (3) fluffy pale-blue baby mink. (4) silver mink with sweeping ocean wave tail.

Row 4 left to right: (1) mudskipper with wide eyes. (2) big mudskipper wearing an orange earthenware jar. (3) little whirligig beetle. (4) bright blue water strider with spiral turbine shell.

#### tower-04

Row 1 left to right: (1) cream sandpiper chick. (2) elegant long-billed shorebird with blue tidal wing pattern. (3) yellow firefly in small glass bottle. (4) beacon green firefly with radiant brass lantern abdomen.

Row 2 left to right: (1) tiny shipworm bivalve. (2) giant turquoise clam with an iron anchor encrusted shell. (3) icy pale seal pup with a tear mark. (4) sea lion with an angular ice crown.

Row 3 left to right: (1) golden conch horn seahorse. (2) giant sea dragon-head seahorse with orange fins. (3) tiny lighthouse penguin chick. (4) tall emperor penguin with miniature glowing lighthouse crest.

Row 4 left to right: (1) turquoise whale calf with white wave. (2) large baleen whale with graceful sailing fin. (3) charcoal gray mouse with a red ear tip. (4) muscular ash-gray kangaroo with flame markings and fiery tail.

#### tower-05

Row 1 left to right: (1) tiny steel nut beetle. (2) red iron rhinoceros beetle with wrench horn. (3) brown inquisitive mole with small gem. (4) amethyst drill-clawed miner mole.

Row 2 left to right: (1) black baby bat with coal tail. (2) crimson lava-winged bat. (3) little coiled spring snake. (4) electric yellow electromagnetic cobra with copper coils.

Row 3 left to right: (1) rusty orange scuttling crab. (2) steel lava furnace crab with one enormous claw. (3) baby blue magpie carrying a screw. (4) gear-winged magpie with cog tail.

Row 4 left to right: (1) raccoon pup in a ceramic cup. (2) tanuki raccoon with kettle body. (3) tiny eerie purple doll. (4) blue wind-up marionette with gold clock key.

#### tower-06

Row 1 left to right: (1) soot black lamb. (2) large steam-fleece black ram with copper exhaust horns. (3) rock baby armadillo. (4) steel plated armadillo sentinel.

Row 2 left to right: (1) straight silver mantis nymph. (2) emerald mantis with bright silver large scissor arms. (3) elephant calf wearing a bronze bell. (4) mammoth with bronze bell helmet and huge tusks.

Row 3 left to right: (1) red lizard with a candle wick crest. (2) flame frilled lizard. (3) yellow spark bunny. (4) electric jackrabbit with blue welding goggles.

Row 4 left to right: (1) black spider with keycap spots. (2) dark violet spider with shiny silver wire legs. (3) gray badger pup with miner lamp. (4) armored badger with a large bright spotlight on forehead.

#### tower-07

Row 1 left to right: (1) iron hedgehog baby. (2) electric porcupine with red and blue magnet quills. (3) orange shiba puppy with bandana. (4) sturdy rescue dog carrying steel toolbox on back.

Row 2 left to right: (1) ochre clay lion cub. (2) majestic white porcelain guardian lion with cobalt blue patterns. (3) clear winged yellow bee. (4) brilliant crystal winged emerald hornet.

Row 3 left to right: (1) violet wheel snake. (2) venomous centipede with silver circular blade segments. (3) red baby dragon with tiny chimney. (4) giant winged steam powered red dragon with brass boiler.

Row 4 left to right: (1) cotton seed puff creature. (2) white cotton flying squirrel with leafy ears. (3) tiny fawn with leaf ears. (4) great stag with golden ginkgo leaf antlers.

#### tower-08

Row 1 left to right: (1) small black bear with tea sprout. (2) black bear wearing bamboo tea basket. (3) seed rodent with yellow petals. (4) sunflower groundhog with a mane of yellow petals.

Row 2 left to right: (1) young slim bamboo snake. (2) emerald bamboo-patterned python. (3) delicate pink butterfly. (4) large magnolia moth with pink and ivory petals.

Row 3 left to right: (1) cream kitten with mint leaves on ears. (2) large mint lynx with herb tufts. (3) baby bird with straw rain cape. (4) elegant long-legged heron wearing a draping grass cape.

Row 4 left to right: (1) mushroom baby with red cap. (2) purple sentient giant parasol mushroom. (3) sky blue lamb. (4) fluffy flying cloud sheep with tiny wings.

#### tower-09

Row 1 left to right: (1) fun green monkey with vine tail. (2) large vine-crowned gorilla. (3) seed-pod child spirit. (4) elegant pink water lily flower spirit.

Row 2 left to right: (1) little purple gecko with blueberry spots. (2) blue monitor lizard with dark round berries on back. (3) brown squirrel holding a green seed. (4) chipmunk with acorn cap and bushy tail.

Row 3 left to right: (1) tiny white fluffy bunny. (2) magical snow hare with an alpine edelweiss flower collar. (3) origami kite swallow. (4) falcon with long silk kite ribbons.

Row 4 left to right: (1) tiny brown owlet in a stump. (2) enormous woodland owl with bark feather tufts and leafy brows. (3) little honey ant. (4) bright amber honey queen ant with golden wings.

#### tower-10

Row 1 left to right: (1) pink little flower snake. (2) green serpent with a crimson camellia around its neck. (3) bright red berry finch. (4) colorful red maple-leaf long-tailed songbird.

Row 2 left to right: (1) pale green cicada nymph. (2) emerald cicada with shining transparent wings. (3) lion cub with a few thorns. (4) powerful lion with rose and thorn mane.

Row 3 left to right: (1) mint-green sky whale calf. (2) enormous floating island whale with green vines and little trees. (3) black crescent moon kitten. (4) sleek dark panther with golden crescent markings and moon ring around neck.

Row 4 left to right: (1) small starry azure bird. (2) beautiful galaxy-patterned white and blue swan. (3) baby white polar bear with compass star. (4) huge polar bear with blue constellation marks.

#### tower-11

Row 1 left to right: (1) little golden fish inside clear glass orb. (2) celestial long-finned red goldfish in a clear crystal sphere. (3) orange fire puppy. (4) galloping fire hound with blazing comet tail.

Row 2 left to right: (1) tiny astrolabe crab. (2) metallic orbit armored crab with celestial rings. (3) purple blob spirit. (4) mischievous ghost trailing curling lavender fog.

Row 3 left to right: (1) baby meteorite turtle. (2) giant orange volcano meteor tortoise. (3) white fox pup with mirror gem. (4) glittering white fox with prism tails.

Row 4 left to right: (1) tiny nocturnal bat with a gold bell. (2) dark ghost bat with gigantic golden inner ears. (3) star-spotted jellyfish. (4) celestial blue jellyfish with trailing starry veils and golden rim.

#### tower-12

Row 1 left to right: (1) silver sand scorpion. (2) giant navy scorpion with bright star-shaped stinger. (3) white moon bunny with blue scarf. (4) large snow hare grasping wooden mochi mallet.

Row 2 left to right: (1) baby ring dragon. (2) blue flying serpent dragon with golden Saturn rings around torso. (3) cream lamb with olive leaves. (4) golden ram with laurel crown.

Row 3 left to right: (1) arctic baby ferret. (2) white ferret with flowing green and pink aurora streaks on tail. (3) tiny gold blue sparrow. (4) powerful electric falcon with lightning-shaped wings.

Row 4 left to right: (1) metallic crane chick. (2) white gold-winged crane with two gold balancing pans hanging off wing tips. (3) brass telescope snail. (4) giant sea snail with astronomical telescope as a shell.

#### tower-13

Row 1 left to right: (1) frosty blue foal. (2) majestic horse with flowing luminous icy blue flames for mane and tail. (3) tiny silver dark spider. (4) purple star-weaver spider with long starlit legs and star web pattern.

Row 2 left to right: (1) little moonstone fawn. (2) tall white elk with sweeping crescent moon antlers. (3) small rainbow plume chick. (4) regal red and gold phoenix with multicolored peacock tail and golden clock pendant.

Row 3 left to right: (1) small teal bell-shaped wind chime ornament. (2) red enamel chime ornament with gold tassel. (3) green lantern ornament. (4) elegant blue crane lantern ornament.

Row 4 left to right: (1) small pink seashell locket. (2) open purple shell holding a luminous pearl. (3) small bronze wind vane. (4) brilliant gold star compass emblem.

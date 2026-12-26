# 候风邮路 · 精灵图源

八张透明原图由内置 ImageGen 生成，每组对应八个家族。四列从左到右为第一家族的幼体、成体和第二家族的幼体、成体。原图不参与游戏打包。每行两组的顺序与 `design/spirits.csv` 一致。

图鉴从 259 连续到 386。文件名中的三位数表示家族序号，A 和 B 表示进化前后。图鉴编号由数据构建器展开，旧编号保持原值。游戏加载的是 `assets/spirits` 中的独立透明图。

## 重新切图

用 Godot 4.7 在项目根目录执行 `godot --headless --path . --script tools/slice-atlas.gd -- 1 --write`，将 1 替换为对应的图组号。省略 `--write` 可只生成检查图。工具根据不透明轮廓分组，去除过渡像素，收敛色板，统一像素边缘、朝向和落脚点。检查图按图组编号保存在 `local-archive/previews/`。使用 `--write` 时需加 `--preview` 才会同时输出检查图。重切图后用 Godot 编辑器重新导入。

## 生成提示

每组的最终提示由以下共同段落和各组的逐行需求顺次拼接而成，生成参数为 `transparent_background = true`。

```text
Use case: stylized-concept. Asset type: single transparent square production sprite atlas for an original Chinese pixel monster RPG. Create EXACTLY 16 self-contained creature battle sprites in a rigid 4-column by 4-row grid on transparent alpha. No cell lines, no text, no labels, no cards, no drop shadows, no floor, no glow, no watermark. Cell centers x=12.5%,37.5%,62.5%,87.5%, y=12.5%,37.5%,62.5%,87.5%. Keep a generous 12% of cell width of empty transparent gutter inside all 4 edges of each cell; no clipped wings, tails or detached parts. One complete distinct creature per cell. Align all feet just above the same baseline per row.
Strict hand-placed low-resolution 2D pixel art, 48 x 48 native pixel grid per creature enlarged with NEAREST NEIGHBOR. Compact readable silhouette, visible chunky square pixels everywhere, single very dark navy pixel outline of constant thickness including eyes; chunky two tone eyes with one square glint and angular stepped curves; no antialiasing or smooth line art. Crisp solid clusters of 9-14 colors per sprite with two hard cel shade steps and bright top left rim. Colorful premium 16-bit handheld monster-collecting game style. All face LEFT in active battle-ready three-quarter view, variants within pairs dynamically posed. Eight related pairs. Columns 1 & 3 are distinctive cute small juveniles, columns 2 & 4 are their larger more impressive detailed evolved forms. Strong visible transformation inside each pair preserving its visual motif, color family and species. No accessories resembling human clothes. No existing characters or franchises. Specific left-to-right subjects follow.
```

### 芦灯渡 · [isles-01.png](isles-01.png)

图鉴 #259 至 #274

苇冠鸭 → 金翎苇鹭、荷苞螺 → 莲台碧螺、蒲絮鼠 → 拂蒲麝鼠、滴翠鸟 → 穿溪翠鸟、豆光蜓 → 弧翅蜻蜓、泥帆仔 → 碧帆弹涂、灯须虾 → 垂灯巨螯、金盏刺 → 繁花棘卫

```text
ROW 1: (1) Round golden yellow duckling with mint reed sprig crest, orange webbed feet. (2) Elegant tall ivory and gold crested grebe with flowing teal reed-shaped tail and swept golden crest. (3) Pear-green plump river snail with a curled pink lotus bud shell and tiny eyes on stalks. (4) Massive blue-green aquatic snail with layered dark jade shell, blooming pink lotus on top, leafy frills.
ROW 2: (1) Small cream and brown leaping field vole clutching a fluffy white cattail seed-head, little ears. (2) Majestic copper muskrat with large milkweed cotton cuffs and an enormous sweeping white cattail plume for a tail. (3) Cyan kingfisher chick with orange beak, swept black head tuft. (4) Brilliant turquoise and cobalt kingfisher diving, long orange harpoon beak, swept angular wings edged with white.
ROW 3: (1) Cheerful small yellow damselfly larva with two pale mint leaf wings and navy stripes. (2) Sleek gold and black lightning dragonfly with four broad translucent-looking opaque ice blue wings, zigzag abdomen. (3) Mud-colored mudskipper with big raised eyes and a turquoise sail fin. (4) Huge armored mudskipper propped up on stout fins, chunky sandstone face and towering teal dorsal sail.
ROW 4: (1) Pale lavender shrimp hatchling with a tiny peach lantern at the tip of a curved antenna. (2) Elaborate navy violet freshwater prawn with coral claws and one very large golden lantern on its head, curled body. (3) Tiny round mint-green moss hedgehog with a yellow marigold ear. (4) Guardian emerald hedgehog bristling with overlapping agave leaf spikes, vibrant orange marigold crown on back, stout paws.
```

### 赤陶坞 · [isles-02.png](isles-02.png)

图鉴 #275 至 #290

赤瓦仔 → 重檐穿山、衔炭雀 → 扬焰锦鸡、杯居蟹 → 壶甲寄蟹、磁角羔 → 极磁岩羊、炭绒团 → 熔脊獠兽、铜丸虫 → 百节齿蜈、芯蜜蜂 → 烛冠蜂后、青点犬 → 釉纹守獒

```text
ROW 1: (1) A round rust-red baby pangolin with little brick red ceramic roof tiles on back, butter-yellow underbelly. (2) Broad robust pangolin with massive overlapping glazed orange roof tile armor, furnace fire in gaps and curled tail club. (3) A bright soot gray baby sparrow carrying a glowing cinder in its beak, scarlet flame crest. (4) Powerful fire pheasant with tail like three broad arcs of molten orange, vermilion wing stripes, obsidian claws.
ROW 2: (1) Tiny ochre sand crab living inside a pale jade teacup with a blue wave pattern. (2) Big amber hermit crab nesting in a turquoise cracked porcelain teapot with a curved spout, one huge glazed claw. (3) Cobalt baby goat with two bright red U-shaped horseshoe magnet nubs. (4) Navy and iron-blue ibex with prominent upward curving magnet horns, red horseshoe ends, bright cyan static bolts attached to its tail and white chin tuft.
ROW 3: (1) Small plump scalloped charcoal-black soot ball with big ivory eyes, tiny pointy bat ears and short feet with red ember pads. (2) Massive looming quadrupedal charcoal beast, craggy volcanic coal mantle, tusks, glowing orange cracks in the solid silhouette, ember paws. (3) Orange striped bronze mechanical pillbug ball with a single sapphire eye and cog panels. (4) Polished brass centipede with a huge armoured gear collar, layered copper segments, single blue lens eye, multiple short claw feet.
ROW 4: (1) Honey yellow wax bee with stubby white wings and a tiny wick flame on head. (2) Fierce orange and cream queen bee with angular golden honeycomb wings and wax crown of three candle flames, stout stinger. (3) Soft white unpainted clay puppy with floppy brown ears and navy glaze spots. (4) Sturdy white porcelain guardian mastiff with curled teal mane, blue ceramic wave pattern, ivory single horn and chunky legs.
```

### 莓雨林 · [isles-03.png](isles-03.png)

图鉴 #291 至 #306

莓点虫 → 绯莓角甲、珊枝螈 → 绮鳃花螈、暮丝茧 → 月斑绢蛾、橡帽虫 → 锯叶象甲、双颚苗 → 锦囊捕笼、蓝环蛙 → 琥喉箭蟾、果喙鹦 → 虹喙犀鸟、花斑貘 → 兰梦灵貘

```text
ROW 1: (1) Round bright fuchsia strawberry beetle with green head tuft, tiny legs. (2) Powerful dark red scarab with massive forked horn, open red berry-patterned wing shells and green leaf ruff. (3) Mint salamander juvenile with wide face, tangerine branched gills. (4) Majestic teal axolotl with flowing coral fern fronds for gills, broad fan tail and pink speckles.
ROW 2: (1) Small indigo fuzzy cocoon, two slitted amber eyes looking out between strands of white silk. (2) Charismatic large indigo purple silk moth with twin moon eye spots, fluffy white scarf-like fur, wings tilted diagonally. (3) Lively tan acorn weevil with an acorn cap helmet and a long forward trunk. (4) Armored dark ochre stag weevil with long oak-leaf-cutting pincer tusks, bark legs, heavy golden acorn shell.
ROW 3: (1) Little emerald flytrap sprout with two bright red jaws and two leaf feet. (2) Fanged carnivorous pitcher plant with a wide magenta funnel, curling green root legs and bright yellow spines. (3) Tiny bright poisonous orange blue-ringed frog with big orange feet. (4) Buff muscular deep cyan poison toad with orange knuckles and a dramatic circular orange throat pouch, low combat stance.
ROW 4: (1) A bright green round parakeet with a mango-colored beak and a leaf tail, blushing cheeks. (2) Large dramatically colored jungle toucan with a large red and gold scythe-like beak, forest plumage and trailing green leaves. (3) Squat pale tan baby tapir with purple flower spots and heavy snoot. (4) Majestic squat dark violet tapir with a long pale trunk and magnificent blooming mauve dream orchid on back, gold markings and tusks.
```

### 砾鸣峡 · [isles-04.png](isles-04.png)

图鉴 #307 至 #322

砾耳鼠 → 踏沙跳鼠、晶蜜龟 → 蓝脉岩龟、曲角羊 → 鸣铜盘羊、日褶蜥 → 赤轮伞蜥、铁鳞犰 → 锤尾犰狳、风哨壶 → 双鸣陶灵、紫耳仔 → 弯月沙狐、电趾雀 → 奔雷走鹃

```text
ROW 1: (1) Rust-coloured young jerboa with enormous diamond-shaped sandstone ears and a black zigzag tail. (2) Red sand kangaroo rat leaping in a powerful kick, swept dark red rock-crystal ears, two long gold rings on tail. (3) Compact sleepy amber desert tortoise with a honeycomb rock geode shell dotted with tiny blue crystals. (4) Broad ancient stone tortoise carrying a towering jagged formation of blue azurite crystals, long craggy sandstone beard.
ROW 2: (1) Small smoky-blue bighorn sheep with spiral copper horns and pale wool. (2) Huge ram with two resonant brass spiral horns like wind instrument pipes, slate-blue wool with gold lines. (3) Tiny chunky orange lizard with a red frilled neck like a sunny sunflower crown. (4) Striking bipedal orange desert frill-necked lizard with a huge jagged red sun disc frill edged in gold, strong back feet.
ROW 3: (1) Small steel armadillo with triangular silver plates, warm brown muzzle. (2) Iron armored armadillo with heavy rust red spikes, metallic gauntlet-like digging claws and a mace tail. (3) A round whistling pink sand spirit jar with little plum feet, gold rim mouth, a single aqua eye. (4) A tall wind spirit shaped like a terracotta amphora with two large flared horn spouts, turquoise animated face and sand curl arms.
ROW 4: (1) Cute young sand-colored fennec with enormous deep purple ears and a white ringed tail. (2) Graceful dark aubergine desert fox with enormous striped wing-like ears, lavender dust ruff and a crescent tail. (3) Slate blue and yellow swift ground roadrunner chick with luminous electric blue feathers. (4) Fast forward-running red and blue desert roadrunner with lightning shaped dark golden tail ribbons, racing legs and swept crest.
```

### 镜雪原 · [isles-05.png](isles-05.png)

图鉴 #323 至 #338

冰珠海豹 → 刃鳍海豹、绒眉鸡 → 曙羽雪雉、团雪牛 → 披霜麝牛、雪穗灯 → 六棱冰瞳、莓心冻 → 凝心冰母、墨尾鼬 → 寒锋银鼬、松芽团 → 雪松长老、镜胸鹊 → 千棱玄鹊

```text
ROW 1: (1) Baby pale blue round seal with tiny white ear tufts and a frozen water bead on nose. (2) Huge pearl-white leopard seal with long aquamarine ice blade flippers and a crown of ice spikes, blue spot markings. (3) Cute snowy round ptarmigan chick with pale brown wings, red eyebrows. (4) Elegant fluffed up pale gold and white snow pheasant, two long flowing feather plumes and bright scarlet double crest over eyes.
ROW 2: (1) Round gray baby musk ox with snow fringe over its eyes and two tiny marbled horns. (2) Huge winter musk ox with a sweeping shaggy navy and silver mantle and enormous curved frosty ivory horns. (3) Small white floating snow lantern with nested pale mint diamond designs and red tassel tail, little golden eyes. (4) Graceful mint geometric snowflake sentinel with a vivid golden central eye and six separated-looking but attached pointed ice prism arms, trailing long red tail.
ROW 3: (1) Lavender blue translucent-looking baby jelly cube with tiny stub feet, red core heart like berry. (2) Majestic floating icy blue jellyfish spirit with broad faceted dome, red heart gem in center and three curling ribbon streamers below. (3) Plump cream ermine with frost-blue nose and black tipped tail. (4) Agile long-bodied snow weasel springing forward with two dark indigo icicle sabers at forelegs and a dramatic curling black tipped ice tail.
ROW 4: (1) Pale green-white pine cone chick with evergreen leaf shoots, round eyes. (2) Walking deep emerald conifer tree spirit with gnarled root arms, layered snow-laden pine branches, glowing amber eyes. (3) Small black and cream magpie with mirror shard collar and long tail. (4) Dark navy magpie with magnificent crystal shard wing feathers, silver beak and long curled twin tails, one bright cyan eye.
```

### 丹枫台 · [isles-06.png](isles-06.png)

图鉴 #339 至 #354

枫镰螳 → 焰叶双镰、扇尾鼠 → 金杏飞鼯、漆额螈 → 玄扇朱螈、叶冠狸 → 瑞云锦狸、折纸鹤 → 千叠朱鹤、脆柿仔 → 柿守古木、烟纹虎 → 燎云剑虎、伞耳蝠 → 绛伞夜蝠

```text
ROW 1: (1) A small cream and crimson maple leaf mantis, two bright green eyes, bent leaf claws. (2) Elite vivid vermilion praying mantis with twin wide autumn maple blade arms and thrown-back fan shaped maple wings, thin green waist. (3) Small plump russet squirrel with a large feathery ginkgo leaf for a tail. (4) Airborne copper flying squirrel stretched out with huge gliding membranes and a fan of brilliant golden ginkgo leaves for a tail.
ROW 2: (1) Shy black salamander with a single red lacquer mask-like marking on forehead. (2) Long, athletic scarlet fire newt with majestic black fan across back, ivory mask-like face plates and bright yellow eyes. (3) Little tan tanuki with a single golden leaf on forehead and black eye mask. (4) Huge rotund cinnamon raccoon dog with an ornate twisting cloud-pattern fur mantle of gold and dark brown and a massive ringed fluffy tail.
ROW 3: (1) Small white paper crane spirit shaped like folded ivory origami, red wing tips, black eyes. (2) Dramatic white Japanese crane-shaped bird with elegant long neck, broad angular vermilion and white origami wings, long black legs and golden beak. (3) Round red persimmon spirit with tiny pointed dark feet, green calyx cap and mischievous eyes. (4) Towering tree troll with thick legs, a mighty pumpkin-orange persimmon belly and fern brows under a canopy of autumn leaves.
ROW 4: (1) Little pale golden tiger kitten with curved smoky crimson stripes. (2) Magnificent fire tiger with flowing flame-like mane and long branching tail, amber and black stripes, white cheeks and sharp saber teeth, crouching. (3) A little night-blue bat spirit hanging inside a folded vermilion paper parasol-like wing. (4) A graceful large dark blue dusk bat unfurling connected purple and red parasol-like ribbed wing membranes, one long curved tail with a red tassel, fanged smile.
```

### 沉钟湾 · [isles-07.png](isles-07.png)

图鉴 #355 至 #370

葵冠鱼 → 绯扇狮鱼、抱藻仔 → 藻蓑儒艮、铜潜盔 → 深潜钟卫、香芋螺 → 幽旋菊石、黄角鳐 → 雷翼蝠鲼、斑沙鲽 → 赤背岩鲉、桃芽驹 → 锦枝海龙、银锚鲨 → 沉锚锤鲨

```text
ROW 1: (1) A small orange and white clownfish with a pale anemone crest, round fins. (2) A majestic coral red lionfish with layered ivory venomous fan fins, big striped dorsal spines. (3) Tiny sea-green baby manatee clutching a blade of kelp in its flipper. (4) Enormous blue-green dugong with a seaweed mantle on its back, white curled mustache and two ivory tusks, broad tail.
ROW 2: (1) Small cheerful golden brass diving bell with stubby navy legs and round aqua porthole eye. (2) A formidable heavy suit of bronze diving armor inhabited by a teal spirit, one circular cyan visor, large mechanical gauntlets, stout legs, corals on shoulders. (3) Lavender baby nautilus just peeking out of a tiny striped white spiral shell. (4) An ancient armored ammonite in a large striped violet spiral shell with flowing lavender tentacle arms and luminescent aqua spots, sinister eyes.
ROW 3: (1) Cute small cream-spotted indigo manta ray with two stubby yellow fins. (2) Huge dark blue flying manta ray with vivid yellow electric tracery, bright yellow horns and trailing zigzag tail, broad dramatic wings. (3) Squat sandy flounder with bulging eyes and pink fins, blue spots. (4) Lurking burgundy stonefish with rocky brown spikes and red frilled fins, large scowling mouth.
ROW 4: (1) Pink pygmy seahorse with two little mint leaves coming out of its head. (2) Intricate magenta leafy sea dragon with elegant curled tail, gold fins and flowing pink coral branches, proud long snout. (3) Tiny dark shark with a round silver anchor-shaped fin, fin tips silver. (4) Fierce blue-black muscular hammerhead shark with silvery armor head, two anchor-shaped fins and jagged white teeth, swimming diagonally.
```

### 星穹岬 · [isles-08.png](isles-08.png)

图鉴 #371 至 #386

星圈鸮 → 巡天镜鸮、发条块 → 月轮星仪、夜光蚕 → 星窗碧蛾、月坑鼠 → 银岩月兔、彗尾灵 → 逐月夜魄、蓝眼雏 → 银河屏雀、星芒蛛 → 月弧刃蛛、额星驹 → 曳星天马

```text
ROW 1: (1) Round indigo ground bird with brass telescope lens eyes and golden star-shaped ear tufts. (2) Ornate indigo celestial astronomer owl with gold telescope rings in layered spread wings and large circular cyan lens eyes. (3) Small floating cute pale yellow cubic piece of a celestial clock, deep blue face with two white glints and a brass winder. (4) A massive standing clockwork automaton sculpted like a brass astrolabe, broad segmented metal hands and armored feet, a large dark blue central dial with gold crescent at the center of its chest.
ROW 2: (1) Mint little caterpillar with three shining white star back spots and a rounded pink nose. (2) A dramatic emerald luna moth with four wide mint wings patterned in white stars and crescent gold eyespots, turquoise ribbon tails. (3) Tiny chubby pale gray moon rock mouse with lavender crater ears and a coiled tail. (4) A powerful moon hare spirit with large overlapping silver rock plates for long ears, crater-marked gray fur, a big glowing yellow eye and sturdy front paws.
ROW 3: (1) Littlest pale violet laughing ghost puff with an arcing comet tail and a dark face. (2) Fast violet astral wraith with crescent-shaped head, cyan eyes and a large swept lavender-blue comet tail trailing in two spikes behind, lean angular arms. (3) Dark blue feathery peacock chick with one closed tail feather ending in a single pink eye spot. (4) A brilliant cobalt peacock with tall rounded fan tail inlaid with concentric blue, teal and gold galactic eye spots, a little crown of three feathers.
ROW 4: (1) Little white eight-legged star-shaped spider with periwinkle joints and a golden diamond on back. (2) Large white armored cosmic spider, pale silver crescent scythe leg tips, navy spherical abdomen with glowing golden stars, four blue eyes. (3) Tiny silver and deep blue foal with a small golden star on forehead, white socks. (4) A heroic radiant deep midnight blue winged horse rearing up on muscular hind legs, large ivory and gold feather wings swept back, long flowing cerulean mane and stardust tail. Each design unique and clearly separated.
```

## 建筑、风物与背包图标

第 09 至 16 组同样使用内置 ImageGen 和透明底生成。切图命令与精灵图相同，每组得到 16 张独立贴图，存放在 `assets/scenery`。建筑、树、信灯、船、室内陈设各用独立的原生像素尺寸。背包图标统一为 16×16，编号取自 `design/items.csv` 的 `sheet` 和 `icon`。角色头像与绳索等小型动态图由游戏绘制。

| 组号 | 用途 |
| --- | --- |
| 09 | 八所岛屿驿站、村镇与潮灯港建筑、营地、摊位、祈笺门和矿洞 |
| 10 | 八盏信灯与八处地标 |
| 11 | 八种树木与八种野外采集物 |
| 12 | 船只、宝箱和驿站陈设 |
| 13 | 补给品和金币 |
| 14 | 装备 |
| 15 | 十二种收服道具、星盘扣与信件等物品 |
| 16 | 十二系技能书和界面图标 |

原始生成参数为 `transparent_background = true`。每组按照对应的通用提示与该组的追加提示顺次拼接。

### 场景通用提示

```text
Asset design for an original Chinese cozy coast and island pixel-art RPG, bright sun, detailed but clean and very legible 16-bit pixel game sprites, hand-placed square pixels with bold single-pixel deep ink navy-brown outlines. Strict orthographic front view with top surfaces visible like a 2D top-down RPG, absolutely NOT isometric, axis-aligned walls, horizontal bases. Crisp warm highlights from upper left and graphic cool stepped shadows within the silhouettes. Bright and cheerful color palette, navy linework, a limited 20-26-color ramp per piece, blocky color clusters, clean forms, no gradients, no bloom, no antialiased smooth lines. One isolated sprite in each equal grid cell. EXACTLY 16 different objects arranged in a perfectly even FOUR BY FOUR array on one square sheet, TRANSPARENT BACKGROUND, no background scenery, no frames, no lines, no written words or glyphs or numbers, no borders or ground outside a sprite, no detached sparkles, no characters. Leave generous clear fully transparent padding on all sides of EVERY object, no object cropped, no overlap, no common floor and zero drop shadows. Treat each sprite independently. Center of each column is strictly at x=12.5%,37.5%,62.5%,87.5%, centers of rows strictly at y=12.5%,37.5%,62.5%,87.5%. Max object width and height 20% of entire canvas. Each has a connected solid silhouette with all accessories attached. Use case: stylized game asset.

```

### 第 09 组

```text
BUILDINGS sheet. Every sprite is a different complete low, WIDE little building. Ratio near 1.45 wide to 1 high. Each has one clear centered front door on the bottom edge facing directly toward the viewer, flanked by small windows. Sprawling decorative roof, no external landscaping. Distinctive roof profiles. Include tiny mailbox or signboards ONLY with a small simple symbol, NO text. One-story only. Readable at 80 by 55 pixels each. Handmade 16 bit fantasy tile set.
ROW 1 left to right:
1. River reeds hut, straw thatch roof with mint green bands, round blue windows, yellow lanterns, tiny water wheel attached to side.
2. Pottery shop of terracotta red clay curved roof tiles and cream adobe walls, red door, one chimney kiln and several pots at sides.
3. Enchanted berry cottage with deep raspberry roof like layers of broad leaves, green timbering, berry trim, short stone steps.
4. Golden sandstone canyon posthouse, flat gold roof with blue patterned awning and terracotta chimney, stone columns and a coiled climbing rope.
ROW 2:
1. Cozy conifer timber cabin with large snow blanket on blue pitched roof, tiny icicles, warm amber windows, brick chimney.
2. Autumn vermilion maple guesthouse, oriental curved dark red and navy eaves, gold leaf crest, orange paper lanterns.
3. Undersea salvage workshop with teal metal roof, brass pipes, a broad round aqua porthole, attached coral branches, rust colored door.
4. Gorgeous indigo and gold celestial observatory, midnight blue dome above two low wings of the building, golden crescent moon on top, tiny telescope to one side, warm light in windows.
ROW 3:
1. Cheerful RPG village general store, rich tomato-red tiled gambrel roof with small golden bell on crest, wooden walls with cream plaster, striped red and cream awnings, vegetables in two small crates attached to front, centered dark door.
2. Cheerful town hall, ornate aqua-blue roof with golden star crest, cream facade with round clock, a flag to one side, broad turquoise double doors, little flowers below windows.
3. Harbor lantern repair workshop, vermilion tiled roof, red brick chimney, big lantern on wooden bracket, round orange lamp windows, sturdy wood walls.
4. Nautical maritime museum with turquoise tiled roof, white stone walls, large wooden ship's wheel emblem over central door, nautical rope, blue flags.
ROW 4:
1. Healer's big cream canvas tent with red cross-like simple four-petal red flower and red striped banding, big dark open entrance facing viewer, lantern, an attached satchel.
2. A small travelling market stall with red and ivory striped fabric awning, neat baskets of yellow and red fruit, lower wooden counter.
3. A Japanese red and gold roofed covered gateway between two vermilion pillars, wide dark opening.
4. A stone mine entrance, gray and dark teal layered jagged rocky crag surrounding a dark cave opening with timber beams, lanterns, tiny blue crystals.
```

### 第 10 组

```text
SHEET OF BEACON TOWERS AND VILLAGE LANDMARKS. Top two rows are exactly 8 fantasy lighthouse objects, small towers around 1.65 times as tall as wide, sturdy stepped base at bottom, a SINGLE large CLEAR visible luminous yellow or golden lens in center of the top section, an iconic roof above. The bottom two rows are eight unique original buildings/objects each also centered occupying the SAME CELLS. Readable at ~30x40 game pixels. Sparse detail, large bold blocks of color, outlines and readable silhouette. No buildings or terrain around them.
ROW 1, left to right:
1. A light tower fashioned from woven lake reeds with emerald canopy, golden lens held in an open pink lotus, straw and green base.
2. A terracotta pagoda signal lighthouse with three tiled red-orange eaves, cream stucco walls and a large yellow lens.
3. An enchanted tower made of leafy vines and fuchsia berries, a gold light nestled below a crown of leaves.
4. A desert lighthouse of stacked red sandstone ringed by gold ropes, an aquamarine enamel roof and glowing golden light in front.
ROW 2:
1. An icy white and sky blue prism watchtower covered with snow and icicles with large gold light in the center of a crystal crown.
2. A Japanese red maple shrine lantern tower with vermilion timber columns, curved pagoda roof and a golden light.
3. A fantasy underwater porthole lighthouse of oxidized teal copper ringed with a large brass collar, short coral branches climbing base, glowing gold round light.
4. A midnight indigo astronomical tower with a crescent moon finial, gold domed cap, gold globe of light against dark blue, a small attached gold ring around its pillar.
ROW 3:
1. A simple old wooden water wheel between two short wooden posts, in front view, broad blue-green paddles.
2. A short round red brick pottery kiln with a blazing orange mouth and red clay jars next to it.
3. An arched wooden garden trellis weighed down with magenta flowers and green vines.
4. A winch with bundled bronze cable and a round hand crank on a sandstone pedestal.
ROW 4:
1. A wooden snowy weathervane with a red and gold brass rooster pointing to the left over an icy base and teal flag.
2. A vermilion shrine gate with a deep navy curved lintel and hanging paper notes and gold rope underneath.
3. A large hanging bronze bell with blue patina anchored in its own timbered belfry with coral growing on its base.
4. A grand gold openwork armillary sphere (astronomer's instrument) with rotating celestial rings around a blue planet, ornate navy plinth.
```

### 第 11 组

```text
Sheet of outdoor foliage, tree sprites and resource gathering pickups. Strict four rows with four sprites per row, every object independent and centered, same bright sun, dark crisp outlines. First two rows contain EIGHT singular small trees with short flared trunk, compact silhouette, rounded canopies showing top, no shadow patches under them. Tree sprites with chunky clusters of leaves and three big value steps, legible as 32x32 game sprites. Last two rows are eight simple eye-catching round collectible nature materials, very iconic legible at 16x16.
ROW 1 trees:
1. Fresh jade and chartreuse round willow tree drooping long plumes of foliage down over a brown trunk.
2. A warm summer rusty pine tree of red clay and tangerine foliage, rounded canopy, chestnut brown forked trunk.
3. A lush vivid emerald round fruit tree with clusters of bright raspberry pink berries, twisted brown flared roots.
4. Dusty golden-yellow green solitary desert juniper with layers of dense, broad pads on a thick angular rust trunk.
ROW 2 trees:
1. Deep spruce with thick bulges of pure white fresh snow layered on top and blue-cyan shading below, conifer shape.
2. Spectacular autumn maple tree vivid scarlet, tangerine, golden yellow fluffy cloudlike treetop, dark boughs.
3. A large underwater branching coral tree of bright salmon pink and warm apricot, darker red beneath, teal plant growing at base.
4. A round mythical deep indigo star tree with lavender foliage, golden tiny bright diamond spots like stars on its leaves, midnight trunk.
ROW 3 collectibles, NO tree:
1. Three cream-white fluffy cattail seed heads on one bundle of green reed stems, compact fan shape.
2. A single curved terracotta roof tile shard etched with a light tan spiral.
3. A single bunch of bright raspberry-red wild berries attached to two fresh green leaves.
4. A little pile of golden sand with bright gold crystals embedded, strong chunky silhouette.
ROW 4 collectibles:
1. Iconic ice-blue cluster of 3 icicle shards with white gleam running across it.
2. A pair of winged golden red maple seeds attached to one short red maple leaf, not a tree.
3. Large glowing iridescent aqua pearl in a single open pink seashell.
4. Bold simple single sky blue star-shaped gem with one gold center in a small violet rock.
```

### 第 12 组

```text
Sheet of iconic fantasy coastal boats, chests, furniture, visual navigation props for the game world. Clear bold iconic silhouette, large chunks of light and shade for readability at around 32x32 game pixels. Each cell must be an independent, entirely connected object with no loose pieces, padding on all sides. Row 1 is entirely BOATS each seen from the side with sails high above connected to the boat, no sailor, no water. Each boat must point to the RIGHT. Remaining rows are FRONT VIEW game props like furniture.
ROW 1, left to right:
1. A simple small dark wooden shallow lake ferry with a striking red cloth canopy and one folded rectangular mustard yellow sail.
2. A little blue and ivory fantasy sailing ship with a wide triangular red and white striped sail, two tiny brass portholes and a pink pennant attached to the mast.
3. A little brown and gold wooden fantasy ship, regal deep turquoise triangular sail with one white star, gold prow, a blue pennant.
4. A small stout brass steampunk submarine, tiny top periscope, large teal round porthole, rear propeller.
ROW 2:
1. A closed red domed wooden treasure chest with golden trim and a brass central lock.
2. The same red and gold treasure chest but opened up with empty interior, no contents.
3. A completely separate smaller blue and gold chest shaped like a bulky travel bag with a little envelope tucked into straps.
4. Tall rounded Japanese-style red mailbox on a stone base with a wide dark slot and a cream closed envelope on the front.
ROW 3:
1. Decorative arched green and bronze indoor hearth stove with a bright orange fire.
2. Low carpenter workbench with vise, saw, wooden planks, brass gears and hammer on top.
3. Freestanding wooden notice board on two legs, pinned cream pieces of paper and red seals, a green awning on top, no writing.
4. Elegant golden brass telescope with a blue lens pointing diagonally upwards on a short wooden tripod.
ROW 4:
1. A wooden shop counter with stacked paper parcels and an inkstand.
2. A wide wooden bookcase filled with indigo, gold, red, cream and green books and a leafy pot on top.
3. A little bright red lamp with ornate golden metal casing on a dark ornate wooden post.
4. A single broad wooden cabinet with cubbies full of letters, small red envelope in the middle.
```

### 道具通用提示

```text
Original cozy 16-bit RPG inventory sprite sheet. A perfect evenly spaced 4x4 grid on transparent background exactly 16 separate pixel art icons in the 16 equal cells. No frames, scenes, floor, labels, text, characters, UI, symbols outside the objects, or shadows. ALL items must be easily readable at 20x20 pixels in the actual game! Use bold crisp SUPER SIMPLE chunky square pixels, extremely clear isolated silhouettes, dark navy-violet one pixel outlines, broad bright colorful forms with high contrast edge highlights at upper left, flat stepped shading with maximum 10 colors per item, slight three-quarter view. No gradients, smooth curves or soft reflections. Each object must be fully connected, have generous transparent margin on 4 sides, fit inside the center 70 percent of its own square, one sprite per cell, none touching, no detached sparkles. Do NOT merge cells or duplicate the same object. Consistent light and scale. Use case: stylized game assets.

```

### 第 13 组

```text
SIXTEEN inventory item sprites, inspired by the coast, berries and home cooking:
Row ONE from left: 1. A bright rosy round medicinal fruit with a small green leaf. 2. A small clear cyan vial of dew with one cork and a white star glint. 3. One bright red shrimp curled around a small golden fishing hook. 4. A blue-rimmed bowl of creamy seashell soup with a green garnish.
Row TWO: 5. A small golden lid jar of pine salve with a green leaf. 6. A pink flower bud with two tender mint leaves and a bright yellow core. 7. A reddish clay cooking pot with round lid and small handles. 8. A curvy glass honey pot full of golden honey with a white flower.
Row THREE: 9. A single yellow lightning bolt-shaped hard candy in pink twisted candy wrapping. 10. A bright icy blue lotus flower with pink center. 11. A green tea cup of jade with a pale handle and two leaves. 12. A round black iron cauldron of red seafood stew with silver fish tail peeking out.
Row FOUR: 13. A single turquoise glazed scalloped scale-shaped armor tile with a gold rim. 14. A wicker picnic basket filled with bread and berries, checked red cloth hanging on one side. 15. Three long green incense sticks in a small lavender burner. 16. Two overlapping shiny round gold coins pierced with small four-point stars.
```

### 第 14 组

```text
SIXTEEN distinct inventory icons of little fantasy equipment pieces. Exactly these in order.
Row ONE: 1. A silver clawed bronze ring with one red gem. 2. A looped gold necklace with a blue crescent-shaped gem. 3. A brown vest woven of vines with small bright green leaves. 4. Single red ankle boot with a tiny white wing at its heel.
Row TWO: 5. Blue water-patterned sash with ornate gold buckle. 6. Short deep crimson hooded cloak held with gold brooch. 7. A golden ankle ring with a small sky-blue winged pinwheel. 8. A gold-framed amber sun lens monocle on a chain.
Row THREE: 9. A spiky steel claw glove with three razor blades. 10. A soft light green shoulder shawl woven of reeds with a little blue knot. 11. A dark terracotta clay boxing glove with gold rivets and red bands. 12. Pink berry cluster brooch with green leaves and a gold rim.
Row FOUR: 13. Wide copper bracer set with a blue oval stone. 14. A silver necklace with icy blue crystal snowflake pendant. 15. A curved vermilion belt with a golden maple leaf buckle. 16. Pair of connected antique bronze and green-teal glass diving goggles.
```

### 第 15 组

```text
Exactly sixteen distinct fantasy inventory icons. First THREE ROWS consist of exactly twelve original magical capture bells and orbs. Each one is an old seafarer's ball-shaped Celtic jingle bell with a small fastening loop or knob on top. A BRIGHT ONE COLOR ENAMEL SHELL, metallic engraved ridges or swirls, a distinctive inset gem or large simple emblem on the face. No horizontal seam around the ball. No button. Each must have very different colors and decoration. These are magical floating bell artifacts in a cozy original fantasy adventure.
Row ONE: 1. Jade-green spirit bell with a gold star on the face. 2. Bright orange amber bell with crossed golden ribbons and ruby. 3. Dark violet night orb with a yellow crescent moon. 4. Turquoise ocean blue orb with one white wave.
Row TWO: 5. Red-orange bell with a pale lightning-bolt stripe. 6. Hot pink bell with a gold musical note. 7. Silvery lavender bell with white clouds. 8. Ice cyan orb with an indigo snowflake.
Row THREE: 9. Bright lime-green orb with a white spiral. 10. Chestnut bronze clock orb with a gold clock face. 11. Crimson orb with a pale heart in the center. 12. Deep peacock teal orb with a large bright yellow four-pointed star.
Row FOUR: 13. Small ornate midnight astrolabe-shaped clasp with a gold compass star. 14. Sealed cream envelope with scarlet wax seal. 15. Small golden brass and mahogany treasure key with a blue stone. 16. Single golden lighthouse insignia pin with two blue ribbons.
```

### 第 16 组

```text
Exactly sixteen distinct fantasy inventory icons. First THREE rows of twelve little CLOSED magical ELEMENTAL spell books, each in the same engaging slight 3/4 front facing angle with cream pages and gold corner details. A thick colored spine, bright solid color cover and a SINGLE bold elemental emblem dominating the center of the cover of each spell book. NO letters or writing.
Row ONE: 1. Green book with gold leaf. 2. Scarlet book with a golden flame. 3. Marine blue book with a white water droplet. 4. Yellow book with a dark blue lightning bolt.
Row TWO: 5. A tan brown book with a small white mountain peak icon. 6. Mint book with a dark green spiral gust. 7. Cyan-blue book with a white snowflake. 8. Purple book with vibrant pink poison drop icon.
Row THREE: 9. Blue-gray book with a silver gear. 10. Ivory white book with a bright orange sun. 11. Midnight navy book with a violet crescent. 12. Deep blue book with a gold star.
Row FOUR: 13. A small magnifier glass with a blue lens and a brown handle. 14. A small RED leather backpack with tan buckle straps. 15. A rolled cream parchment scroll with red knot. 16. A little square brass compass tilted open, with a blue face and one red needle.
```

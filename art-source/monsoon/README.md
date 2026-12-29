# 南麓织雨谷原始图集

原画由 OpenAI 图像生成工具按本项目的原创设定生成。保留本目录和相邻的全景底图，游戏使用 `assets/` 下导入的独立像素资源。本目录通过 `.gdignore` 隔离，不随 Windows 版分发。

- `monsoon-01.png` 至 `monsoon-08.png` 按青篁渡、梯灯田、织霞镇、伞菌涧、茶烟坡、丹炉坳、镜盐潭、归羽峰的顺序排列。每张四行四列，每行两组幼体与进化形态，合计 64 个家族和 128 张独立图。数据库家族 ID 为 557–620，图鉴编号为 1083–1210。
- `monsoon-09.png` 至 `monsoon-14.png` 依次是物品、房屋与竹筏、植物与岩石、织径地标与设施、展品与室内用品、草丛和点景。对应运行时图集 129–134，共 96 件。
- `../panoramas/vista-33.png` 至 `vista-36.png` 各含上下两幅战斗远景，运行时编号为 64–71。`title-monsoon.png` 是独立标题底图，水面波光、落叶和伙伴由 Godot 绘制。

## 按原始分辨率重新导入

在项目根目录使用匹配的 Godot 4.7.1 控制台程序。将第一条命令的 `--write` 改为 `--preview` 可以先检查切片，不覆盖资源。

```powershell
121..134 | ForEach-Object { godot --headless --path . --script tools/slice-atlas.gd -- $_ --write }
33..36 | ForEach-Object { godot --headless --path . --script tools/panorama.gd -- $_ }
godot --headless --path . --script tools/panorama.gd -- title-monsoon
```

## 生成记录

以下保存各组共同的生成说明，以及每张图各自的设计要求。重新生成可能得到不同的图，用已经保存的原图可以重建当前资源。

### 家族与形态

```text
Original battle sprite sheet for the misty mountains and silkworm valleys of an original Chinese monster-collecting game. Make ONE square transparent PNG with a PERFECTLY REGULAR four by four grid of 16 separate pixel creatures. Exactly FOUR centered characters in each row, four rows equally spaced. One isolated full-body sprite per invisible square cell. All feet, fur, ears and tail tips inside the cell, generous clear gutter between all characters, transparent space all around. Every adjacent pair is one baby monster and its terrific evolved form. Odd columns are babies only slightly smaller than the adult in the next even column. View in profile or three-quarter view, facing RIGHT ready for battle. Handcrafted early 2000s handheld JRPG pixel art: bold clean silhouettes rendered as 52 x 52 pixel art scaled nearest-neighbour, hard, square chunky pixels EVERYWHERE even in eyes and highlights, stair-step dark navy 1 pixel outlines, colorful limited 12-18 flat shades per creature, evocative expressive faces and convincing heroic poses, connected compact designs. No blur, no antialiasing, no smooth curves or gradients, no glow, no text, no numbers, no UI, no frames, no lines between cells, no scenery or floor shadows, NO detached floating effects. Exact layout left to right:
```

### monsoon-01

```text
Row 1: a round olive bamboo shoot pangolin with two little claws; a jade armored pangolin with golden-edged bamboo plates and long bent tail; a small white cheeked blue monkey with a leaf cape; an athletic deep teal langur with white beard and a huge curved golden tail.
Row 2: a round pale yellow tree frog with lime reed visor; a brilliant teal gliding frog spreading gold webbed toes; a baby brown spotted bamboo rat chewing a bamboo stem; a bulky bamboo rat with a bundle of bamboo flutes on its back.
Row 3: a tiny damselfly with cyan wings and red eyes; a vermilion long dragonfly with cyan blade wings; a plump speckled black salamander with mandarin belly; a large curled ink black giant salamander with fiery orange seal markings.
Row 4: a little white heron with one indigo leg raised; a tall purple crested heron with silver cloud-like wing markings poised on one foot; a tiny green-and-cream red panda with striped tail; an elegant red panda ranger with fern mantle and a mossy striped plume tail.
```

### monsoon-02

```text
Row 1: a little round white bird with golden rice sprout crest; a proud golden pheasant with amber rice sheaf tail; a mint snail with a tiny stacked terrace shell; a bulky jade gastropod carrying a layered flooded rice terrace shell.
Row 2: a sky blue buffalo calf with a bell; a huge indigo water buffalo with curved copper horns and red tassels; a small russet harvest mouse under a woven straw hat; a tawny harvest mouse striding with its round woven rice basket.
Row 3: a small amber loach with little catfish whiskers arched as if leaping; an imposing golden serpentine catfish with cobalt zigzag fins; a black seed beetle with a shining green carapace; a great scarab with a brilliant green shield shaped like rice leaves.
Row 4: a chunky tiny brown boar with pumpkin-orange squash stripes; a fearsome giant pumpkin boar with leafy head and ochre tusks; a round pink and cream egret chick with long curved beak; a graceful white crested ibis with salmon crescent wings unfurling.
```

### monsoon-03

```text
Row 1: tiny fat white silkworm with a lilac curl and black silk mask; a lavish ivory and plum imperial silk moth with patterned wings; a little orange kitten tangling in a yarn ball; a regal scarlet cat with enormous knotted silk scarf tail and golden tassels.
Row 2: a frail blue fish with a ribbon bow-shaped tail; an elaborate teal and magenta brocade carp with trailing fins; a simple red thread spool spider with shiny eyes; an elaborate black and red damask spider with a spool abdomen and six elegant hooked legs.
Row 3: a honey-brown puppy with a patchwork green vest; a sturdy guardian dog in patchwork green quilt armor, bronze ankle bands; a round velvet beetle with shears-shaped horns; a navy and silver scissor-horn stag beetle poised to cut silk.
Row 4: a tiny magenta bat wrapped in a lilac folded cloth; an amethyst silkwing flying fox with intricate gold wave motifs on its wings; a blue and white swallow chick with forked tails; a swift royal blue swallow with two long cloud-patterned ribbon streamers.
```

### monsoon-04

```text
Row 1: a white stoat kit under a scarlet toadstool cap; a fierce red-caped mushroom stoat with a long spotted tail; a turquoise round glowbug with purple cap eyes; a beetle with a huge teal glowing lantern for an abdomen, dark armored thorax.
Row 2: a plump violet cave newt with pale yellow frills; a great salamander with thick yellow trumpet fungi growing along its back; a little black hedgehog with pink-tipped quills; a pink crystal puffball porcupine with star shaped curled spines.
Row 3: little green snake coiled under leaf hood; a fierce jade hooded cobra, its hood shaped like a big pleated umbrella, pink eyes; a shy beige armadillo wrapped in bracket fungus plating; a burly dark brown armadillo with overlapping ivory scalloped shelf plates.
Row 4: a small blue-gray elephant calf with drooping ears; a magnificent rain elephant with a curled trunk, big teal lily pad ears and mist markings; a tiny deep purple woodland serval cub with amber mushroom-shaped ear tufts; a stalking night lynx with a smoky purple mantle, blue flecks and huge golden ear fans.
```

### monsoon-05

```text
Row 1: a tiny panda cub with a curled tea sprout on head; a bulky upright giant panda tea picker wearing a green woven sash; bright yellow plump tea leaf bird; a jade green and yellow laughingthrush with a tail of unfurling tea leaves.
Row 2: a plump striped brown tea kettle beetle with a little spout; a great burnished bronze teapot rhino beetle with a long spout horn; a caramel fluffy baby rabbit with pale foam crown; a nimble chestnut hare with swirls of white steam fur.
Row 3: a curled moss-covered tadpole with bronze coin spot; a verdigris coin toad sitting with open round eyes and gold ornament spots; a small camellia pink butterfly larva; a wide-winged rose and snow white swallowtail butterfly patterned with pink blossoms.
Row 4: a baby sika deer with tea twig antlers; a royal amber stag with elegant branching camellia-flower antlers; a small golden civet with black stripe and tail; an agile silk-furred golden masked civet with a long curling two-tone smoky tail and cinnamon leaf mane.
```

### monsoon-06

```text
Row 1: a tiny squat orange clay ox with black ceramic hooves; a sturdy terracotta bull with white spiral slip decoration and blue-glazed copper horns; a little lavender finch with a crest of fire; a fast lapis kingfisher with sweeping orange flame feathers and long dark beak.
Row 2: a little yellow ferret inside a cracked blue porcelain bowl; a wiry golden ermine with plated blue and white porcelain scales; a scarlet rock gecko with a brick crest; a crimson iguana with rows of roof tiles forming large armored dorsal spines.
Row 3: an impish smoky gray wildcat covered in soot; a striped obsidian panther with smoky curled gray ruff and tail; a stout brown earthworm curled like a strip of clay; a coiled terracotta wyrm with etched rings, glazed emerald eyes, ceramic fangs.
Row 4: a dark brown puppy with little amber ember spots and coiled tail; a fierce molten ceramic guardian hound with blazing mane and blazing paws; a small turquoise and white porcelain lion cub; a lion-shaped guardian beast with a great curling jade mane and decorated terracotta body.
```

### monsoon-07

```text
Row 1: a tiny white albino cave crayfish with silver pincers; a formidable blue crystal armored lobster with a single giant mirror claw; a tiny round white arctic fox with frosted ears; a slender regal pearl fox with an opalescent flowing crystal tail, turquoise eyes.
Row 2: a pudgy violet velvet cave bat with a silver nose; a mysterious midnight bat with stained-glass mirror segments in the wings; a pink coral nymph peeking out of a clam shell; an opalescent fan clam creature with a gleaming pearl face and an ornate open shell of lilac shell teeth.
Row 3: a chubby striped sapphire skate fish with yellow eyes; a great floating navy manta with a silver diamond edge and golden stinger; a silver ice mole with bright red nose; a well armored salt crystal badger with big aquamarine digging claws.
Row 4: a little angular pink rock tortoise with a red crystal shell; an armored tortoise with a fortress of rosy salt crystals; a small white albatross with a blue watercolor head mask; a soaring powder blue and white albatross with prismatic mirror feather tips.
```

### monsoon-08

```text
Row 1: a small brown bird of prey with a copper trigonal crest; a majestic black sun eagle with blazing gold wing edges; a plump pale purple cloud goat kid; a mighty lavender ram with spiral midnight blue horns and fluffy cumulus locks.
Row 2: a tiny russet mouse with pale yellow flying-squirrel flaps; a sky gliding golden squirrel with great navy glider wings shaped like a kite; a tiny red-billed crow with moon sigil; a mysterious three-legged midnight raven with a lilac eclipse disc pattern on its spread back wing.
Row 3: an amber firefly with a small cloud-blue wing collar; a robust luminescent yellow and cobalt beetle with angular lightning antennae; a puffy white baby yak with gold ear tips; an imposing mountain yak swathed in long white streamers of wool with silver and gold horns.
Row 4: a round sky blue phoenix chick with two red tail wisps; a magnificent azure phoenix with folded sapphire wings and red and white pennant tails; a small yellow fawn dragon with little white whiskers and tiny antlers; a majestic long eastern cloud dragon coiled compactly with pearl white mane, sky-blue scales, amber whiskers and red tassels, heroic noble guardian.
```

### 场景和物品

```text
ONE square RGBA transparent PNG sprite atlas for an original 2D overhead monster catching JRPG set in a subtropical Chinese mountain valley. Exactly 16 isolated full color individual object sprites, FOUR rows of FOUR, equal spacing and sizes centered in each of 16 equal invisible square cells, a wide transparent gutter surrounding each object. Hand-placed colorful pixel art from an early 2000s handheld. Hard crisp stair step dark navy pixel outlines, simple iconic design and rich turquoise and amber palette, bold contrast, clear at tiny scale. Strict top-down RPG view looking slightly down from the front, North is up. Ground lines run horizontally flat. NOT isometric, no vanishing point. No ground patch or exterior shadow. No gradient, no antialiasing, no text or letters or UI, no grid or border. Do not draw any characters or creatures. No detached details. Objects must never touch each other. Order from left to right, each numbered position is one object.
```

### monsoon-09

```text
Inventory icons. Each fills 72% of its square, like a small 24x24 pixel collectible item enlarged.
Row 1: one short cut emerald bamboo stalk with a leaf; a bunch of golden grains tied with red ribbon; a plump purple silkworm cocoon; red white spotted toadstool.
Row 2: two fresh tea leaves and a bud joined together; a little tilted jar dripping orange glaze; a rose salt crystal cluster; a single long sky blue feather with white tip.
Row 3: golden metal brooch shaped like a loom shuttle with red yarn; a traditional braided red and gold endless knot charm; cyan ice glass cup holding one blue dew drop; a white jade pendant with short purple tassel.
Row 4: a spherical amber and green bell with a wing emblem on the front; a spherical pink violet bell with twin plum petals; one little steaming green bamboo cup of tea; one square white flower decorated rice cake on lotus leaf.
```

### monsoon-10

```text
Buildings on the top two rows, all with a clearly visible front center open dark doorway on the bottom edge. Roofs slightly visible from above, structure faces us squarely. No fences or yards. Individual freestanding architectural sprites.
Row 1: a rustic green curved bamboo fishing hut on short stilts; a red and gold rice granary with a yellow thatched roof; an ornate indigo tiled wood silk shop with red lanterns and hanging colorful cloth; a timber forest herbalist hut with a giant pink mushroom cap roof.
Row 2: a mint and cream tiled tea house with a small golden teapot finial; an ochre pottery workshop with a red kiln chimney on the right; a white wall turquoise tiled salt hall with pink crystals attached; a gorgeous red lacquered observatory with three tiers of cobalt upswept roofs.
Rows 3 and 4 are freestanding special landmarks roughly two-thirds the size of buildings, no doorway.
Row 3: a tall green bamboo raft mast with small red sail and knotted rope tied to a post; a wooden terraced waterwheel; a large vertical loom with a gorgeous woven red and blue fabric; an orange and purple mushroom pavilion with a wooden sap collector vessel.
Row 4: a giant bronze tea cauldron on a wood base; an orange brick igloo-shaped glowing fire kiln; a tall brilliant turquoise mirror mounted within two curving stone pillars; a tall copper and gold wind chime tower with red ribbons and a feather tip.
```

### monsoon-11

```text
Individual subtropical trees, large vegetation and natural scenery tiles.
Row 1: a cluster of slender green bamboo stems and leaves; a rounded jade cypress tree; a twisted tree with dense round pink blossom canopy; a large green pine with pale layered foliage.
Row 2: a tiny cluster of growing bamboo shoots; a short fat tied rice bundle; a small low row of emerald tea bushes trimmed flat; a cluster of giant cream and vermilion mushrooms.
Row 3: a curled pile of blue and green ceramic pots; a large wet mossy rock with bright tiny orchids attached; a standing angular pink and cyan crystal cluster; a low gray rock with a knotted red prayer rope attached.
Row 4: large fan palm fronds sprouting from a single stem; two red fabric scarves suspended from a bamboo drying rack; a short bamboo fence with a rail and golden sheaf; a small stone shrine with a pagoda cap and warm lit center.
```

### monsoon-12

```text
Individual interaction stations, no tiles, rich brass trims. Large readable silhouettes, clear when scaled down to 32 pixels.
Row 1: an amber lantern atop a weathered gate post with green bamboo sign pointing RIGHT; two white doves carved from wood on a little wooden birdhouse shelter with a red triangular roof; a gold telescope on a blue wood tripod; a woven travel basket filled with leaves, red cloth inside.
Row 2: a circular open frame with crisscrossed scarlet and gold silk mounted on two feet; a little sewing desk with purple thread spools on a navy stool; a white and mint festival canopy tent with gold finial and teal awning; a small lit stone brazier with flame rising above a pile of firewood.
Row 3: green bamboo shoots tied with a yellow thread; a head of golden ripe rice on stalks; a branch with three pink silkworm cocoons; three small pink-capped glowing mushrooms.
Row 4: small earthen tea plant with five green leaves; a brown chunk of clay with spots of liquid orange glaze; a rose crystal salt cluster; two long silvery blue plumes stuck in moss.
```

### monsoon-13

```text
Individual exhibit treasures and workshop furniture for rural museum interiors.
Row 1: a boat with woven green bamboo hull and white sail on display; a miniature tiered model of terraced golden rice paddies; two crossed textile shuttles wrapped in violet silk; a big red spotted mushroom spore under a glass dome.
Row 2: a green tea caddy with gold leaf design; a pale blue repaired porcelain vase with gold crackle; an upright silver hand mirror with amethyst shell frame; an ornamental teal winged weather vane on a stand.
Row 3: a square yellow spinning wheel on a wooden stand; a low storage shelf of rolled colorful cloth; an upright orange wooden rack of glazed ceramic jars; a big low red bench with teal cushions.
Row 4: hanging bamboo wind chimes with jade ornaments; a violet and gold rainbow loom tapestry in a wood frame; a blue standing vase full of leafy bamboo; an ornate small teal weathervane machine with colorful banners.
```

### monsoon-14

```text
The top two rows MUST be leafy grass tufts. Each is one dense low mound of tall wild grass filling a near-square game tile, tops blown slightly to the right, shadowed base, no soil or pot or frame. Few colors in bright steps, light edging on top, colored dark green or teal shadow outline, tiny desert flower highlights. Row 1: fan of bright jade bamboo leaves; dense waving cluster of ochre and yellow ripe rice with green stems; lush turquoise green grass with tiny pink five petal blossom; dark blue-green fern foliage with small sky blue luminous spores in between. Row 2: short well clipped tea bush of bright pea green oval leaves; olive rushes tipped orange and golden vermilion; cool blue ice grass with pink salt flecks; tall sea-green mountain grass with pale cream cotton plumes. BOTTOM TWO ROWS are individual interactive objects. Row 3: old round bamboo handbasket with a folded blue fabric blanket inside; round grey granite hand-cranked grain mill with wood handle; bamboo clothesline with magenta and gold silk hung out to dry; a tiny wood shelter with red toadstool roof and one miniature door. Row 4: rustic stone stump tea table with TWO white tea cups on the top; large orange earthenware basket filled with blue porcelain shards; tall hollow pink crystalline salt column with black aperture on the side; traditional blue and orange mountain mail post, holding a folded fan-shaped paper boat at the top.
```

### 野外战斗背景

```text
Create a production pixel-art background sprite sheet, opaque landscape canvas 3:2 aspect. TWO DIFFERENT, equally tall panoramic background strips stacked vertically, top half and bottom half. Each strip spans the complete width, 3:1 wide and short. At exactly 50% canvas height end the upper image and begin the lower image with a hard straight cut, no border or gap at all. Each strip is an independent finished scenery. No gutters, no outer frame, no type, no letters or numbers, no icons, no logos, no UI, no creatures or human figures, no battle platforms, no circles. For a completely original cozy East Asian handheld monster adventure. Strict artisanal native 16-bit pixel art as if each wide strip was drawn by hand at just 480 by 172 pixels: bold readable blocks and chunky jagged stair-step silhouettes, limited hues & short 4-color ramps, selective clusters of sun-dappled highlights, clean blocky shadows, hard edges everywhere. No soft edges, no gradients, no blur, no antialiasing, no vector art, no painting or photographic material. Colorful yet calm. Horizontal classic side-on game battle scene from waist height looking level toward the distant horizon. A panorama with deep parallax, tiny distant landmarks at about the HORIZONTAL CENTER, layered midground and sweeping EMPTY level ground extending across the entire lower third of each strip where two sprites will stand. Do NOT frame the view with giant plants. In each strip keep the right area between 62% and 87% of the width low contrast and uncluttered for a combat sprite. Leave bottom-left open for a second character. Mild midday lighting with clear color separation, no sun disk. Landscape 1536x1024.
```

### vista-33

```text
TOP STRIP: Sunny emerald bamboo ferry crossing, thin cluster of tall bamboo on the far left, a low amber bamboo raft with one small red triangular pennant at horizontal center in a quiet turquoise river, distant misty blue karst mountains. Empty grass and sand bank foreground. BOTTOM STRIP: Sunlit gold rice harvest terraces, amazing curved hills striped with narrow pale blue flooded steps, a little red straw roof rice granary and one turning wooden water wheel in center, pale sky and puffy clouds. Flat warm yellow cut meadow foreground.
```

### vista-34

```text
TOP STRIP: Indigo and vermilion weaving town of tiled white houses along a canal, deep blue traditional roofs, distant colorful long silk streamers blowing from a drying platform, pink flowering trees and small humpback bridge. Pale warm stone river promenade foreground. BOTTOM STRIP: Magical misty shady mushroom glen behind a curtain of silk-thin waterfalls under an ancient tree, canopy, tiny yellow lights suspended over teal pools of water, one tiny red parasol rope bridge with flying pennants and happy dotted red toadstools groups in midground, empty fern green ground in front.
```

### vista-35

```text
TOP STRIP: Luminous spring morning among curved rows of tea bushes, mist curling off the hillsides, one small jade tiled brass teahouse and a tiny line of white steam rising straight up from a chimney, deep azure ridgeline. Empty mint meadow. BOTTOM STRIP: Sunset brick-colored mountains of a potters' valley, a tiny round traditional rustic ochre red brick kiln with fire glowing in the opening and three tiny tall chimneys at center, pottery jars, peach clouds, a sparse black pine to the extreme left. Broad open warm russet ochre dirt floor.
```

### vista-36

```text
TOP STRIP: Magical reflective salt lake, snowy mountains and suspended arc of falling water reflected in a perfectly still turquoise basin of water. A cluster of huge luminescent pale rose quartz crystals in middle ground and pale pink shoreline of flat salt in foreground. BOTTOM STRIP: At the very peak of a high green cliff above a vast bright ivory sea of clouds and hazy blue mountains, distant tiny red ridge folk pavilion with large hanging multicolored embroidered silks and wind vanes fluttering in the breeze. Sunlit high cyan sky with wisps, golden rays breaking through, empty jade meadow foreground. A glorious homecoming mood.
```

### title-monsoon

```text
A single spectacular wide landscape 16:9 opaque background plate for the opening screen of a completely original 2D creature-collecting RPG. Pure authentic 16-bit CONSOLE PIXEL ART with bold, deliberate low-resolution square pixel clusters, designed to read on an actual 480x270 pixel screen. Crisp stair-stepped outlines, carefully limited nuanced ramps of 4 to 6 solid tones per hue. No blur, NO painterly strokes, NO soft gradients, NO anti-aliasing. The setting is an East Asian bamboo ferry valley after a summer shower at golden sunrise. Stunning deep picturesque scene, joy and wonder. Composition MUST be strongly asymmetrical: ALL focal points in the left 46% of frame; the entire right 52% will be covered with opaque vertical game menu later so keep it understated plain silhouettes of dense pine green bamboo and mist over empty water continuing the valley. LEFT foreground, bottom 24 percent of frame is a broad empty flat platform of parallel honey-gold horizontal bamboo poles, with neat dark bindings, a bamboo ferry deck extending from the left edge just past center, clear and unoccupied for creature sprites to stand on later. LEFT rear quarter, frame a luminous refined wooden ferry pavilion with indigo upturned tiled roof, a small set of warm red hanging lanterns, low railings and silk banners beside a delicate arched vermilion bridge over a jewel turquoise river with short golden reflections. Behind, at about 27% frame width, distinct mountainside of terraced rice-paddies in fresh chartreuse, misty layered blue-green limestone spires, distant tiny temples, massive puffy peach and ivory sunrise clouds in an aqua sky. A tall narrow white waterfall to the left of center pouring into a turquoise pool. A few foreground dark emerald bamboo canes and leaves frame just the very left upper corner. Cozy rich colors of jade, apricot, dark ocean teal and rust red, sunbeams through fragments of mist, intricately designed but optically simple at small scale, classic horizontal scrolling video game terrain. The whole scene needs to fill the whole canvas. Absolutely no humans, creatures, silhouettes of characters or animals, text, writing, emblems, title, graphic designs, game menus, UI, grids, vignettes, screens, frames, borders or watermark. This is the art background ONLY.
```

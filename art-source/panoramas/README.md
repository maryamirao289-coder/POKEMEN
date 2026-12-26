# 风铃湾远景原画

使用内置 ImageGen 生成的原创双景图集。每次生成一个横幅，上下两幅画面。透明背景关闭。前 22 景对应地域编号，22 到 26 依次为港区矿道、晶洞、海上及两座海岛，27 为开场远景，28 至 35 对应洄声水道，36 至 43 对应云岭线。

源画位于此目录的 `vista-01.png` 至 `vista-22.png`。在项目根目录运行 `godot --headless --path . --script tools/panorama.gd` 可自动识别地平分界，去除接缝，按最近邻采样到 480 × 176 并压缩为每通道 5 位的像素调色板。单独处理第 8 张时加 `-- 8`。游戏仅加载 `assets/panoramas` 中的成图。重新生成时拼接以下共用提示词和对应组的英文段落。保留原稿可以精确重建资源。

## 洄声水道标题画

`title-river.png` 单独生成，运行 `godot --headless --path . --script tools/panorama.gd -- title` 生成 480 × 270 标题背景。转轮、流水、花瓣与三位初始伙伴由 `view/front.gd` 实时绘制。按 C 可以在游戏设置里切换三幅标题风景。

Create an original game title-screen BACKGROUND ONLY. Full bleed 16:9 landscape canvas. Pure gorgeous handcrafted 16-bit handheld JRPG pixel art, visible hard square pixels, logical 480 × 270 resolution, small clusters of 2–5 pixels, clean crisp stair stepped edges, no smoothing, no gradients. Flat opaque colors in a limited hue-shifted palette. Luminous bright spring morning in a fantasy river valley inspired by southern Chinese water towns. Composition is essential. Focus the scene in the LEFT HALF of the wide image. At x=17% y=48% a lovely tiny traditional ivory white plaster watermill with deep indigo blue curved tiled roofs and red lanterns sits just above a clear sparkling jade river, its wooden waterwheel with amber rim is at x=21% y=55%. Beside it a low stone moon bridge arches over a single stream at x=34% y=54%. Path to blue distant mountain peaks and a tiny waterfall, ribbons of mist. A few pale pink blossom trees and gentle willow leaves, vivid blue green banks. Mirror streaks of water with bright gold light dots. Keep top 30% on the left open with soft stepped clouds, a pale apricot sunrise and beautiful clear cerulean sky. The scene continues across the right half with river and paddy hills, smaller and more distant secondary details. Keep all features of the watermill, waterwheel and bridge entirely in the left 43 percent of the frame. A low grassy river bank along the bottom quarter is the foreground. Clearly readable silhouette shapes, nostalgic joyful exploratory mood, polished vivid color design. Do not paint any people, animals or characters. No letters or symbols, no text, no title, no menu, no UI, no border, no frame, no logos, no watermark, no brushwork or painterly texture, no photographic or smooth gradients.

## 共用提示词

Create a production pixel-art background sprite sheet, opaque landscape canvas 3:2 aspect. TWO DIFFERENT, equally tall panoramic background strips stacked vertically, top half and bottom half. Each strip spans the complete width, 3:1 wide and short. At exactly 50% canvas height end the upper image and begin the lower image with a hard straight cut, no border or gap at all. Each strip is an independent finished scenery. No gutters, no outer frame, no type, no letters or numbers, no icons, no logos, no UI, no creatures or human figures, no battle platforms, no circles. For a completely original cozy East Asian handheld monster adventure. Strict artisanal native 16-bit pixel art as if each wide strip was drawn by hand at just 480 by 172 pixels: bold readable blocks and chunky jagged stair-step silhouettes, limited hues & short 4-color ramps, selective clusters of sun-dappled highlights, clean blocky shadows, hard edges everywhere. No soft edges, no gradients, no blur, no antialiasing, no vector art, no painting or photographic material. Colorful yet calm. Horizontal classic side-on game battle scene from waist height looking level toward the distant horizon. A panorama with deep parallax, tiny distant landmarks at about the HORIZONTAL CENTER, layered midground and sweeping EMPTY level ground extending across the entire lower third of each strip where two sprites will stand. Do NOT frame the view with giant plants. In each strip keep the right area between 62% and 87% of the width low contrast and uncluttered for a combat sprite. Leave bottom-left open for a second character. Mild midday lighting with clear color separation, no sun disk.

## 第 1 组

TOP HALF: Balmy Windbell Bay, joyful pastoral summer village, emerald hills, little red tile roofs, a tiny ornate teal-roofed town hall with a brass star, a winding stream and footbridge and at the center a rustic wooden four-sail windmill. Big cotton clouds in a blue sky. A quiet dappled apple-green meadow in front with just a few gold wildflowers. BOTTOM HALF: Moon Reflection Lake. Serene jade and turquoise alpine lake with little ripples, reflected mountains, dark pine forest and soft lavender-blue distant peaks. At the center a bright red pavilion with curving tiled roof on a long covered pier. White water birds only as two distant tiny specks. Flat jade shallows with a few lily pads in the open foreground, cyan reflections.

## 第 2 组

TOP HALF: Bamboo Creek, verdant East Asian forest, dark green bamboo trunks to the far sides, sunlight falling between yellow-green leaves in angular pixel shafts, tiny suspended brass bells and aqua jade windchimes, clear shallow stream flowing under a miniature arched red bridge at center. Flat pale mossy green forest floor with sparse celadon pebbles. BOTTOM HALF: Vermilion Dunes. Southwest China Danxia red sandstone escarpments streaked in coral yellow and burnt orange, dry golden grasses, a tiny brazier standing on a distant stone arch in the center, scattered red crystals glowing near the cliffs. A clear blue hot sky, wide flat cinnamon-colored sand in front.

## 第 3 组

TOP HALF: Tidal Bay. Bright Pacific cerulean turquoise sea and small islands with red sandstone outcrops, a miniature cream and coral striped lighthouse with an old keeper's cottage on the central headland. Tiny flecks of white foam. Pale golden strand, glossy wet tide pools and powder blue shallows in front. BOTTOM HALF: Thunder Hill. Ancient copper lightning collectors on a ring of slate-blue hills, violet storm clouds layered with bright cream light leaks, an elegant brass lightning rod tower glowing with a single zigzag electric bolt above the middle ridge, tawny grass. Open amber steppe clearing in front with just little clustered hints of purple rocks.

## 第 4 组

TOP HALF: Quartz Gorge. Reddish sandstone canyon walls, chunky clusters of glimmering pale lilac and rose quartz along the edges, jagged distant peaks. An ancient arch over a dark crevasse at the center. Blue clear sky. Flat honey and sandstone floor. BOTTOM HALF: The Windmill Ridge. Breezy alpine hills with curved sweeping lines of pastel yellow wildflowers, diagonal broken lines of white clouds and a line of storybook Dutch windmills with scarlet roofs and cream sails in the distance at center. Blue horizon and tiny birds implied as pixels. Flat mint-green grassy turnout in front.

## 第 5 组

TOP HALF: Frostspring shore. Delicate frosted pines, brilliant layered cobalt alpine peaks with snowy ridges, radiant spacious sky and a sunlit frozen lake with a curling spring of meltwater. Tall clear blue crystal icicles on the left. A blue-white ice shelf in front, small slivers of reflected light. BOTTOM HALF: Mistmoss Fen. Strangely beautiful fantasy mangrove wetland. Huge twisted old willow trees with hanging vines, mysterious violet bioluminescent mushrooms to the edges, soft diffused mint sky over a maze of mossy wooden walkways. Still teal water with small luminous green lily pads fills the foreground.

## 第 6 组

TOP HALF: Old Iron Mine. Tawny rugged industrial hillside of weathered iron red and muted bronze, abandoned timber headframe and pulley wheel, shining steel mine rails winding into a distant stone tunnel; blue sky laced with apricot clouds. Rust-brown rocky ground in front. BOTTOM HALF: The Garden of Daybreak. Lush hilltop ruins of cream colored marble terraces, peach roses and lemon yellow blossoms, a monumental golden armillary sundial on a stone plinth precisely in the center. Bright light clouds and warm blue sky. Wide flat smooth yellow-green lawn with sparse white flagstones in the foreground.

## 第 7 组

TOP HALF: Eventide Woods. Tall dark indigo forest, shafts of pale blue daylight, violet blossoms glowing on shaded bushes, a distant ivy-covered round moon gate in an ancient East Asian stone wall at horizontal center. Low forest clearing in front, velvet purple moss and tiny fern silhouettes. BOTTOM HALF: Starfall Pool. Enchanted high caldera with a sparkling lake framed by indigo peaks, distant star shrine on a little island at horizontal center, ancient blue star monoliths. A teal aurora-like ribbon in a deep clear late-afternoon sky. The stars in the sky are mirrored as gold points in the dusky blue, level water in front.

## 第 8 组

TOP HALF: Reedlight Wharf. Lush East Asian water village, sunny willow and reed-lined lake with russet wooden waterwheel, thatched houses built on stilts and a little roofed sampan. Glowing lotus shaped lantern at center. Layered mint-green hills and golden reed beds. Very open, clear flat turquoise shallows in front with two small pink water lilies at the edge. BOTTOM HALF: Red Pottery Quay. Hillside kiln town of red brick and orange tiled roofs, long rows of round traditional dragon pottery kilns with amber furnace mouths and short trails of blocky cream chimney smoke, drying clay jars. A curving stone bridge over an inlet. Clear pale blue sky, wide warm terracotta-tiled ground in front.

## 第 9 组

TOP HALF: Berry Rainforest. Rich fern-green tropical valley with bunches of bright raspberry-colored fruit near the left, monumental glossy leaves covered in jewel water drops, a white foaming waterfall and rickety vine bridge at the horizontal center. Airy damp sky, wide sage green forest clearing kept clear in the foreground. BOTTOM HALF: Singing Gravel Canyon. Golden ochre quartzite buttes cut by an immense blue gorge, distant red rock spires. A long ropeway with two tiny suspended wicker mail baskets and an old winding winch. High bright sky with trailing cloud banks. Large flat sandy-yellow ledge in the foreground.

## 第 10 组

TOP HALF: Mirror Snowfield high among glacier peaks, azure shadows on shining white snow, a tiny mountain lodge with a red door, snow-covered alpine pine clumps, a scarlet wind vane with two trailing ribbons at the center. Brilliant cobalt sky, open white snowfield in the foreground. BOTTOM HALF: Maple Terrace. Lush golden vermilion maple forest, carved lacquer posts with strings of little folded cream paper birds, one dark red ceremonial wooden gate and a tea house with a curved tiled roof in the middle distance. Distant hazy layers of orange foliage. Wide level pale gold stone paving and a scattering of scarlet leaves in front.

## 第 11 组

TOP HALF: Sunken Bell Bay, a magical UNDERWATER panoramic vista. Sunbeams and the rippled ocean surface far above, shoals of tiny bubbles, dark cyan crags, red staghorn coral, a moss-covered antique bronze temple bell half-buried in seabed at horizontal center. A wide flat sandy aquamarine seafloor in front. BOTTOM HALF: Star Vault Cape. A high promontory above waves and a sea of clouds, a small gold and midnight-blue copper astronomical observatory and antique telescope, at horizontal center amongst purple flowering trees. Sparkling star constellations, pale sky gradually becoming deep cobalt at top. Wide open lavender lawn with silver flagstones in front.

## 第 12 组

TOP HALF: Echo Cavern upper mines, side-view daylight entrance chamber with warm amber lamps, dark stone archway centered on a set of thin rails, timber braces, little blue geode crystals on granite walls and hanging stalactites, cryptic teal depth. Clear flat brown-grey rock in front. BOTTOM HALF: Echo Cavern deep grotto underground; illuminated by large violet amethyst crystals at the edges, an ancient lost golden bell hanging above a distant brilliant turquoise waterfall and underground pool. Broad open blue-grey stone shelf with reflected lights at the bottom. Both underground interiors: no outdoor scenery or sky.

## 第 13 组

TOP HALF: Twin Sails Strait on the ocean. A double masted Chinese coastal fishing vessel with two tiny white sails and vermilion stripes, distant sea cliffs through puffy clouds at the horizon, very wide turquoise and cobalt ocean with simple luminous turquoise ripples, no visible land in foreground. BOTTOM HALF: Sailfeather Isle, verdant sunny tropical island, two windswept coconut palms on the far left and a small red-roofed lighthouse at center, orange pennants stretched to a wooden pier, white and pink conch shells glimmering at the edges of the sandy cove. Flat shallow transparent sea in the open foreground.

## 第 14 组

TOP HALF: Thundereef Isle, a ring of blue black basalt columns sculpted by crashing surf, violet evening thunderclouds behind a tiny golden lighthouse on the middle promontory, a few electric streaks and brilliant cobalt ribbons. Foreground open purple tide pools and level obsidian shelf. BOTTOM HALF: Panoramic view welcoming a traveler to the entire magnificent Windbell archipelago from a high flower meadow. A curving pale coastal path among tiny yellow flowers, clustered red-roof cottages and a tiny brass bell watchtower on a far hillside to the RIGHT, golden mountains reflected in opalescent teal water. Warm sunrise with cream clouds filling most of sky, soft rose gold horizon and birds like tiny dots, dark leafy edge at far left. Full-bleed pixel art, no logos or lettering.

## 第 15 组

TOP HALF: The old moon migration watermill wharf in early summer. A chunky dark blue tiled watermill with an ochre wooden water wheel stands on the opposite shore at center of a celadon river, distant willows, cedar arched bridges, an empty covered wooden skiff with red tassel, cream plaster houses and soft green mountains under turquoise sky. Broad still shallow water and flat sand in front. BOTTOM HALF: Sunlit rice polders at harvest, luminous gold terraces rippling from left to right divided by thin turquoise irrigation canals. One thatched granary and two straw cone stacks, small white rural cottages and blue hills. Straw-strewn golden green grassy levee across the bottom.

## 第 16 组

TOP HALF: Firefly lantern marsh. Deep teal reeds with golden cattails and lotus leaves in a tranquil green bay. A small jade roofed boathouse on stilts and glowing orange fish-shaped hanging paper lanterns, fireflies like little yellow stars in tree shade, luminous aquamarine sky and a blue mountain. Broad still water at front. BOTTOM HALF: Warm hot spring town of dyers. A red tiled dyehouse with a red stone chimney, cream walls. Long strips of hanging crimson and gold silk, steam above a hot turquoise pool, distant ruddy terraces and amber maples against an azure sky. The lower third is flat ochre earth.

## 第 17 组

TOP HALF: Windy riverside kite field. Two big orange and blue fish-shaped paper kites with long ribbon tails floating above a tiny kite workshop. Willow green bluffs across a strip of cyan river, little golden pennants in the wind and rolling white cumulus. Open light grassy foreground. BOTTOM HALF: Still subterranean river in a glorious geode cavern. Chunky indigo basalt and violet crystal clusters around a dark arch, small cyan waterfalls at the center glowing from a skylight, an old wooden walk and golden lantern in middle distance. Soft purple-gray gravel floor across the bottom. Calm and readable.

## 第 18 组

TOP HALF: Sapphire waterfall in the snowy land of kingfishers. A wide high turquoise cascade divided by snowcovered rock needles, ice arches, spears of glacial blue ice, little dark pines dusted in snow. A field of sparkling pale blue snow and ice across the bottom. BOTTOM HALF: Secret star spring observatory. A tiny white marble star temple with a midnight blue hemispherical dome and golden crescent on a tiny lake island, reflected in the pale violet alpine lake, high snowcaps, violet and rose trees, pale amber stars in a sky of turquoise and indigo. A broad empty shallow lavender shore in front with just a few ripples.

## 第 19 组

TOP HALF: Old narrow gauge country mountain mine railway, red tile train station with one yellow circular clock and a tiny old black steam engine on the middle distant tracks, a water tower and red semaphore, chestnut cliffs, warm sunlight over an open honey-colored gravel foreground. BOTTOM HALF: Windy highland green prairie with a curved railway viaduct and a tiny red train at the center in the middle distance. Round shrubs, little white yurts, a few wind-flattened grass tufts, rolling greens and mountains, large summer clouds; flat green pasture in front.

## 第 20 组

TOP HALF: The great salt mirror, beautiful aqua salt lake in the dry blue mountains. Small train of wooden salt wagons on an elevated rail embankment far away, chalk white angular cubic salt formations, and reflections of cotton clouds. Flat pale blue salt flats in front. BOTTOM HALF: Shaded cypress swamp wetland in late summer, jade green water between giant red brown bald cypresses and their knees. Dappled sunlight, a timber rail bridge far away with a small water level gauge, red marks only. A long quiet bank and a few pink lotus leaves in front.

## 第 21 组

TOP HALF: A high altitude cloud garden, a glorious greenhouse with a mint glass arched conservatory dome and white framework nestled in flowerbeds of pink camellias. Pink trees, turquoise mountain peaks emerging from a sea of white clouds, green open grassy foreground. BOTTOM HALF: Cobalt mountain pass with copper signal towers, wooden poles with brass lightning rods running along a rickety wooden train trestle across a high chasm and slate thunderclouds, distant gold sparks and lavender mountains. Washed blue-grey open flat stone ground in front.

## 第 22 组

TOP HALF: A shadowy blue oriental porcelain canyon. Red clay pottery climbing kiln built into the slopes left of center, a faint friendly orange furnace glow. A small rail car, a single blue and white porcelain milestone with stylized cobalt floral details, violet cliffs and dark indigo pines, flat lavender gravel foreground. BOTTOM HALF: Railway end station on top of a snowy mountain divide. Turquoise and violet aurora shimmering over snowy peaks, starlight. A cozy isolated red wooden station with golden lights in windows and a short blue train, little green saplings growing in rows by the tracks. Open snow field in front.

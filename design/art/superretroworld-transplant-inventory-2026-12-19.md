# SuperRetroWorld 移植美术资源清单

- **日期**：2026-12-19
- **移植目录**：`prototypes/duishancun-concept/`
- **主工程拷贝**：`src/world/maps/`（同相对路径的 PNG 已整包拷入，供三张底图使用）
- **来源包**：Super Retro World，作者 Gif，商店页 `https://gif-superretroworld.itch.io/`
- **许可**：见同目录 `Custom_Commercial_License.txt`。可用于成品游戏并允许修改；禁止把素材当独立资源包再分发；禁止用于训练或改进 AI。署名非必须，致谢可用 “Gif”。
- **统计口径**：只计移植目录内文件，不含 `.godot/` 缓存。PNG 尺寸为文件真实像素；文件名里的 `16x20`、`16x16`、`32x32` 多数是**单帧尺寸**，整张图往往是多帧条带或图集。

---

## 1. 总量

| 类别 | 数量 | 说明 |
|---|---|---|
| PNG 贴图 | 292 | 合计约 896 KB |
| `.png.import` | 292 | 与 PNG 一一对应 |
| 瓦片资源 | 1 | `Tilesets/Super_Retro_Tilesets.tres`（约 495 KB） |
| 场景 / 脚本 | 5 个 `.tscn`、3 个 `.gd` | 原型工程，不是主工程 `src/` |
| 许可与商店页 | 1 个 txt、3 个 html | `STORE` / `REVIEW` / `DONATE` 会跳转 itch |
| 其他 | 1 个 Unity `.controller` | `Props/Door/door_0_16x16_0.controller`，Godot 不用 |

按文件夹：

| 路径 | PNG 数 | 内容 |
|---|---|---|
| `Tilesets/` | 3 | 主瓦片图、自动地形、动画自动地形 |
| `Characters/` | 82 | 农夫动作、路人、动物、NPC 正面帧 |
| `Props/` | 207 | 房屋、作物、树石、箱桶、农具图标等 |
| **合计** | **292** | |

主工程 `src/world/maps/` 里，这 292 张 PNG 的相对路径全部都在。另外多出 13 张**不是这次移植包里的**自制图，见第 8 节。

---

## 2. 瓦片

路径：`prototypes/duishancun-concept/Tilesets/`

| 文件 | 真实尺寸 | 用途 |
|---|---|---|
| `SuperRetroWorld_Farming_Tileset.png` | 1792×1280 | 主图集。含草地灌木、树、悬崖、路、田、屋顶、墙、窗、农耕作物阶段、农具等，图上有英文分区标题。 |
| `SuperRetroWorld_Farming_Autotile.png` | 192×960 | 静态自动地形：多种草地/土路/石板/水面/花田的拼接块。 |
| `SuperRetroWorld_Farming_Autotile_Anim.png` | 1152×896 | 动画自动地形：水面、瀑布岸、彩色田埂等循环帧。 |
| `Super_Retro_Tilesets.tres` | — | Godot TileSet，引用上面三张图。三张原型地图和主工程地图都靠它铺地。 |

主工程农田水井不是单独 PNG，而是从主图集裁切：`region_rect = Rect2(352, 896, 32, 32)`。

---

## 3. 角色

路径：`prototypes/duishancun-concept/Characters/`

文件名 `16x20` / `32x32` 是单帧规格。例如 `farm_walk_01_16x20.png` 实际是 48×80，即 3 列 × 4 行的 16×20 行走帧。

### 3.1 农夫 `Characters/Farm/`（25）

| 组 | 文件 | 真实尺寸 | 内容 |
|---|---|---|---|
| 行走 16×20 | `farm_walk_01` … `04` `_16x20.png` | 各 48×80 | 四向行走，当前主角用 `farm_walk_01_16x20.png` |
| 行走图集 16×20 | `farm_walk_atlas_16x20.png` | 192×160 | 行走合图 |
| 行走 32×32 | `farm_walk_01` … `04` `_32x32.png` | 各 96×128 | 更大一档的行走帧 |
| 行走图集 32×32 | `farm_walk_atlas_32x32.png` | 384×256 | 32×32 行走合图 |
| 锄地 | `farm_hoe_01` … `04` `_32x32.png`、`farm_hoe_atlas_32x32.png` | 单张 96×128，图集 384×256 | 锄地动作 |
| 铲地 | `farm_shovel_01` … `04` `_32x32.png`、`farm_shovel_atlas_32x32.png` | 同上 | 铲地动作 |
| 浇水 | `farm_watering_01` … `04` `_32x32.png`、`farm_watering_atlas_32x32.png` | 同上 | 浇水动作 |

### 3.2 路人 `Characters/Characters/`（34）

| 文件 | 真实尺寸 | 内容 |
|---|---|---|
| `chara_0.png` … `chara_31.png` | 各 48×80 | 32 套路人行走条，可作背景摊主或村民候选 |
| `atlas_frame16x20.png` | 384×320 | 16×20 角色合图 |
| `atlas_frame32x32.png` | 768×512 | 32×32 角色合图 |

### 3.3 动物 `Characters/Animals/`（21）

多数为 48×80 行走条（单帧 16×20）：

- 鸟：`bird1` … `bird6`、`bird_standing`、`bird_additionnal`（文件名拼写如此）
- 兔：`bunny1`、`bunny2`
- 猫：`cat1` … `cat4`、`cat_mouse_additionnal`
- 狐：`fox1`、`fox2`
- 鼠：`mouse1` … `mouse3`
- 企鹅：`pinguin_22x22.png`，真实尺寸 88×88

### 3.4 其他角色图（2）

| 文件 | 真实尺寸 | 内容 |
|---|---|---|
| `Characters/NPC_front_frame_only.png` | 192×192 | 多套 NPC 正面站姿，适合挑背景摊主 |
| `Characters/CharaNude.png` | 64×80 | 裸模/底模行走条，当前场景未用 |

---

## 4. 道具

路径：`prototypes/duishancun-concept/Props/`

### 4.1 房屋 `Houses/Sprites/`（12）

单层农舍立面，高度多为 48 px，少数更高。当前自家房子用 `house_01.png`（63×48）。

| 文件 | 尺寸 |
|---|---|
| `house_01.png` | 63×48 |
| `house_02.png` | 75×48 |
| `house_03.png` | 75×48 |
| `house_04.png` | 76×61 |
| `house_05.png` | 64×48 |
| `house_06.png` | 75×48 |
| `house_07.png` | 75×48 |
| `house_08.png` | 76×64 |
| `house_09.png` | 63×48 |
| `house_10.png` | 80×64 |
| `house_11.png` | 80×48 |
| `house_12.png` | 76×48 |

这 12 张都是单层外观，没有现成的「两层红砖楼」。主工程后来另做了阶段房屋图，不在本移植包内。

### 4.2 作物 `Crops/Sprites/`（20）

每张是一条横向生长阶段，不是单株。当前主工程地块仍用色点画作物，这 20 张在原型三张地图里都没挂上。

| 文件 | 尺寸 | 文件 | 尺寸 |
|---|---|---|---|
| `crop_01.png` | 198×28 | `crop_11.png` | 126×27 |
| `crop_02.png` | 234×26 | `crop_12.png` | 126×25 |
| `crop_03.png` | 234×26 | `crop_13.png` | 126×28 |
| `crop_04.png` | 234×26 | `crop_14.png` | 126×26 |
| `crop_05.png` | 108×27 | `crop_15.png` | 126×26 |
| `crop_06.png` | 108×28 | `crop_16.png` | 126×26 |
| `crop_07.png` | 126×32 | `crop_17.png` | 126×26 |
| `crop_08.png` | 126×25 | `crop_18.png` | 126×27 |
| `crop_09.png` | 144×27 | `crop_19.png` | 126×25 |
| `crop_10.png` | 108×32 | `crop_20.png` | 126×26 |

### 4.3 树 `Trees/Sprites/`（15）

编号不连续，缺 `tree_06`、`tree_07`、`tree_14` … `tree_28`。

| 文件 | 尺寸 | 文件 | 尺寸 |
|---|---|---|---|
| `tree_01.png` | 32×39 | `tree_11.png` | 48×45 |
| `tree_02.png` | 48×48 | `tree_12.png` | 40×45 |
| `tree_03.png` | 32×43 | `tree_13.png` | 41×46 |
| `tree_04.png` | 43×45 | `tree_29.png` | 32×32 |
| `tree_05.png` | 16×32 | `tree_30.png` | 32×32 |
| `tree_08.png` | 16×32 | `tree_31.png` | 46×46 |
| `tree_09.png` | 32×38 | `tree_32.png` | 46×46 |
| `tree_10.png` | 32×42 | | |

### 4.4 石头 `Rocks/Sprites/`（46）

`rock_01.png` … `rock_46.png`，尺寸从 7×5 到 49×34 不等，含碎石、立石、大岩。

### 4.5 箱桶罐灯与盆栽

| 文件夹 | 数量 | 文件 | 尺寸要点 |
|---|---|---|---|
| `Barrels/Sprites/` | 5 | `barrel_01` … `05` | 前四张 16×20，`barrel_05` 为 15×15 |
| `Crates/Sprites/` | 8 | `crate_01` … `08` | 多为 16×16；`crate_07` 16×20；`crate_08` 31×22 |
| `Pots/Sprites/` | 27 | `pot_01`、`pot_02`、`pot_3` … `pot_9`、`pot_10` … `pot_27` | 多为 16×16；`pot_4`、`pot_8` 为 16×19。编号从 `pot_3` 起不再补零 |
| `Potted plants/Sprites/` | 15 | `potted_plant_01` … `15` | 一律 16×25。文件夹名含空格 |
| `Lamps/Sprites/` | 5 | `lamp_01` … `05` | 16×30、16×28、18×32、20×32 |
| `Books/Sprites/` | 7 | `book_01` … `07` | 13×13 或 23×11 |
| `Chest/` | 7 | `chest_01_16x32` … `07` | 每张 72×32，是开合条带，单帧约 16×32 |

### 4.6 门、火、水、农具、火把

| 文件夹 | 数量 | 说明 |
|---|---|---|
| `Door/` | 9 PNG + 1 Unity controller | `door_0` … `door_6`。文件名写 `16x16`，多数实际是 16×64 竖条；`door_4_16x16.png`、`door_5_16x16.png` 是 64×16 横条。另有带空格的 `door_4_16x16 1.png`、`door_5_16x16 1.png`。 |
| `Fire/` | 3 | `campfire_16x32.png` 48×128；`fire_01_16x32.png`、`fire_02_16x32.png` 各 96×32 |
| `Water/` | 6 | `water_01`/`02`/`waterfall` 为 48×16；瀑布效果两张 48×32；`water_03_48x48.png` 为 288×48 水面条 |
| `Farm/` | 4 | `farm_icons_1_16x16.png`、`farm_icons_2_16x16.png` 各 192×128（种子、果实、工具图标）；`farm_sickle_48x48.png`、`farm_sickle_slash_48x48.png` 各 144×192 |
| `Torches/Sprites/` | 18 | `Torch_01` … `Torch_17` 与 `torch_20_16x32.png`，一律 48×32 火焰条。缺 `Torch_18`、`Torch_19`。大小写不统一。 |

---

## 5. 原型场景实际用了哪些图

原型三张地图 + TileSet 一共点名 **52** 张 PNG。其余 **240** 张在移植包里，但原型场景没有引用，属于库存。

| 场景 | 引用 PNG 数 | 用到的类别 |
|---|---|---|
| `Scenes/map_farm_home.tscn` | 24 | 主角行走、`house_01`、桶箱罐灯盆栽、部分树石 |
| `Scenes/map_market.tscn` | 27 | 主角行走、`house_02/03/06/07`、摊位箱桶罐灯盆栽、`tree_11` |
| `Scenes/map_mountain.tscn` | 17 | 主角行走、树与石头 |
| `Tilesets/Super_Retro_Tilesets.tres` | 3 | 三张瓦片图 |
| `Scenes/Super_Retro_World_Sample_Scene.tscn` | 0 | 未挂 PNG 路径 |

三张地图共用的主角贴图是 `Characters/Farm/farm_walk_01_16x20.png`。

主工程农田场景另外从主图集裁了水井，并引用同一套移植 PNG；价牌、摊主、采集点、阶段房屋是后补自制图。

---

## 6. 命名与规格上的现状（只记录，不改名）

- 文件名大小写不统一：`Torch_01.png` 与 `torch_20_16x32.png` 并存；瓦片文件用 PascalCase。
- 有空格：`Props/Potted plants/`、`door_4_16x16 1.png`、`door_5_16x16 1.png`。
- 拼写：`bird_additionnal_16x20.png`、`cat_mouse_additionnal_16x20.png`。
- 编号跳号：树缺 06–07、14–28；火把缺 18–19；陶罐 `pot_3` 起不补零。
- 文件名尺寸 ≠ 文件尺寸：见上文，按单帧理解。
- 无完全重复文件（292 张 PNG 的内容哈希均不重复）。
- `door_0_16x16_0.controller` 是 Unity 动画状态机，不是 Godot 资源。

---

## 7. 移植目录里的非贴图文件

| 文件 | 角色 |
|---|---|
| `project.godot` | 原型工程，主场景 `Scenes/map_farm_home.tscn`，视口 1280×720 |
| `main.tscn` / `main.gd` | 原型入口 |
| `Scenes/player.gd`、`Scenes/map_router.gd` | 原型行走与切图 |
| `Custom_Commercial_License.txt` | 商业许可 |
| `STORE.html`、`REVIEW.html`、`DONATE.html` | 商店 / 评价 / 捐赠跳转页 |

---

## 8. 主工程多出来的自制图（不在移植包内）

这些在 `src/world/maps/`，不在 `prototypes/duishancun-concept/`：

| 路径 | 用途（按文件名） |
|---|---|
| `Characters/vendor_front_16x20.png` | 菜市场背景摊主 |
| `Props/Signs/Sprites/market_price_board_24x28.png` | 价牌 |
| `Props/Forage/Sprites/forage_hill_goods_24x20.png` | 堆山采集点 |
| `Props/Houses/Sprites/house_stage2.png` | 修院房屋 |
| `Props/Houses/Sprites/house_stage2_yard.png` | 修院院子 |
| `Props/Houses/Sprites/house_stage3_brick.png` | 两层红砖楼 |
| `Props/Houses/Sprites/house_stage3_yard.png` | 红砖楼院子 |
| `Props/Yard/Sprites/yard_fence_h_16x10.png` | 院墙横段 |
| `Props/Yard/Sprites/yard_fence_v_8x16.png` | 院墙竖段 |
| `Props/Yard/Sprites/yard_fence_corner_10x12.png` | 院墙转角 |
| `Props/Yard/Sprites/yard_lantern_12x18.png` | 院子灯 |
| `Props/Yard/Sprites/yard_paving_16x16.png` | 院子铺装 |
| `Props/Yard/Sprites/yard_plant_12x14.png` | 院子植物 |

---

## 9. 和当前画面的关系（便于以后取用）

- **已经在跑图里出现的**：三张瓦片、主角行走、部分房屋/树/石/箱桶罐灯盆栽。水井来自主图集裁切。
- **包里有、画面还没用的大宗库存**：20 条作物生长图、锄/铲/浇水动作、32 套路人、动物、门、火把、宝箱、农具图标、其余房屋。
- **玩法上还缺、移植包给不出的**：两层红砖楼、价牌、采集点同类外观。这些已在主工程用自制图补过，不在本移植目录。

# ADR-0003: 主场景保留，地图子节点替换，可种地固定 15 块

## Status

Accepted

## Date

2026-12-17

## Last Verified

2026-12-17

## Decision Makers

主人（授权按轻量补执行，地块维持 15）、助理9527（推荐把三张像素底图合进现有主工程）、本轮按已批准 GDD 记录

## Summary

可玩根场景继续是 `src/main/main.tscn`。农田家园、大平镇菜市场、堆山三张像素场景作为它的子节点替换，不调用 `change_scene_to_file` 换掉整棵树。可种地固定 15 块（5×3），西田和东田只决定这 15 块锚点摆在哪。

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH |
| **References Consulted** | `VERSION.md`、`breaking-changes.md`、`deprecated-apis.md`、`modules/rendering.md`、`modules/physics.md`。无 core 模块文档 |
| **Post-Cutoff APIs Used** | None。雨丝会碰到已核对的 `CanvasItem` 线条变细，那是绘制，不是本决策的场景 API |
| **Verification Required** | `change_scene_to_file` 的释放范围、`PackedScene.instantiate`、卸子节点：未核验。`TileMapLayer` 已在原型中使用，deprecated 表要求用它而不是 `TileMap` |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 |
| **Enables** | ADR-0004 |
| **Blocks** | None（现有 story 未引用本 ADR） |
| **Ordering Note** | 玩法对象先按 ADR-0002 放在根上，再换地图子节点 |

## Context

### Problem Statement

`world-map.md` 把三张 640×400 的像素底图定为地图契约，星型连通，以农田为中心，切图不重置天数、体力、背篓、米缸、田块和金钱，可种地维持 15。决定当时主工程是一屏色块，原型在另一个 Godot 工程 `prototypes/duishancun-concept/` 里。2026-12-19 起底图在 `src/world/maps/`，由 `MapRouter` 换图，原型工程已删除。

### Current State

主工程 `project.godot` 的运行场景是 `res://src/main/main.tscn`，根节点挂 `src/main/main.gd`，`_draw` 画地面、15 块地、房子和市场。`data/config.json` 的 `world.plot` 已是 5 列 3 行。原型三张地图的地面已经是 `TileMapLayer`。示例场景 `Super_Retro_World_Sample_Scene.tscn` 仍含旧 `TileMap`，不进入主工程。

### Constraints

- 原型的 `res://` 与主工程不是同一个项目，不能直接引用原型场景路径。
- GDD 的行为（星型、24 px 落点、18 px 触发、0.35 s 冷却、第二次切换丢弃、不重置玩法状态）要保留。
- 水井仍是浇全田，四个采集点仍是同一次 `forage`，腌菜缸不是加工入口。
- 房屋升级外观落在 `(3..9, 2..5)`，不得挡住门、米缸、腌菜缸和出生点。

### Requirements

- 开局 `Camera2D` zoom 3，能同时看到老瓦房、米缸、腌菜缸位和西田入口，视野不露出 640×400 之外。
- 地块数在合拢后仍是 15。

## Decision

把三张地图和它们依赖的瓦片、道具复制进主工程 `src/world/maps/`（农田 `map_farm_home.tscn`、市场 `map_market.tscn`、堆山 `map_mountain.tscn`），资源路径改到主工程。不复制带 `TileMap` 的示例场景。

`MapRouter` 放在 `Main` 下面，不是 Autoload。切换时：

- 置切换锁，记下目标 Marker 和偏移。
- 卸掉当前地图子节点，`instantiate` 目标场景并加为 `Main` 的地图槽子节点。
- 玩家放在目标 Marker 加上 GDD 表里的偏移。
- 清锁，开始 0.35 s 冷却。锁还在时再次请求直接丢弃。
- 目标没有对应 Marker：玩家留在该场景的 `Spawn`，不崩溃。

玩法数字按 ADR-0002 留在根上的对象里。地图场景只带碰撞、`Zones` 下的 Marker、瓦片和玩家精灵。

15 块地是 `FarmField` 里的数组，不是瓦片格子的数量。`plot_cols * plot_rows` 必须等于 15，并且农场地图提供长度 15 的锚点。西田、东田只是这些锚点的分组。启动时长度不对就中止。

像素图上的行走速度用 GDD 的 `80`（zoom 3）。一屏色块原型的 `250` 只留到色块路径删除之前，不和像素速度混用。玩家节点用 `CharacterBody2D`，移动写在 `_physics_process`。该节点的方法签名未在 physics 模块文档逐条列出，标未核验；2D 引擎仍是 Godot Physics 2D，这一条已在 `physics.md` 写明。

`world-map.md` 写了原型的 `change_scene_to_file`。本决策遵守该 GDD 的玩家可见契约和「不重置全局业务状态」。不在主工程根上调用 `change_scene_to_file`，因为那会卸掉 `Main`，而本项目按 ADR-0002 不把状态放进 Autoload。释放范围本身未核验，所以实现不依赖「换根场景还能留下 Main」。

### Architecture Diagram

```
Main（持久）
 ├─ 玩法对象（ADR-0002）
 ├─ HUD
 └─ MapSlot
      └─ map_farm_home | map_market | map_mountain
           Zones/Markers, TileMapLayer, Player
```

Portal 表与 GDD 相同：农田东口对市场西口（同第 16 行，偏移 ±24,0），农田北口对堆山南口（同第 15 列，偏移 0,∓24）。市场与堆山不直连。

### Key Interfaces

```gdscript
MapRouter.transition_to(scene_path: String, marker: String, offset: Vector2) -> void
FarmField.plot_count() -> int  # 恒为 15
```

玩家不查找 `/root/MapRouter`。`Main` 在实例化地图时把路由器引用交给玩家，或由路由器根据玩家坐标检测出口。

### Implementation Guidelines

- 必须把可种地数量固定为 15。禁止按西田、东田的底图格数加地。
- 必须只替换 `Main` 下的地图子节点。禁止对主场景调用 `change_scene_to_file`。
- 必须把 `MapRouter` 放在 `Main` 下。禁止再做 `/root/MapRouter` Autoload。
- 必须保留浇全田、四点一次采集、腌菜缸不响应加工。
- 必须使用 `TileMapLayer`。禁止把示例场景里的 `TileMap` 带进主工程。
- 切图期间必须把输入模式设为 `TRANSITIONING`（ADR-0004）。

## Alternatives Considered

### Alternative 1: 沿用原型，整树 change_scene_to_file

- **Description**: 主工程改成和原型一样，三张地图轮流当当前场景，路由器做成 Autoload。
- **Pros**: 原型已经连通，Portal 表可以原样搬。
- **Cons**: 玩法状态必须进 Autoload，和 ADR-0002 冲突。HUD 若画在地图上，会随场景一起卸掉。
- **Rejection Reason**: GDD 要求切图不重置业务状态，同时轻量补拒绝玩法 Autoload。持久根满足这两条。

### Alternative 2: 继续一屏色块，像素图只做参考

- **Description**: `main.gd` 的 `_draw` 留下，三张 tscn 不进主工程。
- **Pros**: 没有场景迁移。
- **Cons**: 和已批准的地图契约相反。15 块地没有西田、东田、出口和碰撞。
- **Rejection Reason**: `world-map.md` 写明像素底图是最终地图。色块路径只留到合拢完成。

## Consequences

### Positive

- HUD 和玩法对象自然活过切图。
- 15 块地的规则与底图美术解耦，改锚点不必改肥力公式。

### Negative

- 要从独立原型工程复制资源并改路径，第一次合拢是一次资源搬家。
- 色块 `_draw` 与像素场景会短期并存，必须有明确的切换完成点，避免两套移动。

### Neutral

- GDD 里的函数名 `change_scene_to_file` 在主工程换成子节点替换。玩家可见的 Portal 表不变。

## Risks

- 复制场景时漏了瓦片依赖，地图变空白。缓解：合拢后按 GDD 的 Marker 数量走一遍三个场景。
- 锚点不足 15 或超出两块田。缓解：启动断言锚点长度和 `cols * rows`。
- `instantiate` 未核验。缓解：失败时 `push_error` 并清切换锁，不把锁留在真。

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|---|---|---|
| world-map.md | TR-world-map-001 三张图、星型 Portal、Marker | 子场景与原型同一张 Portal 表 |
| world-map.md | TR-world-map-002 切图不重置玩法，地块仍为 15 | 状态在根上；锚点长度 15 |
| world-map.md | TR-world-map-003 切换锁、冷却、缺 Marker 不崩 | `MapRouter` 的锁与落点回退 |
| farming-soil.md | TR-farming-soil-001 5×3 不随底图加地 | 数组长度与配置相乘断言 |
| movement-interaction.md | TR-movement-interaction-001 像素图速度 80，对角线归一化 | 合拢后速度取 80；归一化在玩家移动里 |

## Performance Implications

- **CPU**: 一次切换实例化一张小地图，不在每帧加载。
- **Memory**: 同时只留一张地图。三张资源在导入后常驻与否未测，天花板仍是 512 MB。
- **Load Time**: 首次进游戏加载农田场景。未核验具体毫秒。
- **Network**: 无。

## Migration Plan

先让主工程在色块循环上保持可玩。合拢时复制三张 `map_*.tscn` 与其 `ext_resource` 到 `src/world/maps/`，改路径，加 `MapRouter`，把 `main.gd` 的地形 `_draw` 从玩法路径移除。HUD 的字可以留在 `Main` 的 `_draw` 或单独的 `CanvasLayer`。

**Rollback plan**: 地图槽可以暂时空着，回到色块绘制。不要为了回退去加 Autoload。

## Validation Criteria

- 从农田东口到市场、再回来，金钱和地块作物还在，落点符合偏移，0.35 s 内不弹回。
- 北口到堆山同样成立。市场与堆山之间没有直达出口。
- `plot_count()` 为 15。把配置改成 6×3 时启动失败。
- 切换进行中的第二次 `transition_to` 不产生第二张地图。

## Related

- ADR-0002 是状态留在根上的原因。
- ADR-0004 定义 `TRANSITIONING`。
- `design/gdd/world-map.md`、`production/levels/农田家园/layout.md`。
- 落地场景：`src/world/maps/map_farm_home.tscn`、`map_market.tscn`、`map_mountain.tscn`，路由在 `src/world/map_router.gd`。素材授权：`src/world/maps/Custom_Commercial_License.txt`。

# 第三方 KiCad 库

由 `download.sh` 拉取到本目录，默认根路径：

```
/data/Software/kicad-demos/libs
```

下文路径均相对于该目录；若移动了 `libs`，同步替换前缀。`download.sh` 会在直连失败时自动改用 `socks5h://127.0.0.1:1084`。

## 库路径总览

| 库 | 符号 | 封装 | 3D 模型 |
| --- | --- | --- | --- |
| Adafruit（社区 PCM 转换版） | `adafruit/package/symbols/Adafruit.kicad_sym`（库名须为 `PCM_Adafruit`）<br>`adafruit/package/symbols/Adafruit_Boards.kicad_sym`（库名须为 `PCM_Adafruit_Boards`） | `adafruit/package/footprints/Adafruit.pretty`（库名 `PCM_Adafruit`）<br>`adafruit/package/footprints/Adafruit_Boards.pretty`（库名 `PCM_Adafruit_Boards`） | 无 |
| SparkFun | `sparkfun/symbols/*.kicad_sym`，每个文件一个库，库名取文件名（如 `SparkFun-Connector`） | `sparkfun/footprints/*.pretty`，库名取目录名（如 `SparkFun-LED`） | `sparkfun/3dmodels/*.3dshapes/`；封装引用 `${SPARKFUN_KICAD_LIBRARY}/3dmodels/...` |
| Seeed OPL | `seeed/Seeed Fusion Component Libraries for KiCad/OPL_*.lib`（旧格式） | `seeed/Seeed Fusion Component Libraries for KiCad/OPL_*.pretty` | 无 |
| Seeed XIAO | `seeed/Seeed Studio XIAO Series Library/Seeed_Studio_XIAO_Series.kicad_sym`（库名 `Seeed_Studio_XIAO_Series`） | `seeed/Seeed Studio XIAO Series Library/`（目录内是散放的 `.kicad_mod`，库名 `Seeed_Studio_XIAO_Series`） | 封装引用 `${AMZPATH}/3dmodels/AMz3D.3dshapes/...`，仓库未附带该目录 |
| Seeed Wio-E5 | `seeed/Seeed Studio Wio Series/Wio-E5/LoRa-E5_kicad/LoRa-E5.lib`（旧格式） | `seeed/Seeed Studio Wio Series/Wio-E5/LoRa-E5_kicad/LoRa-E5.pretty` | `seeed/Seeed Studio Wio Series/Wio-E5/LoRa-E5-HF_3D_File.stp`（单文件，需手动挂到封装 3D 设置） |
| Olimex | KiCad 10：`olimex/KiCAD_Components/Used-In-KiCad_v10/*.kicad_sym`<br>旧版：同目录 `Used-In-KiCad_v7/`、`Used-In-KiCad_v6/`、根目录 `*.lib` | KiCad 10：`olimex/KiCAD_Footprints/Used-In-KiCad_v10/*.pretty`<br>旧版：`olimex/KiCAD_Footprints/*.pretty` | `olimex/KiCAD_Footprints/OLIMEX_3Dmodels/`；`download.sh` 会把原本指向 `${KISYS3DMOD}` 且自带模型存在的引用改写为 `${OLIMEXFOOTPATH}/OLIMEX_3Dmodels/...`，其余引用仍用 `${KISYS3DMOD}/...` |
| DigiKey（已停止维护） | `digikey/digikey-symbols/dk_*.lib`（旧格式） | `digikey/digikey-footprints.pretty`（库名 `digikey-footprints`） | 无自带；封装引用 `${KISYS3DMOD}/...` |

## 环境变量（Preferences → Configure Paths）

| 变量 | 值 | 用途 |
| --- | --- | --- |
| `SPARKFUN_KICAD_LIBRARY` | `/data/Software/kicad-demos/libs/sparkfun` | SparkFun 库根目录；封装引用 `${SPARKFUN_KICAD_LIBRARY}/3dmodels/...`，不要指向 `3dmodels` 子目录 |
| `OLIMEXFOOTPATH` | `/data/Software/kicad-demos/libs/olimex/KiCAD_Footprints` | Olimex 封装根目录；封装引用 `${OLIMEXFOOTPATH}/OLIMEX_3Dmodels/...`，不要指向 `OLIMEX_3Dmodels` 或 `Used-In-KiCad_v10` 子目录 |

## 添加 3D 模型搜索目录

KiCad 没有统一的 3D 模型搜索目录列表，而是按封装中的 3D 模型路径加载。新增目录的方法：

1. 打开 `Preferences → Configure Paths...`，在 Environment Variables 中新增变量，例如 `MY_3DMODELS`，值填模型目录的绝对路径。
2. 在封装的 3D 模型路径中使用 `${MY_3DMODELS}/xxx.step` 或 `${MY_3DMODELS}/xxx.wrl`（可带子目录）。
3. 修改已有封装时，在 `Footprint Properties → 3D Models` 中把模型路径改为上述变量形式。
4. 项目内模型无需新建变量：把模型放到项目目录，路径写 `${KIPRJMOD}/3dmodels/xxx.step`。
5. 设置后重开 3D 查看器或重新打开封装生效；也可编辑 `~/.config/kicad/10.0/kicad_common.json` 的 `environment.vars`（键为变量名、值为绝对路径），但建议通过 GUI 修改。

## 在 KiCad 中加载

本目录已生成完整的 `sym-lib-table`（212 个符号库）和 `fp-lib-table`（60 个封装库），可直接复制或软链接到工程目录，或合并进全局配置目录使用。下面仅为节选示例。

- 全局库表：`~/.config/kicad/10.0/sym-lib-table`、`~/.config/kicad/10.0/fp-lib-table`（10.99 用 `10.99/` 目录）
- 项目局部库表：工程目录下的 `sym-lib-table`、`fp-lib-table`
- 也可在 GUI 中加载：符号编辑器 `Preferences → Manage Symbol Libraries`，PCB 编辑器 `Preferences → Manage Footprint Libraries`
- 封装里的 3D 路径依赖上表环境变量，需在 `Preferences → Configure Paths` 中添加（详见上文「添加 3D 模型搜索目录」）

`sym-lib-table` 示例：

```
(sym_lib_table
  (version 7)
  (lib (name "PCM_Adafruit")(type "KiCad")(uri "/data/Software/kicad-demos/libs/adafruit/package/symbols/Adafruit.kicad_sym")(options "")(descr "Adafruit"))
  (lib (name "PCM_Adafruit_Boards")(type "KiCad")(uri "/data/Software/kicad-demos/libs/adafruit/package/symbols/Adafruit_Boards.kicad_sym")(options "")(descr "Adafruit Boards"))
  (lib (name "SparkFun-Connector")(type "KiCad")(uri "/data/Software/kicad-demos/libs/sparkfun/symbols/SparkFun-Connector.kicad_sym")(options "")(descr ""))
  (lib (name "Seeed_Studio_XIAO_Series")(type "KiCad")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Studio XIAO Series Library/Seeed_Studio_XIAO_Series.kicad_sym")(options "")(descr ""))
  (lib (name "OLIMEX_OTHER")(type "KiCad")(uri "/data/Software/kicad-demos/libs/olimex/KiCAD_Components/Used-In-KiCad_v10/OLIMEX_OTHER.kicad_sym")(options "")(descr ""))
  (lib (name "OPL_Capacitor")(type "Legacy")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Fusion Component Libraries for KiCad/OPL_Capacitor.lib")(options "")(descr ""))
  (lib (name "LoRa-E5")(type "Legacy")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Studio Wio Series/Wio-E5/LoRa-E5_kicad/LoRa-E5.lib")(options "")(descr ""))
  (lib (name "dk_Fuses")(type "Legacy")(uri "/data/Software/kicad-demos/libs/digikey/digikey-symbols/dk_Fuses.lib")(options "")(descr ""))
)
```

`fp-lib-table` 示例：

```
(fp_lib_table
  (version 7)
  (lib (name "PCM_Adafruit")(type "KiCad")(uri "/data/Software/kicad-demos/libs/adafruit/package/footprints/Adafruit.pretty")(options "")(descr ""))
  (lib (name "PCM_Adafruit_Boards")(type "KiCad")(uri "/data/Software/kicad-demos/libs/adafruit/package/footprints/Adafruit_Boards.pretty")(options "")(descr ""))
  (lib (name "SparkFun-LED")(type "KiCad")(uri "/data/Software/kicad-demos/libs/sparkfun/footprints/SparkFun-LED.pretty")(options "")(descr ""))
  (lib (name "Seeed_Studio_XIAO_Series")(type "KiCad")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Studio XIAO Series Library")(options "")(descr ""))
  (lib (name "OLIMEX_Antennas-FP")(type "KiCad")(uri "/data/Software/kicad-demos/libs/olimex/KiCAD_Footprints/Used-In-KiCad_v10/OLIMEX_Antennas-FP.pretty")(options "")(descr ""))
  (lib (name "OPL_Capacitor")(type "KiCad")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Fusion Component Libraries for KiCad/OPL_Capacitor.pretty")(options "")(descr ""))
  (lib (name "LoRa-E5")(type "KiCad")(uri "/data/Software/kicad-demos/libs/seeed/Seeed Studio Wio Series/Wio-E5/LoRa-E5_kicad/LoRa-E5.pretty")(options "")(descr ""))
  (lib (name "digikey-footprints")(type "KiCad")(uri "/data/Software/kicad-demos/libs/digikey/digikey-footprints.pretty")(options "")(descr ""))
)
```

SparkFun、Olimex、DigiKey、Seeed OPL 的其余库按同样规则逐项添加：文件名/目录名 basename 即库名。

## 说明

- Adafruit 官方没有 KiCad 库，这里是社区 PCM 转换版；符号封装链接使用 `PCM_Adafruit` / `PCM_Adafruit_Boards` 前缀，封装库名必须与之一致，否则符号找不到封装。该库不含 3D 模型。
- Seeed XIAO 封装目录没有 `.pretty` 后缀；若所用 KiCad 拒绝加载，可将目录改为 `Seeed_Studio_XIAO_Series.pretty` 或建立同名符号链接，并同步修改库表 URI。
- Seeed OPL、Seeed Wio-E5 和 DigiKey 只有 KiCad 5 旧格式 `.lib`，在只支持 `.kicad_sym` 的新版 KiCad 中需使用旧版 KiCad 或先转换格式。
- DigiKey 仓库上游已不再维护，其封装中的 3D 引用指向旧官方模型名，部分可能无法匹配当前官方 `packages3D`。
- Olimex 优先使用 `Used-In-KiCad_v10/` 下的符号和封装；旧目录与其他 `.lib` 仅供旧版 KiCad 使用。`download.sh` 已自动把 Olimex 封装中指向自带模型的 `${KISYS3DMOD}/...` 改为 `${OLIMEXFOOTPATH}/OLIMEX_3Dmodels/...`，少数上游缺失模型（如 `FBGA84_8m0X12m5.STEP`、`RGB2020.step`、`VEML6075.STEP`）仍无 3D 模型。

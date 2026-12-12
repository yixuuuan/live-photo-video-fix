# Live Photo Video Fix

让 iPhone Live 图转出来的视频，在剪映（CapCut）时间线上以正常速度、带声音播放。

## 问题

iPhone 相册里把 Live 图「存储为视频」后，得到的是可变帧率的 MOV 文件。把它拖进剪映：

- 预览时速度和声音都正常
- 拖到时间线轨道上，速度变得飞快，声音消失
- 速度显示为 1，轨道声音也没有关

原因：剪映预览按文件自己的时间标记播放，但时间线按项目帧率重新计算时长，可变帧率文件的时长被算错，音频也随之对不上。

解决办法：导入前把这些视频转成恒定帧率的 MP4（H.264 + AAC）。

## 这个工具做什么

- 批量扫描文件夹及所有子文件夹，自动识别 Live 图转出的视频
- 识别方式：文件名。Live 图转出的视频是长 UUID 命名（如 `B17C070C-B8EF-430F-A676-F8ABDDBD5FF6.MOV`），正常拍摄的视频是 `IMG_5759.MOV`。工具只转前者，正常视频不动，你的分类不用改
- 转成恒定 30fps 的 MP4，画质 CRF 18（视觉无损）
- 转完先校验：MP4 时长必须和原 MOV 对得上（误差 0.5 秒内），校验通过才删旧 MOV；失败的文件保留并提示
- 再次运行会自动跳过已转好的，只补漏的

## 使用方法

### macOS（双击版）

1. 装 ffmpeg（只需一次）：打开终端，运行 `brew install ffmpeg`
2. 下载本仓库，把 `LivePhotoFix.command` 和 `live-photo-fix.sh` 放进你的素材文件夹
3. 双击 `LivePhotoFix.command`。第一次被系统拦截时，右键点它选「打开」；如果提示没有访问权限，在终端输入 `chmod +x ` 后把文件拖进终端窗口，回车，再双击

### macOS / Linux（命令行版）

```bash
./live-photo-fix.sh --dry-run   # 先看会转哪些，不动任何文件
./live-photo-fix.sh             # 正式运行
```

选项：

| 选项 | 作用 |
|---|---|
| `--dry-run` | 只列出会转的文件，不做任何改动 |
| `--keep` | 转完保留原 MOV（默认校验通过后删除） |
| `--all` | 所有 MOV 都转，不只 Live 图的 |
| `--fps N` | 输出帧率，默认 30 |
| `--crf N` | 画质，数字越小越好，默认 18 |
| `folder` | 指定文件夹，默认当前文件夹（递归子文件夹） |

### Windows

1. 装 ffmpeg：`winget install Gyan.FFmpeg`
2. 把 `live-photo-fix.bat` 放进素材文件夹，双击运行

## 常见问题

**我的 Live 图视频文件名不是 UUID 格式怎么办？**
用 `--all` 把所有 MOV 都转。转正常视频没有坏处，画质一样，只是多一个 MP4。

**会不会误删文件？**
不会盲删。每个文件转完都要过时长校验，校验不过就保留原 MOV 并提示。建议第一次先 `--dry-run` 看一遍清单。

**转完的 MP4 能直接进剪映吗？**
能。恒定帧率、H.264、AAC 48kHz，剪映、Premiere、DaVinci Resolve 都认。

**为什么不用剪映自带的转换？**
剪映对这类文件的时长计算在导入阶段就错了，轨道上的变速工具改不回来。导入前转格式是最稳的办法。

## 背景

这个工具来自一次真实的剪辑：素材按日期分类好之后，发现所有 Live 图转的视频在剪映里都加速且无声。手动逐个挑出来转太麻烦，于是有了这个按文件名自动区分、批量转换、校验后删旧文件的脚本。

---

## English

**Problem:** Videos exported from iPhone Live Photos ("Save as Video") are variable-frame-rate MOVs. In CapCut they preview fine, but on the timeline they play too fast and lose audio, because the timeline recomputes duration from the project frame rate and gets it wrong.

**Fix:** Convert them to constant-frame-rate MP4 (H.264 + AAC) before importing.

**What this tool does:** Recursively finds Live Photo exports by filename (UUID-style names like `B17C070C-B8EF-...MOV`; normal camera videos named `IMG_xxxx.MOV` are left alone), converts them to 30fps MP4 at CRF 18, verifies the output duration matches the source, and only then deletes the original MOV. Re-runs skip finished files.

**Usage:** Install ffmpeg (`brew install ffmpeg` on macOS, `winget install Gyan.FFmpeg` on Windows), put the script in your footage folder, and run it. macOS users can double-click `LivePhotoFix.command`. Use `--dry-run` first to preview, `--keep` to retain originals, `--all` to convert every MOV.

## License

MIT

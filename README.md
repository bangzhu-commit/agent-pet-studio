# agent-pet-studio

> 把你心爱的宠物，或者任何你喜欢的动物，变成 Codex 桌面搭子。

![腊月弟弟跑动、跳跃、抬爪和等待的四组动作](assets/agent-pet-studio-hero.webp)

[English](README.en.md) · [5 分钟快速开始](docs/zh/quickstart.md) · [腊月弟弟完整复盘](docs/zh/layue-didi-retrospective.md)

`agent-pet-studio` 帮你把心爱的宠物，或者任何你喜欢的动物，做成一只会在 macOS Codex 里陪你工作、等你消息、偶尔卖萌捣乱的桌面宠物。

它不是另一套宠物生成器，也不复制 OpenAI 内置的生成管线。普通用户用这里的身份档案模板与 Codex 内置 `hatch-pet`、`$imagegen` 对话；进阶用户用随仓库提供的 Python CLI 检查格式、透明度并生成可人工检查的预览。

## 新增：每40分钟来捣乱一下

![腊月弟弟40分钟休息提醒概念演示](assets/demo/layue-didi-break-reminder.gif)

仓库现在包含一个真正可运行的 macOS 菜单栏小应用 [`AgentPetBreak`](apps/AgentPetBreak)。默认每40分钟，腊月弟弟会从当前显示器底部跑进来、跳一下、抬爪捣乱，然后问你要不要休息5分钟；如果没有操作，它会在17.5秒内自动离开。

- 不修改 Codex，也不会暂停正在运行的 Codex 任务；
- 跑动期间穿透鼠标，只有提醒卡片出现时才接收点击；
- 不申请辅助功能、屏幕录制或输入监控权限；
- 可切换20、40或60分钟，支持稍后5分钟、暂停和“今天先别闹”。

[查看可运行源码与使用方法](apps/AgentPetBreak) · [下载高清 MP4 演示](assets/demo/layue-didi-break-reminder.mp4)

## 最短路径

1. 在 macOS Codex 桌面端开启一个任务。
2. 上传 3～8 张宠物的自然照片。每张照片只需提供一种有用信息，不必凑齐固定角度。
3. 把下面这句话发给 Codex：

   ```text
   请使用内置 hatch-pet 工作流和 $imagegen，根据这些照片为我的宠物制作并安装一个 v2 Codex 桌面宠物。先建立宠物身份档案，不要预设它是猫、狗或四足动物；动作必须符合照片中可观察到的身体结构。
   ```

4. 需要更稳定的输入时，运行 `brief` 生成完整身份档案：

   ```bash
   python -m venv .venv
   source .venv/bin/activate
   python -m pip install -e .
   python -m agent_pet_studio brief --out my-pet-brief.md
   ```

5. 宠物制作完成后，校验和预览成品：

   ```bash
   python -m agent_pet_studio doctor
   python -m agent_pet_studio validate ~/.codex/pets/<pet-id>
   python -m agent_pet_studio preview ~/.codex/pets/<pet-id> --out ./qa
   ```

`brief` 是交互式的，物种字段可以留空。系统会优先描述轮廓、纹理、典型动作和不可虚构的身体结构。

## 先看照片，而不是先猜物种

推荐照片覆盖以下信息角色中的 3～8 项：

- 整体轮廓与身体比例；
- 头部、眼睛、喙、耳朵、冠羽、触角或头部鳞片；
- 侧面结构、身体长度、背甲弧度或尾部；
- 毛发、羽毛、鳞片、甲壳、斑点或颜色分区；
- 尾巴、翅膀、鳍、龟壳、角、爪子等标志部位；
- 自然的站、坐、趴、飞、游、爬、盘绕或缩壳姿态；
- 能体现警觉、慵懒、好奇、胆小或爱捣乱的性格瞬间。

不必为了补拍去翻转宠物、展开翅膀或强迫它运动。已有的自然照片通常更有价值。详见[宠物照片选择指南](docs/zh/photo-guide.md)。

## 固定状态，真实动作

Codex 需要固定的 9 组动画状态与 16 个观察方向，但宠物不需要被“猫化”或“人形化”。例如：

| Codex 状态 | 可迁移的表达 |
|---|---|
| `idle` | 呼吸、眨眼、鳍摆动、羽毛微动、触角活动、龟头轻探 |
| `running-left/right` | 行走、跑、跳跃移动、爬、滑行、游动、飞行 |
| `waving` | 摆翅、点头、摆尾、抬爪、动触角、探头 |
| `jumping` | 腾跃、扑腾、上浮、伸展、短暂离地、探出龟壳 |
| `failed` | 低头、缩壳、收翅、趴下、下沉、蜷缩、降低触角 |
| `running` | 专注观察、连续摆鳍、快速触角活动等“任务处理中”状态 |

完整映射见[身体结构与动作指南](docs/zh/motion-mapping.md)。

## 工具做什么、不做什么

| 命令 | 作用 |
|---|---|
| `doctor` | 只读检查 macOS、Codex 应用、`hatch-pet`、Python、Pillow 和本地宠物目录 |
| `validate` | 校验 `pet.json`、v2 尺寸、8×11 网格、已用/未用帧和透明度 |
| `preview` | 生成接触表、9 组 GIF 和 16 方向检查图 |
| `brief` | 交互式生成与物种无关的身份档案和可复制提示词 |

自动工具只能证明“包的结构正确”。宠物身份是否稳定、解剖是否合理、动作语义是否看得懂，仍需人工查看预览。

## “腊月弟弟”案例

[`examples/layue-didi`](examples/layue-didi) 是一只银色经典虎斑猫的真实成品案例，包括：

- `pet.json` 与透明 `spritesheet.webp`；
- 9 组状态 GIF；
- 8×11 接触表与 16 方向检查图；
- 脱敏后的 QA 摘要。

仓库不包含七张原始照片、会话日志、邮箱、本机路径或账号信息。“腊月弟弟”只是一只猫咪案例，不是其他宠物必须照抄的模板。

## 文档

- [5 分钟快速开始](docs/zh/quickstart.md)
- [宠物照片选择指南](docs/zh/photo-guide.md)
- [身体结构与动作映射](docs/zh/motion-mapping.md)
- [“腊月弟弟”完整复盘](docs/zh/layue-didi-retrospective.md)
- [故障排查](docs/zh/troubleshooting.md)
- [隐私与分享](docs/zh/privacy-sharing.md)
- [Codex v2 技术规格](docs/zh/v2-spec.md)
- [鹦鹉、乌龟、鱼类与长体爬宠身份档案示例](examples/briefs/zh)

## 许可证与声明

- 自引入新许可的提交起，本项目的原创代码、脚本与文档采用 [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE)，源码可见。此前按 [Apache-2.0](https://github.com/bangzhu-commit/agent-pet-studio/blob/fc1b8f5e9dc22ebff274cd3c599a0c9bf9764a69/LICENSE) 发布的版本继续适用原许可。
- 独立开发者可以按第 2(c) 条使用 Claude 或 Claude Code 开发自己的项目。第 2(a) 条排除的主体包括 Anthropic、其关联方及代表它们行事的人员。使用这些工具不会授予 Anthropic 留存本项目内容、用其训练或评测模型等权利。上传前请核对服务的数据处理条款。
- 第三方组件沿用各自的许可。
- “腊月弟弟”生成美术使用 [CC BY-NC 4.0](ASSET_LICENSE.md)，不得用于商业用途。
- 项目封面、演示 GIF/MP4 和 `AgentPetBreak` 内置精灵图均使用“腊月弟弟”生成美术，因此同样采用 CC BY-NC 4.0。
- 本项目是非官方社区项目，与 OpenAI 没有隶属、背书或合作关系。Codex、ChatGPT 和相关商标归其权利人所有。
- 本仓库不分发 OpenAI 内置 `hatch-pet` 的实现；使用时以你本机 Codex 版本内置的工作流与规格为准。

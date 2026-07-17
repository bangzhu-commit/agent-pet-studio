from __future__ import annotations

from dataclasses import dataclass


@dataclass
class BriefAnswers:
    name: str = ""
    species: str = ""
    personality: str = ""
    style: str = ""
    identity_features: str = ""
    movement: str = ""
    photo_roles: str = ""
    exclusions: str = ""
    anatomy_constraints: str = ""


ZH_LABELS = (
    ("name", "宠物名字"),
    ("species", "物种或类型（可留空）"),
    ("personality", "性格"),
    ("style", "希望的美术风格"),
    ("identity_features", "不可改变的身份特征"),
    ("movement", "典型姿态或运动方式"),
    ("photo_roles", "每张参考照片提供的信息"),
    ("exclusions", "照片中需要排除的人物、家具、笼子、医疗设备或其他动物"),
    ("anatomy_constraints", "不允许虚构的身体结构"),
)

EN_LABELS = (
    ("name", "Pet name"),
    ("species", "Species or type (optional)"),
    ("personality", "Personality"),
    ("style", "Preferred art style"),
    ("identity_features", "Identity features that must not change"),
    ("movement", "Typical posture or movement"),
    ("photo_roles", "What each reference photo contributes"),
    ("exclusions", "People, furniture, enclosures, equipment, or other animals to exclude"),
    ("anatomy_constraints", "Body structures that must not be invented"),
)


def collect_interactive(answers: BriefAnswers, language: str = "zh") -> BriefAnswers:
    labels = ZH_LABELS if language == "zh" else EN_LABELS
    for field, label in labels:
        if getattr(answers, field):
            continue
        value = input(f"{label}: ").strip()
        setattr(answers, field, value)
    return answers


def _display(value: str, fallback: str) -> str:
    return value.strip() or fallback


def render_brief(answers: BriefAnswers, language: str = "zh") -> str:
    if language == "en":
        return f"""# Pet identity brief

Pet name: {_display(answers.name, "My pet")}
Species or type (optional): {_display(answers.species, "Not specified; use visible structure only")}
Personality: {_display(answers.personality, "Not specified")}
Preferred art style: {_display(answers.style, "Let Codex propose a pet-safe style")}
Identity features that must not change: {_display(answers.identity_features, "Infer stable features across the references")}
Typical posture or movement: {_display(answers.movement, "Infer from natural postures in the references")}
What each reference photo contributes: {_display(answers.photo_roles, "Inspect each image by information role")}
Exclude from the photos: {_display(answers.exclusions, "Backgrounds and unrelated objects")}
Body structures that must not be invented: {_display(answers.anatomy_constraints, "No extra or anatomically impossible parts")}

## Copyable generation request

Use Codex's built-in `hatch-pet` workflow and `$imagegen` to create a macOS Codex desktop pet from the attached reference photos.

- First infer the pet's real observable structure. Do not assume it is a cat, dog, or four-legged animal.
- Preserve identity features that stay consistent across photos.
- Treat people, furniture, leashes, enclosures, aquarium decoration, medical equipment, and other animals as reference-scene content, not part of the pet.
- Map every animation state to movement that is plausible for this pet's anatomy.
- If references conflict, prefer the clearest and most stable evidence instead of combining incompatible features.
- Keep long bodies, wings, tail feathers, fins, antennae, and shells fully inside every sprite cell.
- When breed or species is uncertain, describe only visible features and do not guess lineage.
- Do not add limbs, joints, props, or gestures that the observed body structure does not support.
- Package the result as a Codex v2 pet with `pet.json` and `spritesheet.webp`.
"""

    return f"""# 宠物身份档案

宠物名字：{_display(answers.name, "我的宠物")}
物种或类型（可留空）：{_display(answers.species, "未指定；只依据照片中的可见结构")}
性格：{_display(answers.personality, "未指定")}
希望的美术风格：{_display(answers.style, "请 Codex 推荐适合精灵图的风格")}
不可改变的身份特征：{_display(answers.identity_features, "从参考照片中归纳跨照片稳定特征")}
典型姿态或运动方式：{_display(answers.movement, "从自然状态的照片中归纳")}
每张参考照片提供的信息：{_display(answers.photo_roles, "按信息角色逐张判断")}
照片中需要排除的内容：{_display(answers.exclusions, "背景和与宠物无关的物体")}
不允许虚构的身体结构：{_display(answers.anatomy_constraints, "不增加额外或不合理的身体部位")}

## 可复制的生成请求

请使用 Codex 内置 `hatch-pet` 工作流和 `$imagegen`，根据已附上的参考照片制作一个 macOS Codex 桌面宠物。

- 先从照片归纳宠物真实、可观察的身体结构，不预设它是猫、狗或四足动物。
- 保留跨照片一致的身份特征。
- 人物、家具、牵引绳、笼舍、鱼缸装饰、医疗器材和其他动物属于拍摄场景，默认不属于宠物。
- 将每个固定动画状态映射为符合该宠物解剖结构的动作。
- 如果参考照片互相冲突，选择最清晰、最稳定的证据，不拼接不兼容的特征。
- 长身体、翅膀、尾羽、鱼鳍、触角和龟壳必须完整放入每个精灵格。
- 不确定物种或品种时，只描述可见特征，不猜测血统。
- 不增加照片中没有依据的肢体、关节、道具或人类手势。
- 最终按 Codex v2 宠物格式打包 `pet.json` 与 `spritesheet.webp`。
"""

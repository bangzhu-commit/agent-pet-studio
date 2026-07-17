from __future__ import annotations

import unittest

from agent_pet_studio.brief import BriefAnswers, render_brief


class BriefTests(unittest.TestCase):
    def test_zh_brief_is_species_neutral(self) -> None:
        rendered = render_brief(
            BriefAnswers(
                name="小绿",
                species="鹦鹉",
                identity_features="橙色腹部、灰色头部、长尾羽",
                movement="短距离扑腾、歪头观察",
                anatomy_constraints="不能增加手臂或额外翅膀",
            ),
            "zh",
        )
        self.assertIn("不预设它是猫、狗或四足动物", rendered)
        self.assertIn("长身体、翅膀、尾羽、鱼鳍、触角和龟壳", rendered)
        self.assertIn("不能增加手臂或额外翅膀", rendered)

    def test_en_brief_does_not_require_species(self) -> None:
        rendered = render_brief(BriefAnswers(name="Mystery"), "en")
        self.assertIn("Not specified; use visible structure only", rendered)
        self.assertIn("Do not assume it is a cat, dog, or four-legged animal", rendered)

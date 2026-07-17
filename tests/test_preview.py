from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from agent_pet_studio.preview import render_previews

from test_validate import make_valid_pet


class PreviewTests(unittest.TestCase):
    def test_preview_outputs_expected_media(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            pet_dir = make_valid_pet(root)
            outputs = render_previews(pet_dir, root / "qa")
            names = {path.name for path in outputs}
            self.assertIn("contact-sheet.png", names)
            self.assertIn("look-directions.png", names)
            self.assertIn("idle.gif", names)
            self.assertEqual(len(outputs), 11)

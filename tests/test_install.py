import json
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
INSTALL_SH = REPO_ROOT / "install.sh"
UNINSTALL_SH = REPO_ROOT / "uninstall.sh"
MODELS_JSON = REPO_ROOT / "models.json"


def run_script(script: Path, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["bash", str(script), *args],
        cwd=str(REPO_ROOT),
        text=True,
        capture_output=True,
        check=False,
    )


class SpecHintInstallerTests(unittest.TestCase):
    def test_shell_syntax(self) -> None:
        for script in (INSTALL_SH, UNINSTALL_SH):
            res = subprocess.run(["bash", "-n", str(script)], text=True, capture_output=True, check=False)
            self.assertEqual(res.returncode, 0, msg=f"bash -n failed for {script}: {res.stderr}")

    def test_models_catalog_schema(self) -> None:
        data = json.loads(MODELS_JSON.read_text(encoding="utf-8"))
        self.assertIn("updated", data)
        platforms = data.get("platforms", {})
        self.assertEqual(set(platforms.keys()), {"claude", "codex", "agy"})
        for key, cfg in platforms.items():
            for field in ("label", "light", "workhorse", "heavy", "efforts"):
                self.assertIn(field, cfg, msg=f"{key} missing {field}")
            self.assertEqual(cfg["efforts"], ["low", "medium", "high", "xhigh"])

    def test_token_footprint_budget(self) -> None:
        ko_text = (REPO_ROOT / "rules" / "spec-hint.ko.md").read_text(encoding="utf-8")
        en_text = (REPO_ROOT / "rules" / "spec-hint.en.md").read_text(encoding="utf-8")
        skill_text = (REPO_ROOT / "SKILL.md").read_text(encoding="utf-8")
        ko_size = len(ko_text.encode("utf-8"))
        en_size = len(en_text.encode("utf-8"))
        skill_size = len(skill_text.encode("utf-8"))
        frontmatter = skill_text.split("---", 2)[1]
        frontmatter_size = len(f"---{frontmatter}---".encode("utf-8"))

        self.assertLess(en_size, 680)
        self.assertLess(ko_size, 760)
        self.assertLess(frontmatter_size, 350)
        self.assertLess(skill_size, 2200)
        self.assertIn("DSRA", ko_text)
        self.assertIn("VETO", ko_text)
        self.assertIn("xhigh", ko_text)
        self.assertIn("DSRA", en_text)
        self.assertIn("VETO", en_text)
        self.assertIn("xhigh", en_text)

    def test_dry_run_no_mutation(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / ".claude").mkdir()
            (home / ".codex").mkdir()
            (home / ".gemini" / "config").mkdir(parents=True)

            res = run_script(INSTALL_SH, "--home", str(home), "--lang", "ko", "--dry-run")
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            self.assertIn("[dry-run]", res.stdout)
            self.assertFalse((home / ".claude" / "CLAUDE.md").exists())
            self.assertFalse((home / ".codex" / "AGENTS.md").exists())
            self.assertFalse((home / ".gemini" / "config" / "GEMINI.md").exists())
            self.assertFalse((home / ".claude" / "skills" / "spec-hint").exists())

            ures = run_script(UNINSTALL_SH, "--home", str(home), "--dry-run")
            self.assertEqual(ures.returncode, 0, msg=ures.stderr)

    def test_auto_detect_and_preserve_existing_rules(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            claude_rule = home / ".claude" / "CLAUDE.md"
            codex_rule = home / ".codex" / "AGENTS.md"
            agy_rule = home / ".gemini" / "config" / "GEMINI.md"

            claude_orig = "# Claude User Rules\nAlways run pytest.\n"
            codex_orig = "# Codex Rules\nPrefer rg.\n"
            agy_orig = "# Antigravity Rules\nKeep responses concise.\n"

            for path, content in (
                (claude_rule, claude_orig),
                (codex_rule, codex_orig),
                (agy_rule, agy_orig),
            ):
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")

            res = run_script(INSTALL_SH, "--home", str(home), "--lang", "ko")
            self.assertEqual(res.returncode, 0, msg=res.stderr)

            for path, orig in (
                (claude_rule, claude_orig),
                (codex_rule, codex_orig),
                (agy_rule, agy_orig),
            ):
                text = path.read_text(encoding="utf-8")
                self.assertTrue(text.startswith(orig))
                self.assertIn("<!-- spec-hint:start -->", text)
                self.assertIn("<!-- spec-hint:end -->", text)
                self.assertIn("권장 스펙", text)
                self.assertIn("S+R+A", text)
                self.assertIn("VETO", text)
                self.assertIn("xhigh", text)
                backups = list(path.parent.glob(f"{path.name}.spec-hint.bak.*"))
                self.assertEqual(len(backups), 1)
                self.assertEqual(backups[0].read_text(encoding="utf-8"), orig)

            claude_text = claude_rule.read_text(encoding="utf-8")
            self.assertIn("Haiku 5.5 / Sonnet 5.5 / Opus 5.5", claude_text)
            self.assertNotIn("Hydrogen", claude_text)
            self.assertNotIn("GPT-6", claude_text)

            codex_text = codex_rule.read_text(encoding="utf-8")
            self.assertIn("GPT-6 Luna / GPT-6.2 Sol / GPT-6.2 Astra", codex_text)
            self.assertNotIn("Haiku", codex_text)
            self.assertNotIn("Hydrogen", codex_text)

            agy_text = agy_rule.read_text(encoding="utf-8")
            self.assertIn("Hydrogen / Neon / Carbon", agy_text)
            self.assertNotIn("Sonnet", agy_text)
            self.assertNotIn("GPT-6", agy_text)

            for sdir in (
                home / ".claude" / "skills" / "spec-hint",
                home / ".codex" / "skills" / "spec-hint",
                home / ".gemini" / "skills" / "spec-hint",
            ):
                self.assertTrue((sdir / "SKILL.md").is_file())
                self.assertTrue((sdir / "references" / "criteria.md").is_file())

    def test_idempotent_install_and_lang_switch(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / ".claude").mkdir()
            claude_rule = home / ".claude" / "CLAUDE.md"
            claude_rule.write_text("# My Header\n", encoding="utf-8")

            res1 = run_script(INSTALL_SH, "--home", str(home), "--lang", "en", "--no-backup")
            self.assertEqual(res1.returncode, 0, msg=res1.stderr)
            text1 = claude_rule.read_text(encoding="utf-8")
            self.assertEqual(text1.count("<!-- spec-hint:start -->"), 1)
            self.assertIn("Spec Hint", text1)
            self.assertIn("S+R+A", text1)
            self.assertIn("VETO", text1)
            self.assertIn("xhigh", text1)

            res2 = run_script(INSTALL_SH, "--home", str(home), "--lang", "ko", "--no-backup")
            self.assertEqual(res2.returncode, 0, msg=res2.stderr)
            text2 = claude_rule.read_text(encoding="utf-8")
            self.assertEqual(text2.count("<!-- spec-hint:start -->"), 1)
            self.assertEqual(text2.count("<!-- spec-hint:end -->"), 1)
            self.assertIn("권장 스펙", text2)
            self.assertNotIn("Spec Hint:", text2)

    def test_status_output(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / ".claude").mkdir()

            before = run_script(INSTALL_SH, "--home", str(home), "--status")
            self.assertEqual(before.returncode, 0, msg=before.stderr)
            self.assertIn("not installed", before.stdout)

            run_script(INSTALL_SH, "--home", str(home), "--lang", "en")
            after = run_script(INSTALL_SH, "--home", str(home), "--status")
            self.assertEqual(after.returncode, 0, msg=after.stderr)
            self.assertIn("rule : installed", after.stdout)
            self.assertIn("skill: installed", after.stdout)

    def test_uninstall_restores_exact_user_content(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            claude_rule = home / ".claude" / "CLAUDE.md"
            codex_rule = home / ".codex" / "AGENTS.md"
            agy_rule = home / ".gemini" / "config" / "GEMINI.md"

            originals = {
                claude_rule: "# Claude\nRule 1\n",
                codex_rule: "# Codex\nRule A\nRule B\n",
                agy_rule: "# AGY\nKeep concise.\n",
            }
            for path, content in originals.items():
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")

            res_in = run_script(INSTALL_SH, "--home", str(home), "--lang", "ko")
            self.assertEqual(res_in.returncode, 0, msg=res_in.stderr)

            res_out = run_script(UNINSTALL_SH, "--home", str(home))
            self.assertEqual(res_out.returncode, 0, msg=res_out.stderr)

            for path, orig in originals.items():
                self.assertEqual(path.read_text(encoding="utf-8"), orig)
                self.assertNotIn("<!-- spec-hint:start -->", path.read_text(encoding="utf-8"))

            for sdir in (
                home / ".claude" / "skills" / "spec-hint",
                home / ".codex" / "skills" / "spec-hint",
                home / ".gemini" / "skills" / "spec-hint",
            ):
                self.assertFalse(sdir.exists())

    def test_symlink_safety_on_uninstall(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            external_target = home / "external-skill-source"
            external_target.mkdir()
            sentinel = external_target / "KEEP_ME.txt"
            sentinel.write_text("do not delete", encoding="utf-8")

            gemini_skills = home / ".gemini" / "skills"
            gemini_skills.mkdir(parents=True)
            linked = gemini_skills / "spec-hint"
            linked.symlink_to(external_target)

            res_in = run_script(INSTALL_SH, "--home", str(home), "--agents", "agy", "--skill-only")
            self.assertEqual(res_in.returncode, 0, msg=res_in.stderr)
            self.assertIn("symlink", res_in.stdout)
            self.assertTrue(linked.is_symlink())

            res_out = run_script(UNINSTALL_SH, "--home", str(home), "--agents", "agy")
            self.assertEqual(res_out.returncode, 0, msg=res_out.stderr)
            self.assertFalse(linked.exists() or linked.is_symlink())
            self.assertTrue(sentinel.is_file())
            self.assertEqual(sentinel.read_text(encoding="utf-8"), "do not delete")

    def test_agy_fallback_gemini_md(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / ".gemini").mkdir()

            res_in = run_script(INSTALL_SH, "--home", str(home), "--agents", "agy", "--lang", "en")
            self.assertEqual(res_in.returncode, 0, msg=res_in.stderr)
            fallback_rule = home / ".gemini" / "GEMINI.md"
            self.assertTrue(fallback_rule.is_file())
            self.assertIn("<!-- spec-hint:start -->", fallback_rule.read_text(encoding="utf-8"))

            res_out = run_script(UNINSTALL_SH, "--home", str(home), "--agents", "agy")
            self.assertEqual(res_out.returncode, 0, msg=res_out.stderr)
            self.assertFalse(fallback_rule.exists())
            self.assertFalse((home / ".gemini" / "skills" / "spec-hint").exists())

    def test_claude_root_fallback(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / ".claude").mkdir()
            root_claude = home / "CLAUDE.md"
            orig = "# Root Claude Rules\nKeep clean.\n"
            root_claude.write_text(orig, encoding="utf-8")

            res_in = run_script(INSTALL_SH, "--home", str(home), "--agents", "claude", "--lang", "ko", "--rule-only")
            self.assertEqual(res_in.returncode, 0, msg=res_in.stderr)
            self.assertFalse((home / ".claude" / "CLAUDE.md").exists())
            text = root_claude.read_text(encoding="utf-8")
            self.assertTrue(text.startswith(orig))
            self.assertIn("Haiku 5.5 / Sonnet 5.5 / Opus 5.5", text)

            res_out = run_script(UNINSTALL_SH, "--home", str(home), "--agents", "claude", "--rule-only")
            self.assertEqual(res_out.returncode, 0, msg=res_out.stderr)
            self.assertEqual(root_claude.read_text(encoding="utf-8"), orig)

    def test_per_agent_native_model_specialization_en(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            res = run_script(INSTALL_SH, "--home", str(home), "--agents", "all", "--lang", "en", "--rule-only")
            self.assertEqual(res.returncode, 0, msg=res.stderr)

            claude_text = (home / ".claude" / "CLAUDE.md").read_text(encoding="utf-8")
            codex_text = (home / ".codex" / "AGENTS.md").read_text(encoding="utf-8")
            agy_text = (home / ".gemini" / "GEMINI.md").read_text(encoding="utf-8")

            self.assertIn("Haiku 5.5 / Sonnet 5.5 / Opus 5.5", claude_text)
            self.assertNotIn("Hydrogen", claude_text)
            self.assertNotIn("GPT-6", claude_text)

            self.assertIn("GPT-6 Luna / GPT-6.2 Sol / GPT-6.2 Astra", codex_text)
            self.assertNotIn("Haiku", codex_text)
            self.assertNotIn("Hydrogen", codex_text)

            self.assertIn("Hydrogen / Neon / Carbon", agy_text)
            self.assertNotIn("Sonnet", agy_text)
            self.assertNotIn("GPT-6", agy_text)


if __name__ == "__main__":
    unittest.main()

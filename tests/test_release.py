"""Regression tests for release retention. All files are tiny synthetic fixtures."""
import contextlib
import io
import json
import os
import sys
import tempfile
import time
import unittest
import uuid
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from zipfile import ZipFile

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))

import build_space as work
import publish
import release


class Sandbox(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="wb-unit-")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / "星铃 测试"
        self.root.mkdir()
        self.output = io.StringIO()
        redirect = contextlib.redirect_stdout(self.output)
        redirect.__enter__()
        self.addCleanup(redirect.__exit__, None, None, None)

    def path(self, name, data=b"mine"):
        result = self.root / name
        result.parent.mkdir(parents=True, exist_ok=True)
        result.write_bytes(data)
        return result

    def assert_clean(self):
        self.assertEqual(list((self.root / "tests/.runs").iterdir()), [])


class Cleanup(Sandbox):
    def abandoned(self, *, fresh=False):
        folder = work.directory(self.root, "tests", ".runs", "wb-" + uuid.uuid4().hex)
        marker = folder / work.MARKER
        marker.write_bytes(work.signature(folder))
        (folder / "game.exe").write_bytes(b"candidate")
        if not fresh:
            past = time.time() - 2 * work.DAY
            os.utime(marker, (past, past))
        return folder

    def test_reject_profile_outside_lease(self):
        with work.workspace(self.root) as folder:
            runner = release.Runner(self.root, folder, release.arguments(["check"]))
            with patch("release.subprocess.run") as invoke:
                with self.assertRaisesRegex(ValueError, "owned workspace"):
                    runner.command("no-profile", [], profile=self.root)
                invoke.assert_not_called()
        self.assert_clean()

    def test_long_runs_use_distinct_managed_logs_with_one_or_more_workers(self):
        expected = {"-".join(case) for case in work.LONG_CASES}
        self.assertEqual(len(expected), len(work.LONG_CASES))
        for jobs in ("1", "3"):
            with work.workspace(self.root) as folder:
                opts = release.arguments(["check", "--long", "--jobs", jobs])
                runner = release.Runner(self.root, folder, opts)

                def record(title, args):
                    self.assertIn(title, work.LOG_NAMES)
                    with (folder / ("godot-" + title + ".log")).open("x") as stream:
                        stream.write(title)

                with patch.object(runner, "command", side_effect=record) as calls:
                    runner.run_suites(work.LONG_CASES, long=True)
                    self.assertEqual({call.args[0] for call in calls.call_args_list}, expected)
            self.assert_clean()

    def test_preview_publishes_only_a_rechecked_unchanged_run(self):
        paths = ["data/balance.json", "systems/catalog.gd", "systems/combat.gd",
                 "systems/trial.gd", "tests/simulate.gd", "design/preview.csv"]
        for path in paths:
            self.path(path)
        target = self.root / paths[-1]
        for status in ("fail", "changed", "good"):
            with work.workspace(self.root) as folder:
                runner = release.Runner(self.root, folder, release.arguments(["preview", "--jobs", "2"]))
                report = folder / "preview.csv.tmp"

                def script(case, *flags):
                    if case == "database":
                        return
                    self.assertEqual(case, "simulate")
                    self.assertIn("--stage", flags)
                    if "--write" in flags:
                        report.write_bytes(b"updated")
                    elif status == "fail":
                        raise RuntimeError("different rows")
                    elif status == "changed":
                        (self.root / paths[0]).write_bytes(b"changed")
                    else:
                        self.assertIn("--check", flags)

                with patch.object(runner, "script", side_effect=script), patch.object(runner, "run_suites") as run:
                    if status == "good":
                        runner.preview()
                    else:
                        with self.assertRaises((ValueError, RuntimeError)):
                            runner.preview()
                    run.assert_called_once_with(work.SIM_CASES, long=True)
                self.assertEqual(target.read_bytes(), b"updated" if status == "good" else b"mine")
            self.assert_clean()

    def test_upgrade_fixture_reads_only_embedded_old_game(self):
        path = self.root / "v17.zip"
        with ZipFile(path, "w") as archive:
            archive.writestr("Windbell-v17.exe", b"old build")
            archive.writestr("extra/notes.txt", b"never extracted")
        original = path.read_bytes()
        with work.workspace(self.root) as folder:
            exe = release.previous_pack(path, folder)
            self.assertEqual(exe.read_bytes(), b"old build")
            self.assertFalse((folder / "extra").exists())
            self.assertEqual(release.previous_pack(exe, folder), exe)
            with self.assertRaises(FileExistsError):
                release.previous_pack(path, folder)
        self.assert_clean()
        self.assertEqual(path.read_bytes(), original)

    def test_upgrade_rejects_missing_old_game(self):
        for name in ("Windbell-v23.exe", "nested/Windbell-v22.exe", "nested/Windbell-v21.exe", "nested/Windbell-v20.exe", "nested/Windbell-v19.exe", "nested/Windbell-v18.exe", "nested/Windbell-v17.exe"):
            path = self.root / "v17.zip"
            with ZipFile(path, "w") as archive:
                archive.writestr(name, b"wrong build")
            with work.workspace(self.root) as folder, self.assertRaises(ValueError):
                release.previous_pack(path, folder)
            self.assert_clean()

    def test_upgrade_selects_only_one_build(self):
        path = self.root / "v18.zip"
        with ZipFile(path, "w") as archive:
            archive.writestr("Windbell-v18.exe", b"river")
        with work.workspace(self.root) as folder:
            self.assertEqual(release.previous_pack(path, folder).read_bytes(), b"river")
        with ZipFile(path, "a") as archive:
            archive.writestr("Windbell-v17.exe", b"rail")
        with work.workspace(self.root) as folder, self.assertRaises(ValueError):
            release.previous_pack(path, folder)
        self.assert_clean()

    def test_success_error_and_cancel(self):
        for failure in (None, RuntimeError, KeyboardInterrupt):
            with self.subTest(failure=failure):
                expected = self.assertRaises(failure) if failure else contextlib.nullcontext()
                with expected, work.workspace(self.root) as folder:
                    (folder / "bundle.zip").touch()
                    (folder / "saves/package-2-3.json.bak.tmp").touch()
                    old = folder / "saves/storage-12-7"
                    old.mkdir()
                    (old / "windbell14.json.slot1").touch()
                    if failure:
                        raise failure()
                self.assert_clean()

    def test_sweep_scope_and_preview(self):
        old, fresh, other = self.abandoned(), self.abandoned(fresh=True), self.abandoned()
        (other / work.MARKER).unlink()
        protected = [self.path(n) for n in (
            "tests/.runs/user.json", "tests/.runs/wb-invalid/game.exe", "Play/old.exe",
            "local-archive/qa-mine/backup.zip", "local-archive/versions/old.zip",
            "art-source/master.png", ".godot/imported/file", "Arena/save.json")]
        with patch.object(release, "ROOT", self.root):
            release.main(["clean", "--dry-run"])
            self.assertTrue(old.is_dir())
            self.assertIn("WOULD CLEAN", self.output.getvalue())
            release.main(["clean"])
        self.assertFalse(old.exists())
        for folder in (fresh, other):
            self.assertTrue((folder / "game.exe").exists())
        for item in protected:
            self.assertEqual(item.read_bytes(), b"mine")
        self.assertEqual(work.sweep(self.root), 0)

    def test_stale_lock_is_respected(self):
        old = self.abandoned()
        with (old / work.MARKER).open("r+b") as lease:
            work.lock(lease)
            self.assertEqual(work.sweep(self.root), 0)
            self.assertTrue((old / "game.exe").is_file())
        self.assertEqual(work.sweep(self.root), 1)
        self.assert_clean()

    def test_unknown_files_recovery_and_forged_marker(self):
        for name in ("original.exe", "notes.txt", "saves/manual.json", work.MARKER):
            folder = self.abandoned()
            path = self.path(folder / name)
            if name == work.MARKER:
                os.utime(path, (1_000_000_000, 1_000_000_000))
            self.assertEqual(work.sweep(self.root), 0)
            self.assertTrue((folder / "game.exe").is_file())
            self.assertEqual(path.read_bytes(), b"mine")

    def test_link_guard(self):
        folder = self.abandoned()
        original = self.path("private.log")
        os.link(original, folder / "godot.log")
        self.assertEqual(work.sweep(self.root), 0)
        self.assertEqual(original.read_bytes(), b"mine")
        self.assertTrue((folder / "godot.log").exists())
        info = SimpleNamespace(st_mode=folder.stat().st_mode, st_file_attributes=0x400)
        with patch.object(Path, "lstat", return_value=info), self.assertRaises(ValueError):
            work.plain(folder)
        with self.assertRaises(ValueError):
            work.directory(self.root, "..", "outside")

    def test_reports_roll_and_preserve_unrecognized_files(self):
        self.path("project.godot", b'config/version="1.7.0"\n')
        with patch.object(release, "ROOT", self.root):
            for n in range(2):
                with self.assertRaises(RuntimeError):
                    release.main(["check", "--godot", str(self.root / ("absent%d.exe" % n))])
        reports = self.root / "local-archive/reports"
        self.assertEqual([p.name for p in reports.iterdir()], ["check-failed.log"])
        self.assertIn("Godot not found", (reports / "check-failed.log").read_text(encoding="utf-8"))
        manual = self.path("local-archive/reports/check-passed.log")
        with work.workspace(self.root) as folder:
            runner = release.Runner(self.root, folder, release.arguments(["check"]))
            with self.assertRaises(ValueError):
                runner.save_report("")
        self.assertEqual(manual.read_bytes(), b"mine")
        self.assert_clean()


class Publishing(Sandbox):
    def setUp(self):
        super().setUp()
        for path in (*publish.GUIDES, "风铃湾V1.7试玩指南.md", "风铃湾V1.8试玩指南.md"):
            self.path("docs/" + path, path.encode("utf-8"))
        self.path("LICENSE")
        self.exe, self.archive = (self.root / "Play" / name for name in publish.names("1.7.0"))
        self.meta = self.root / "local-archive/reports/last-release.json"
        self.rollback = self.root / "local-archive/rollback"
        self.versions = self.root / "local-archive/versions"

    def build(self, data=b"game 1", version="1.7.0", external=None, tested=None):
        with publish.release_lock(self.root), work.workspace(self.root) as folder:
            binary = external or self.path(folder / "game.exe", data)
            notices = self.path(folder / "notices.txt", b"notices")
            runner = SimpleNamespace(root=self.root, folder=folder, version=version,
                                     tested_digest=tested or work.sha256(binary),
                                     say=print, opts=SimpleNamespace(package=external))
            publish.publish(runner, binary, notices)

    def snapshot(self):
        return {p: p.read_bytes() for p in (self.exe, self.archive, self.meta)}

    def test_long_build_refuses_mixed_source_versions(self):
        self.build()
        previous = self.snapshot()
        binary = self.path("candidate.exe", b"next")
        script = self.path("systems/league.gd", b"before")
        with work.workspace(self.root) as folder:
            runner = release.Runner(self.root, folder, SimpleNamespace(
                package=binary, skip_game_checks=False))
            runner.version = "1.7.0"
            with patch.object(runner, "checks", side_effect=lambda *a, **k: script.write_bytes(b"after!")), \
                    patch.object(runner, "command"), patch("release.publish") as finalize:
                with self.assertRaisesRegex(ValueError, "systems/league.gd"):
                    runner.bundle()
                finalize.assert_not_called()
        self.assertEqual(self.snapshot(), previous)
        self.assertEqual(binary.read_bytes(), b"next")

    def test_input_scope_ignores_generated_files_and_other_projects(self):
        self.path("data/balance.json")
        src = self.path("assets/spirits/test.png")
        first = release.source_fingerprints(self.root)
        for name in ("Play/candidate.exe", "tests/.runs/demo.json", "Arena/own.gd",
                     "local-archive/data.json", "systems/stub.gd.uid"):
            self.path(name)
        release.confirm_sources(self.root, first)
        self.path("design/league.csv")
        with self.assertRaisesRegex(ValueError, "design/league.csv"):
            release.confirm_sources(self.root, first)
        current = release.source_fingerprints(self.root)
        src.unlink()
        with self.assertRaisesRegex(ValueError, "assets/spirits/test.png"):
            release.confirm_sources(self.root, current)

    def test_repeat_adopts_identical_bundle_and_keeps_timestamp(self):
        self.build()
        with ZipFile(self.archive) as z:
            self.assertEqual(z.read(self.exe.name), b"game 1")
            self.assertEqual(len(z.namelist()), 7)
        self.meta.unlink()  # existing release created by the old workflow
        os.utime(self.exe, (1_000_000_000, 1_000_000_000))
        os.utime(self.archive, (1_000_000_000, 1_000_000_000))
        self.build(external=self.exe)
        self.build()
        self.assertEqual(self.output.getvalue().count("REUSE"), 2)
        self.assertEqual(self.exe.stat().st_mtime, 1_000_000_000)
        self.assertEqual(self.archive.stat().st_mtime, 1_000_000_000)
        self.assertFalse(self.rollback.exists())
        self.assert_clean()

    def test_rotate_just_one_rollback(self):
        self.build()
        manual = self.path("local-archive/rollback/manual.zip")
        for i in range(2, 5):
            before = self.archive.read_bytes()
            self.build(("game %d" % i).encode())
            keep = self.rollback / (publish.read_receipt(self.meta)["previous"] + ".zip")
            self.assertEqual(keep.read_bytes(), before)
            self.assertEqual(set(self.rollback.glob("*.zip")), {keep, manual})
        self.assert_clean()

    def test_upgrades_preserve_previous_versions_and_shared_exe(self):
        self.build()
        old = self.archive.read_bytes()
        self.build(b"patch", "1.7.1")
        self.assertEqual((self.versions / self.archive.name).read_bytes(), old)
        self.assertEqual(self.exe.read_bytes(), b"patch")
        self.assertFalse(self.archive.exists())
        self.build(b"new", "1.8.0")
        self.assertFalse(self.exe.exists())
        self.assertEqual(len(list(self.versions.glob("*.zip"))), 2)
        with ZipFile(self.versions / publish.names("1.7.1")[1]) as z:
            self.assertEqual(z.read(self.exe.name), b"patch")
        self.assertEqual((self.exe.parent / "Windbell-v18.exe").read_bytes(), b"new")
        with self.assertRaises(ValueError):
            self.build()
        self.assert_clean()

    def test_keep_edited_old_exe_and_manual_archives(self):
        self.build()
        self.exe.write_bytes(b"my version")
        self.build(b"new", "1.8.0")
        self.assertEqual(self.exe.read_bytes(), b"my version")
        self.assertTrue((self.versions / self.archive.name).is_file())

    def test_conflicting_archive_does_not_destroy_old_release(self):
        self.build()
        before = self.archive.read_bytes()
        existing = self.path(self.versions / self.archive.name)
        self.build(b"new", "1.8.0")
        self.assertEqual(existing.read_bytes(), b"mine")
        self.assertEqual(self.archive.read_bytes(), before)
        self.assertTrue(self.exe.is_file())

    def test_modified_inputs_metadata_and_archives_fail_closed(self):
        self.build()
        original = self.snapshot()
        for path, data in ((self.exe, b"custom"), (self.meta, b'{"other":123}')):
            path.write_bytes(data)
            with self.assertRaises(ValueError):
                self.build(b"new")
            self.assertEqual(path.read_bytes(), data)
            path.write_bytes(original[path])
        with ZipFile(self.archive, "a") as z:
            z.writestr("my notes.txt", "do not delete")
        before = self.snapshot()
        with self.assertRaises(ValueError):
            self.build(b"new")
        self.assertEqual(self.snapshot(), before)
        self.assert_clean()

    def test_package_argument_is_read_only_and_rechecked(self):
        external = self.path("exports/my game.exe", b"first")
        self.build(external=external)
        self.assertEqual(external.read_bytes(), b"first")
        before = self.archive.read_bytes()
        with self.assertRaises(ValueError):
            self.build(external=external, tested="0" * 64)
        self.assertEqual(self.archive.read_bytes(), before)
        self.assert_clean()

    def test_server_kit_contains_only_runtime_assets(self):
        self.path("docs/风铃湾V2.0试玩指南.md")
        for relative in [*publish.SERVER20, "server/local.cmd", "server/README.md"]:
            self.path(relative, relative.encode())
        for private in [".env", "Arena/profile.json", "server/test.key",
                        "server/season-1.jsonl", "systems/online/identity.gd"]:
            self.path(private, b"private")
        self.build(b"v20", "2.0.0")
        active = self.root / "Play" / publish.names("2.0.0")[1]
        with ZipFile(active) as kit:
            server = [s for s in kit.namelist() if s.startswith("windbell-server/")]
            self.assertEqual(len(server), len(set(publish.SERVER20)))
            for relative in publish.SERVER20:
                self.assertEqual(kit.read("windbell-server/" + relative), relative.encode())
            self.assertIn("本机开服.cmd", kit.namelist())
            self.assertFalse(any(kit.read(k) == b"private" for k in kit.namelist()))
        self.build(b"v20", "2.0.0")
        self.build(b"v20b", "2.0.1")
        self.assertTrue((self.versions / active.name).exists())
        self.assertFalse(active.exists())
        self.assert_clean()

    def test_clocktower_archives_v21_kit_without_touching_v20(self):
        for edition in ("2.0", "2.1", "2.2"):
            self.path(f"docs/风铃湾V{edition}试玩指南.md", edition.encode())
        for relative in [*publish.SERVER20, "server/local.cmd", "server/README.md"]:
            self.path(relative, relative.encode())
        for version in ("2.0.0", "2.1.0", "2.2.0"):
            self.build(version.encode(), version)
        for version in ("2.0.0", "2.1.0"):
            exe, archive = publish.names(version)
            with work.workspace(self.root) as folder:
                old = release.previous_pack(self.versions / archive, folder)
                self.assertEqual(old.read_bytes(), version.encode())
            self.assertFalse((self.root / "Play" / archive).exists())
            self.assertFalse((self.root / "Play" / exe).exists())
        self.assertEqual({p.name for p in (self.root / "Play").iterdir()}, {".gdignore", *publish.names("2.2.0")})
        self.assert_clean()

    def test_concurrent_publisher_cannot_start_an_export(self):
        with publish.release_lock(self.root), self.assertRaises(RuntimeError):
            self.build()
        self.assertFalse(self.exe.exists())
        self.assertFalse(self.archive.exists())
        self.build()
        self.assert_clean()

    def test_edited_rollback_is_never_pruned(self):
        self.build()
        self.build(b"other")
        original = next(self.rollback.glob("*.zip"))
        original.write_bytes(b"manual archive")
        self.build(b"latest")
        self.assertEqual(original.read_bytes(), b"manual archive")
        self.assert_clean()

    def test_damaged_staged_zip_cannot_replace_published_game(self):
        self.build()
        original = self.snapshot()
        write = ZipFile.write

        def incomplete(z, source, name):
            if name != "LICENSE.txt":
                write(z, source, name)

        with patch.object(ZipFile, "write", incomplete), self.assertRaises(ValueError):
            self.build(b"new game")
        self.assertEqual(self.snapshot(), original)
        self.assert_clean()

    def test_interrupted_replace_restores_both_files_and_receipt(self):
        self.build()
        original = self.snapshot()
        replace = Path.replace
        for target in (self.archive, self.exe, self.meta):
            def fail(path, dest):
                if dest == target:
                    raise PermissionError("locked by another process")
                return replace(path, dest)

            with self.subTest(target=target), patch.object(Path, "replace", fail):
                with self.assertRaises(PermissionError):
                    self.build(b"next")
                self.assertEqual(self.snapshot(), original)
                self.assertEqual(list(self.rollback.glob("*")), [])
                self.assert_clean()


if __name__ == "__main__":
    outcome = unittest.main(exit=False).result
    if not outcome.wasSuccessful():
        sys.exit(1)
    print("PASS RELEASE", outcome.testsRun, "cleanup and publication tests")

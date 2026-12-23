"""Run from the repository root:  python3 -m unittest discover -s tests/installer -v
(needs bash and git; the Windows installer is run too when PowerShell 7, pwsh, is installed)"""
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
BASH = os.path.join(ROOT, "installer", "install-linux-macos.sh")
PWSH = os.path.join(ROOT, "installer", "install-windows.ps1")
INTL = os.path.join(ROOT, "installer", "intl")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def language(code):
    return json.loads(read(os.path.join(INTL, code + ".json")))


class TextTests(unittest.TestCase):
    def test_every_language_has_every_text(self):
        used = set(re.findall(r'\bt "([^"]+)"', read(BASH))) | set(re.findall(r"\bT '([^']+)'", read(PWSH)))
        menu = {f for f in os.listdir(os.path.join(ROOT, "scripts", "esh", "intl")) if f != "en-gb.json"}
        self.assertEqual(set(os.listdir(INTL)), menu)
        for name in sorted(menu):
            with self.subTest(name):
                texts = language(name[:-5])
                self.assertEqual(set(texts), used)
                for english, text in texts.items():
                    self.assertTrue(text.strip())
                    self.assertEqual(re.findall("%.?", text), re.findall("%.?", english), text)
                    self.assertNotRegex(english + text, r'["\\]')      # (the shell script does not unescape)


class InstallTests:
    """The same steps for both installers, from a local git repository."""

    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.dir, ignore_errors=True)
        self.repo = os.path.join(self.dir, "repo")
        self.home = os.path.join(self.dir, "home")
        self.mpv = os.path.join(self.home, "mpv config")
        self.conf = os.path.join(self.mpv, "script-opts", "esh.conf")
        os.makedirs(self.home)
        for folder in ("scripts", "script-opts"):
            shutil.copytree(os.path.join(ROOT, folder), os.path.join(self.repo, folder))
        self.git("init", "-q")
        self.commit()
        self.git("tag", "v1.0.9")

    def git(self, *args):
        subprocess.run(["git", "-C", self.repo, "-c", "user.name=t", "-c", "user.email=t@example.com",
                        "-c", "commit.gpgsign=false", *args], check=True)

    def commit(self):
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "t")

    def run_installer(self, *args, lang="en_US.UTF-8"):
        env = {"HOME": self.home, "PATH": os.environ["PATH"], "LANG": lang, "ESH_REPO": self.repo, "TERM": "dumb",
               "LOCALAPPDATA": self.home, "POWERSHELL_TELEMETRY_OPTOUT": "1"}
        p = subprocess.run(self.command(*args), env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, encoding="utf-8", timeout=120, start_new_session=True)
        return p.returncode, p.stdout

    def test_install_check_and_update(self):
        self.assertEqual(self.run_installer("check", "path")[0], 2)
        code, out = self.run_installer("yes", "path")
        self.assertEqual(code, 0, out)
        self.assertIn("installed.", out)
        self.assertTrue(os.path.isfile(os.path.join(self.mpv, "scripts", "esh", ".esh-version")))
        self.assertEqual(read(self.conf), read(os.path.join(ROOT, "script-opts", "esh.conf")))
        self.assertEqual(self.run_installer("check", "path")[0], 0)

        # the person's file: a value of their own, one setting missing, no line end at the end
        mine = re.sub(r"(?m)^key_copy=.*\n", "", read(self.conf)).replace("target_lang=\n", "target_lang=de\n").rstrip("\n")
        with open(self.conf, "w", encoding="utf-8") as f:
            f.write(mine)
        with open(os.path.join(self.repo, "scripts", "esh", "new.txt"), "w") as f:
            f.write("x")
        self.commit()
        self.assertEqual(self.run_installer("check", "path")[0], 0)      # (not released yet: no update)
        self.git("tag", "v1.0.10")
        self.assertEqual(self.run_installer("check", "path")[0], 10)
        code, out = self.run_installer("yes", "path")
        self.assertEqual(code, 0, out)
        self.assertTrue(os.path.isfile(os.path.join(self.mpv, "scripts", "esh", "new.txt")))
        merged = read(self.conf)
        self.assertTrue(merged.startswith(mine + "\n"))
        self.assertEqual(re.findall(r"(?m)^key_copy=.*$", merged), ["key_copy=Ctrl+Alt+c"])
        backups = [f for f in os.listdir(os.path.dirname(self.conf)) if ".bak." in f]
        self.assertEqual(len(backups), 1)
        self.assertEqual([f for f in os.listdir(self.mpv) if f.startswith(".esh-")], [])

    def test_language(self):
        title = "ESH installer"
        for lang, code in (("de_DE.UTF-8", "de"), ("pt_PT.UTF-8", "pt-pt"), ("pt_BR.UTF-8", "pt"),
                           ("zh_TW.UTF-8", "zh-tw"), ("zh_CN.UTF-8", "zh"), ("ru_RU.UTF-8", "ru")):
            with self.subTest(lang):
                code_, out = self.run_installer("yes", "path", lang=lang)
                self.assertEqual(code_, 0, out)
                self.assertIn(language(code)[title], out)
        for lang in ("C", "en_GB.UTF-8", "xx_XX.UTF-8"):
            self.assertIn(title, self.run_installer("yes", "path", lang=lang)[1])
        self.assertIn(language("ja")[title], self.run_installer("yes", "path", "ja")[1])


@unittest.skipUnless(shutil.which("bash") and shutil.which("git"), "bash or git not installed")
class BashTests(InstallTests, unittest.TestCase):
    def command(self, *args):
        options = {"check": ["--check"], "yes": ["--yes"], "path": ["--path", self.mpv], "ja": ["--lang", "ja"]}
        return ["bash", BASH] + [x for a in args for x in options[a]]


@unittest.skipUnless(shutil.which("pwsh") and shutil.which("git"), "PowerShell 7 or git not installed")
class PowerShellTests(InstallTests, unittest.TestCase):
    def command(self, *args):
        options = {"check": ["-Check"], "yes": ["-Yes"], "path": ["-Path", self.mpv], "ja": ["-Lang", "ja"]}
        return ["pwsh", "-NoProfile", "-NonInteractive", "-File", PWSH] + [x for a in args for x in options[a]]


if __name__ == "__main__":
    unittest.main()

"""Run from the repository root:  python3 -m unittest discover -s tests/subtitle_browser -v
(no mpv or display needed; the MKV test needs ffmpeg)"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "scripts", "esh", "subtitle_browser"))

from sbrowser import mkv, subs  # noqa: E402


class SubsTests(unittest.TestCase):
    def test_srt_markup_and_multiline(self):
        t = ("1\n00:00:01,000 --> 00:00:02,500\n<i>Hello</i> &amp; {\\an8}bye\nsecond line\n\n"
             "2\n00:01:00.000 --> 00:01:01.000\nNext\n")
        l = subs.parse_srt_like(t)
        self.assertEqual([x.text for x in l], ["Hello & bye\nsecond line", "Next"])
        self.assertAlmostEqual(l[0].end, 2.5)
        self.assertAlmostEqual(l[1].start, 60.0)

    def test_vtt_hours_optional(self):
        l = subs.parse_srt_like("WEBVTT\n\n00:01.000 --> 00:02.000\nHi\n\n01:00:00.000 --> 01:00:01.000\nLate\n")
        self.assertEqual([round(x.start) for x in l], [1, 3600])

    def test_ass_tags_drawings_and_commas(self):
        t = ("[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
             "Dialogue: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,{\\b1}Hi, there\\Nworld\n"
             "Dialogue: 0,0:00:03.00,0:00:04.00,Default,,0,0,0,,{\\p1}m 0 0 l 10 10{\\p0}\n"
             "Comment: 0,0:00:05.00,0:00:06.00,Default,,0,0,0,,ignored\n")
        l = subs.parse_ass(t)
        self.assertEqual(len(l), 1)
        self.assertEqual(l[0].text, "Hi, there\nworld")

    def test_duplicates_are_merged(self):
        l = subs.finish([subs.SubLine(1, 2, "A"), subs.SubLine(2, 3, "A"), subs.SubLine(5, 6, "B")])
        self.assertEqual([(x.text, x.start, x.end) for x in l], [("A", 1, 3), ("B", 5, 6)])

    def test_decode_fallbacks(self):
        self.assertEqual(subs.decode("héllo".encode("utf-8-sig")), "héllo")
        self.assertEqual(subs.decode("привет".encode("cp1251"), "cp1251"), "привет")
        self.assertEqual(subs.decode("hi".encode("utf-16")), "hi")


class IntlTests(unittest.TestCase):
    """The texts ESH's menu language gives the window."""

    def test_intl(self):
        from sbrowser import intl
        intl.load("ru")
        self.assertEqual(intl.tr("Follow"), "Следить")
        self.assertEqual(intl.tr("not translated"), "not translated")
        intl.load("en")
        self.assertEqual(intl.tr("Follow"), "Follow")
        self.assertEqual(intl.texts(), {})


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg not installed")
class MkvTests(unittest.TestCase):
    def test_matches_srt(self):
        with tempfile.TemporaryDirectory() as d:
            srt = os.path.join(d, "a.srt")
            with open(srt, "w", encoding="utf-8") as f:
                for i in range(30):
                    f.write("%d\n00:00:%02d,500 --> 00:00:%02d,900\nLine %d\n\n" % (i + 1, i, i, i))
            out = os.path.join(d, "a.mkv")
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "testsrc=d=35:s=64x64:r=5",
                            "-i", srt, "-map", "0:v", "-map", "1", "-c:v", "mpeg4", "-c:s", "srt", out], check=True)
            self.assertTrue(mkv.is_matroska(out))
            tracks = mkv.MkvReader.read_subtitles(out)
            ref = subs.parse_file(srt)
            self.assertEqual(len(tracks), 1)
            self.assertEqual([x.text for x in tracks[0].lines], [x.text for x in ref])
            for a, b in zip(tracks[0].lines, ref):
                self.assertAlmostEqual(a.start, b.start, places=2)
                self.assertAlmostEqual(a.end, b.end, places=2)


if __name__ == "__main__":
    unittest.main()

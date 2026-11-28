"""Checagens que não precisam de uma sessão gráfica."""
import json, pathlib, re, subprocess, unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
UI = ROOT / "package/contents/ui"
ID = "io.github.diolinux.superstats"


def page_sections():
    sections, current = {}, None
    for line in (ROOT / "page/SuperStats.page").read_text().splitlines():
        if line.startswith("["):
            current = sections.setdefault(line, {})
        elif "=" in line:
            key, value = line.split("=", 1)
            current[key] = value
    return sections


def config_views():
    return set(re.findall(r'\{ key: "(\w+)"', (UI / "Config.qml").read_text()))


class Package(unittest.TestCase):
    def test_metadata(self):
        data = json.loads((ROOT / "package/metadata.json").read_text())
        self.assertEqual(data["KPackageStructure"], "KSysguard/SensorFace")
        self.assertEqual(data["KPlugin"]["Id"], ID)
        self.assertRegex(data["KPlugin"]["Version"], r"^\d+\.\d+\.\d+$")

    def test_page_matches_package(self):
        sections = page_sections()
        used = {v["face"] for k, v in sections.items() if "[section-" in k and v.get("face")}
        self.assertTrue(used)
        for face in used:
            self.assertEqual(sections[f"[{face}][Appearance]"]["chartFace"], ID)
            view = sections[f"[{face}][{ID}][General]"]["view"]
            self.assertIn(view, config_views())

    def test_page_sensor_expressions(self):
        for name, values in page_sections().items():
            if name.endswith("[Sensors]"):
                # O KConfig e o JSON escapam a barra invertida, um de cada vez.
                ids = json.loads(values["highPrioritySensorIds"].replace("\\\\", "\\"))
                for expression in ids:
                    re.compile(expression)

    def test_qml_lint(self):
        result = subprocess.run(
            ["/usr/lib/qt6/bin/qmllint", "--json", "-", *map(str, UI.glob("*.qml"))],
            capture_output=True, text=True)
        errors = [f'{f["filename"]}:{w.get("line")} {w["message"]}'
                  for f in json.loads(result.stdout)["files"] for w in f["warnings"]
                  if w["id"] == "syntax" or w["type"] == "critical"]
        self.assertEqual(errors, [])


if __name__ == "__main__":
    unittest.main()

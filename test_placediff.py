import unittest
from io import StringIO
from placediff import scripts, compare


class Tests(unittest.TestCase):
    def test_duplicate_names(self):
        item = """<Item class="Script"><Properties><string name="Name">A/B</string>
        <ProtectedString name="Source"><![CDATA[x < 3]]></ProtectedString></Properties></Item>"""
        data = scripts(StringIO("<roblox>" + item * 2 + "</roblox>"))
        self.assertEqual(data["A%2FB@Script#2"], "x < 3")
        self.assertEqual(len(data), 2)

    def test_summary(self):
        self.assertEqual(list(compare({"a":"", "b":"1"}, {"b":"2","c":""}, True)),
                         ["D a", "M b", "A c"])

    def test_diff(self):
        self.assertIn("+new", list(compare({"a":"old"}, {"a":"new"})))

    def test_same(self):
        self.assertEqual(list(compare({"a":"1"}, {"a":"1"})), [])

    def test_missing_source(self):
        with self.assertRaises(ValueError):
            scripts(StringIO('<roblox><Item class="LocalScript"/></roblox>'))

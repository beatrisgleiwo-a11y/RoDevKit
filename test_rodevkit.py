import unittest
from pathlib import Path
from rodevkit import scan, docs, load

EX = Path(__file__).parent / "examples"


class ReviewTests(unittest.TestCase):
    def test_examples(self):
        data = load(EX)
        self.assertEqual(len(data), 3)
        self.assertEqual([(n, r) for n, r, _ in scan(data["Review.luau"])],
                         [(2, "D01"), (6, "P01"), (7, "P02")])

    def test_ignore(self):
        self.assertFalse(list(scan("""-- wait()
--[=[ wait()
:GetDescendants() ]=]
print("wait()", [[wait()]])
task.wait()
if x == y then end""")))

    def test_condition(self):
        self.assertEqual(next(scan("if x = y then"))[1], "R01")

    def test_docs(self):
        output = "\n".join(docs(load(EX / "Review.luau")))
        self.assertIn("Review.count(root: Instance)", output)
        self.assertIn("Count objects", output)

    def test_unused_function(self):
        self.assertEqual(next(scan("local function old() end"))[1], "D01")

    def test_missing(self):
        with self.assertRaises(ValueError):
            load(EX / "missing.luau")

    def test_new_rules(self):
        for source, expected in [
            ("if not player.Ready == true then", "R02"),
            ("if not done ~= false then", "R02"),
            ("while true do end -- empty", "R03"),
            ("delay(1, callback)", "P03"),
            ("spawn(callback)", "P03"),
        ]:
            with self.subTest(source=source):
                self.assertEqual([r for _, r, _ in scan(source)], [expected])

    def test_no_false_alarms(self):
        for source in ["if not (x == y) then", "while true do break end",
                       "task.spawn(f)", "obj:delay(2)", "task.delay(1, f)",
                       "-- spawn(f)", 'print("while true do end")']:
            with self.subTest(source=source):
                self.assertEqual(list(scan(source)), [])

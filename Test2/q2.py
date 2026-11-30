with open("Test2/q2.py", encoding="utf-8"):
    def unique_sorted(items):
        return sorted(set(items))

print(unique_sorted([3, 1, 3, 2, 1]))
print(unique_sorted(["b", "a", "b"]))
print(unique_sorted([]))
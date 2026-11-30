with open("Test2/q1.py", encoding="utf-8"):
    def double_all(numbers):
        return [n * 2 for n in numbers]

print(double_all([1, 2, 3]))
print(double_all([-5, 0, 10]))
print(double_all([]))
import csv
with open("Test2/q8.py", encoding="utf-8"):
    def department_counts(path):
        counts = {}
        with open(path, encoding="utf-8", newline="") as f:
            for row in csv.DictReader(f):
                d = row["department"]
                counts[d] = counts.get(d, 0) + 1
        return counts

print(department_counts("Test2/staff.csv"))
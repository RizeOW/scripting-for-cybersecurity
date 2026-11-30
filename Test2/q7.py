with open("Test2/q7.py", encoding="utf-8"):
    def read_blocklist(path):
        ips = set()
        with open(path, encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#"):
                    ips.add(line)
        return ips

print(read_blocklist("Test2/blocklist.txt"))
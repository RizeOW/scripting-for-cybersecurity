with open("Test2/q5.py", encoding="utf-8"):
    def count_words(text):
        counts = {}
        for w in text.lower().split():
         counts[w] = counts.get(w, 0) + 1
        return counts

print(count_words("The cat and the hat"))
print(count_words(""))

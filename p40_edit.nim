import std/strutils
import std/tables

var proteins: seq[string]

for line in "rosalind_edit.txt".readFile.splitLines:
    if line.startsWith('>'):
        proteins.add("")
        continue
    proteins[^1].add line.strip

# https://en.wikipedia.org/wiki/Edit_distance
var cache = initTable[(string, string), int]()

proc dE(s, t: string): int =
    if s == t:
        return 0
    elif t.len == 0:
        return s.len
    elif s.len == 0:
        return t.len
    
    if cache.hasKey((s, t)):
        return cache[(s, t)]
    
    if s[^1] == t[^1]:
        result = dE(s[0 ..< ^1], t[0 ..< ^1])
    else:
        var d1 = dE(s[0 ..< ^1], t)
        var d2 = dE(s          , t[0 ..< ^1])
        var d3 = dE(s[0 ..< ^1], t[0 ..< ^1])
        result = min(min(d1, d2), d3) + 1
    cache[(s, t)] = result

echo dE(proteins[0], proteins[1])
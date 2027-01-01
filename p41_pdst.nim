import std/strutils

var dnas: seq[string]

for line in "rosalind_pdst.txt".readFile.splitLines:
    if line.startsWith('>'):
        dnas.add("")
        continue
    dnas[^1].add line.strip

proc p_dist(s1, s2: string): float =
    result = 0.0
    for i in 0..<s1.len:
        if s1[i] != s2[i]:
            result += 1.0;
    result /= s1.len.toFloat

var matrix: seq[seq[float]]
for _ in 0..<dnas.len:
    matrix.add(newSeq[float](dnas.len))

for i in 0..<dnas.len:
    for j in 0..<dnas.len:
        if j < i:
            matrix[i][j] = matrix[j][i]
        elif j == i:
            matrix[i][j] = 0.0
        else:
            matrix[i][j] = p_dist(dnas[i], dnas[j])

var toWrite = ""
for row in matrix:
    for col in row:
        toWrite &= col.formatFloat(format = ffDecimal, precision=5)
        toWrite &= " "
    toWrite &= "\n"
"rosalind_pdst_out.txt".writeFile toWrite
import std/strutils
import std/tables

type Node = ref object
    label: string
    parent: Node
    child: seq[Node]

proc getDepth(node: Node): int =
    result = 0
    var n = node
    while n != nil:
        result.inc
        n = n.parent

proc newickGetEndOfPart(mainString: string): int =
    assert mainString.count('(') == mainString.count(')')
    
    var nestLevel = 0
    for i in 0..<mainString.len:
        var c = mainString[i]
        if c == '(':
            nestLevel.inc
        elif c == ')':
            nestLevel.dec
        elif c == ',' and nestLevel == 0:
            return i
    return -1

proc parseNewick(newickStr: string, labelMap: TableRef[string, Node], parent: Node): Node =
    var rparenIndex = newickStr.rfind(')')
    if rparenIndex == -1:
        result = Node(label: newickStr, parent: parent, child: @[])
        if newickStr.len > 0:
            labelMap[newickStr] = result
        return
    var label = newickStr[(rparenIndex+1) .. ^1]
    
    result = Node(label: label, parent: parent, child: @[])
    if label.len > 0:
        assert label notin labelMap
        labelMap[label] = result
    
    var remaining = newickStr[1 ..< rparenIndex]
    var parts: seq[string] = @[]
    while true:
        var endIndx = newickGetEndOfPart(remaining)
        if endIndx == -1:
            break
        parts.add remaining[0 ..< endIndx].strip
        remaining = remaining[(endIndx + 1) .. ^1]
    if remaining.len > 0:
        parts.add(remaining.strip)
    
    for part in parts:
        if ')' in part:
            result.child.add parseNewick(part, labelMap, result)
        else:
            var leaf = Node(label: part, parent: result, child: @[])
            result.child.add leaf
            if part.len > 0:
                labelMap[part] = leaf

proc findDistance(root: Node, labelMap: TableRef[string, Node], label1: string, label2: string): int =
    var n1 = labelMap[label1]
    var n2 = labelMap[label2]

    if n1.parent == n2 or n2.parent == n1:
        return 1
    
    var depth1 = n1.getDepth
    var depth2 = n2.getDepth

    if depth2 < depth1:
        swap(n1, n2)
        swap(depth1, depth2)

    if depth2 != depth1:
        for _ in 0..<(depth2-depth1):
            n2 = n2.parent
    
    var lcaDepth = depth1
    while n1 != n2:
        lcaDepth.dec
        n1 = n1.parent
        n2 = n2.parent
    return depth1 + depth2 - 2 * lcaDepth

var labelMap = newTable[string, Node]()
var root = parseNewick("((a, b)c, d)I", labelMap, nil)

for oline in "rosalind_nwck.txt".readFile.splitLines():
    var line = oline.strip
    if line.len == 0:
        continue
    if line.endsWith(';'):
        labelMap = newTable[string, Node]()
        root = parseNewick(line[0 ..< ^1], labelMap, nil)
    else:
        var pair = line.splitWhitespace
        var dist = findDistance(root, labelMap, pair[0], pair[1])
        stdout.write $dist & " "
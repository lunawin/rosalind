import std/strutils
import std/tables

type Node = ref object
    label: string
    parent: Node
    child: seq[Node]
    weight: int # to parent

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
        var pair = newickStr.strip.split(':')
        var name = pair[0]
        var weight = 1
        if pair.len > 1:
            weight = pair[1].strip.parseInt
        result = Node(label: name, parent: parent, child: @[], weight: weight)
        if newickStr.len > 0:
            labelMap[newickStr] = result
        return
    var label = newickStr[(rparenIndex+1) .. ^1]
    var pair = label.split(':')
    var weight = 1
    label = pair[0]
    if pair.len > 1:
        weight = pair[1].strip.parseInt
    
    result = Node(label: label, parent: parent, child: @[], weight: weight)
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
            var name = part
            var weight = 1
            if ':' in part:
                var pair = part.split(':')
                name = pair[0].strip
                weight = pair[1].strip.parseInt
            var leaf = Node(label: name, parent: result, child: @[], weight: weight)
            result.child.add leaf
            if name.len > 0:
                labelMap[name] = leaf

proc findDistance(root: Node, labelMap: TableRef[string, Node], label1: string, label2: string): int =
    var n1 = labelMap[label1]
    var n2 = labelMap[label2]

    if n1.parent == n2:
        return n1.weight
    elif n2.parent == n1:
        return n2.weight
    
    var depth1 = n1.getDepth
    var depth2 = n2.getDepth

    if depth2 < depth1:
        swap(n1, n2)
        swap(depth1, depth2)

    var totalWeight = 0

    if depth2 != depth1:
        for _ in 0..<(depth2-depth1):
            totalWeight += n2.weight
            n2 = n2.parent

    while n1 != n2:
        totalWeight += n1.weight + n2.weight
        n1 = n1.parent
        n2 = n2.parent
    return totalWeight

var labelMap = newTable[string, Node]()
var root = parseNewick("((a:3, b:3)c, d:6)I", labelMap, nil)

for oline in "rosalind_nkew.txt".readFile.splitLines():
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
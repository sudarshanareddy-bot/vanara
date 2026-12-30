"""The gate of the scales without its middle dome (it fell long ago): balance_gate.glb -> balance_gate_worn.glb. One can stand
between the two that are left (Four Months of Rain, the talk with Indra).  python3 tools/worn_gate.py"""
import json
import struct

D = "slice/assets/build/"
b = open(D + "balance_gate.glb", "rb").read()
n = struct.unpack("<I", b[12:16])[0]
j = json.loads(b[20:20 + n])
data = bytearray(b[28 + n:])
view, acc = j["bufferViews"], j["accessors"]
pos = struct.iter_unpack("<3f", bytes(data[view[0]["byteOffset"]:view[0]["byteOffset"] + acc[0]["count"] * 12]))
pos = list(pos)
at, many = view[4]["byteOffset"], acc[4]["count"]
ix = struct.unpack("<%dH" % many, data[at:at + many * 2])
left = []
for i in range(0, many, 3):
    tri = ix[i:i + 3]
    if not all(abs(pos[v][0]) < 1.15 and pos[v][1] > 6.99 for v in tri) or all(pos[v][1] < 7.05 for v in tri):
        left += tri
data[at:at + len(left) * 2] = struct.pack("<%dH" % len(left), *left)
acc[4]["count"] = len(left)
view[4]["byteLength"] = len(left) * 2
j["meshes"][0]["name"] = j["nodes"][0]["name"] = "balance_gate_worn"
head = json.dumps(j, separators=(",", ":")).encode()
head += b" " * (-len(head) % 4)
out = struct.pack("<II", len(head), 0x4E4F534A) + head + struct.pack("<II", len(data), 0x004E4942) + bytes(data)
open(D + "balance_gate_worn.glb", "wb").write(struct.pack("<III", 0x46546C67, 2, 12 + len(out)) + out)
blocks = [k for k in json.load(open(D + "balance_gate.blocks.json")) if not (k[0] == 0 and k[4] == 7.0)]
json.dump(blocks, open(D + "balance_gate_worn.blocks.json", "w"))
print("triangles %d of %d, blocks %d" % (len(left) // 3, many // 3, len(blocks)))

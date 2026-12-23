---
name: exploded-render
description: Render exploded views of CadQuery/STL parts with a KiCad PCB (GLB) in headless Blender. Use for a quick visual check of an enclosure assembly.
---

# Exploded render

```python
from hwkit import lab, render

render.exploded(
    lab.load(),
    "out",
    "render-exploded",
    parts=[
        {"stl": "out/assembly-base.stl", "rgba": [0.1, 0.11, 0.12, 1], "z": 0},
        {"stl": "out/assembly-lid.stl", "rgba": [0.1, 0.11, 0.12, 1], "z": 52},
    ],
    glb={"path": "out/pcb-assembly.glb", "matrix": render.kicad_glb_matrix(pcb_w, pcb_t, z=22)},
)
```

- Pass parts in the assembled case frame; `z` is the vertical explode offset in mm.
- Writes one PNG per view plus a combined `<name>.png` contact sheet.
- Always inspect the rendered image before reporting it, and check connector positions against the PCB to catch mirrored frames.
- Implementation notes: Blender Freestyle requires a lineset with an assigned linestyle in background mode, and KiCad GLBs are in metres in the STEP frame (`render.kicad_glb_matrix` converts them).

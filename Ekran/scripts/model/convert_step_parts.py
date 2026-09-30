#!/usr/bin/env python3
"""Inspect a STEP assembly and export every solid-bearing object as STL.

Run with FreeCADCmd, not system Python:
  FreeCADCmd convert_step_parts.py input.STEP output_dir
"""

import os
import re
import sys

import FreeCAD as App
import Mesh
import MeshPart
import Part


def safe_name(value):
    value = re.sub(r"[^A-Za-z0-9_.-]+", "_", value.strip())
    return value.strip("_") or "part"


input_value = os.environ.get("STEP_INPUT", "")
output_value = os.environ.get("STEP_OUTPUT", "")
if input_value and output_value:
    input_path = os.path.abspath(input_value)
    output_dir = os.path.abspath(output_value)
elif len(sys.argv) == 3:
    input_path = os.path.abspath(sys.argv[1])
    output_dir = os.path.abspath(sys.argv[2])
else:
    raise SystemExit("usage: FreeCADCmd convert_step_parts.py input.STEP output_dir")
os.makedirs(output_dir, exist_ok=True)

document = App.newDocument("step_import")
imported_shape = Part.read(input_path)
if imported_shape.isNull():
    raise RuntimeError("STEP file produced an empty shape")
for solid_index, solid in enumerate(imported_shape.Solids):
    feature = document.addObject("PartDesign::Feature", f"solid_{solid_index:02d}")
    feature.Label = f"solid_{solid_index:02d}"
    feature.Shape = solid
document.recompute()

exported = 0
for index, obj in enumerate(document.Objects):
    shape = getattr(obj, "Shape", None)
    if shape is None or shape.isNull() or len(shape.Solids) == 0:
        continue
    box = shape.BoundBox
    name = f"{index:02d}_{safe_name(obj.Label)}"
    out_path = os.path.join(output_dir, name + ".stl")
    # Generate a display mesh explicitly. CAD defaults are unnecessarily dense
    # for the pendant GPU; these tolerances retain the body silhouette and the
    # motor/cover details while keeping interaction responsive.
    display_mesh = MeshPart.meshFromShape(
        Shape=shape,
        LinearDeflection=0.8,
        AngularDeflection=0.35,
        Relative=False,
    )
    display_mesh.write(out_path)
    print(
        f"{name}|solids={len(shape.Solids)}|"
        f"size_mm={box.XLength:.3f},{box.YLength:.3f},{box.ZLength:.3f}|"
        f"center_mm={box.Center.x:.3f},{box.Center.y:.3f},{box.Center.z:.3f}|"
        f"file={os.path.basename(out_path)}"
    )
    exported += 1

print(f"EXPORTED={exported}")
App.closeDocument(document.Name)

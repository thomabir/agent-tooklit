"""Bambu Studio 3MF project generation, preset flattening, CLI slicing, and G-code verification."""

# Per-object overrides for inlaid labels: classic walls leave gaps in non-multiple stroke widths,
# and elephant-foot compensation shrinks label and body contours separately on layer 1, opening a seam.
INLAY_OBJECT_SETTINGS = {"wall_generator": "arachne", "elefant_foot_compensation": "0"}

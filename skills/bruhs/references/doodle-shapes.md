### Step 3: Build tldraw shapes

If the MCP exposes a shape-format reference tool, call it first and follow that schema. Otherwise, default schema:

```javascript
const shapes = [];

for (const [moduleId, module] of modules) {
  shapes.push({
    type: "frame",
    id: `frame:${moduleId}`,
    x: module.x, y: module.y, w: module.w, h: module.h,
    props: { name: module.name },
  });

  for (const file of module.files) {
    shapes.push({
      type: "geo",
      id: `geo:${file.path}`,
      parentId: `frame:${moduleId}`,
      x: file.x, y: file.y, w: 180, h: 60,
      props: {
        geo: "rectangle",
        text: file.basename,
        color: nodeColor(file),  // green/yellow/red/grey/blue
        fill: file.changed || file.focus ? "solid" : "none",
        size: file.focus ? "l" : "m",
      },
    });
  }
}

for (const edge of edges) {
  shapes.push({
    type: "arrow",
    id: `arrow:${edge.from}->${edge.to}`,
    props: {
      color: edgeColor(edge),
      dash:  edge.kind === "removed" ? "dashed" : "solid",
      size:  edge.weight > 5 ? "l" : "m",
      start: { type: "binding", boundShapeId: `geo:${edge.from}` },
      end:   { type: "binding", boundShapeId: `geo:${edge.to}` },
    },
  });
}
```

Layout strategy:
- **`pr`/`compare`/`map`:** layered top-to-bottom by inferred layer; force-directed within layer
- **`module`:** outer frame for the module, files in a grid inside, external imports off to the right
- **`deps`/`dependents`:** focus node centered, depth = radial distance
- **`freeform`:** the agent composes layout

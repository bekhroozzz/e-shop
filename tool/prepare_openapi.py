"""Make docs/api/openapi.json parseable without inventing response fields.

Writes build/openapi.web.json. The source file stays unchanged.
"""

import json
from pathlib import Path

source = Path("docs/api/openapi.json")
target = Path("build/openapi.web.json")
doc = json.loads(source.read_text(encoding="utf-8"))
notes = []

replacements = {
    "int": ("integer", {}),
    "int|null": ("integer", {"nullable": True}),
    "array<string>|null": (
        "array",
        {"items": {"type": "string"}, "nullable": True},
    ),
    "array<string, mixed>|null": (
        "object",
        {"additionalProperties": True, "nullable": True},
    ),
    "array<string, string>|null": (
        "object",
        {"additionalProperties": {"type": "string"}, "nullable": True},
    ),
    # The only example is an object: {"name", "hex"}.
    "array|null": ("object", {"nullable": True}),
}


def repair(node):
    if isinstance(node, dict):
        schemaish = {
            "type",
            "properties",
            "items",
            "oneOf",
            "allOf",
            "anyOf",
            "$ref",
            "additionalProperties",
            "enum",
            "format",
            "nullable",
        }
        if "default" in node and schemaish.intersection(node):
            del node["default"]
            notes.append("default")
        kind = node.get("type")
        if isinstance(kind, str) and kind in replacements:
            new_type, extra = replacements[kind]
            node["type"] = new_type
            node.update(extra)
            notes.append(kind)
        if node.get("type") == "array" and "items" not in node:
            node["items"] = {}
            notes.append("array without items")
        for value in node.values():
            repair(value)
    elif isinstance(node, list):
        for value in node:
            repair(value)


repair(doc)

schemaless = 0
empty_bodies = 0
empty_headers = 0
duplicates = 0
components = doc.get("components", {}).get("parameters", {})
for item in doc["paths"].values():
    for op in item.values():
        if not isinstance(op, dict):
            continue
        body = op.get("requestBody")
        if isinstance(body, dict) and "$ref" not in body and "content" not in body:
            del op["requestBody"]
            empty_bodies += 1
        for response in (op.get("responses") or {}).values():
            if not isinstance(response, dict):
                continue
            if "description" not in response:
                response["description"] = ""
            for header in (response.get("headers") or {}).values():
                if (
                    isinstance(header, dict)
                    and "$ref" not in header
                    and "schema" not in header
                    and "content" not in header
                ):
                    header["schema"] = {}
                    empty_headers += 1
        kept = []
        seen = set()
        for param in op.get("parameters") or []:
            resolved = param
            if "$ref" in param:
                name = param["$ref"].rsplit("/", 1)[-1]
                resolved = components.get(name, param)
            if "$ref" not in param and "schema" not in param and "content" not in param:
                param["schema"] = {"type": "string"}
                schemaless += 1
            key = (resolved.get("in"), resolved.get("name"))
            if key in seen:
                duplicates += 1
                continue
            seen.add(key)
            kept.append(param)
        if "parameters" in op:
            op["parameters"] = kept

target.parent.mkdir(exist_ok=True)
target.write_text(json.dumps(doc), encoding="utf-8")
print(f"wrote {target}")
print(f"schemaless parameters {schemaless}")
print(f"empty request bodies removed {empty_bodies}")
print(f"headers without schema {empty_headers}")
print(f"duplicate parameters removed {duplicates}")
for kind in sorted(set(notes)):
    print(f"{notes.count(kind)} {kind}")

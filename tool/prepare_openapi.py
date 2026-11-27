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

def apply_catalog_product(document):
    """Live GET /api/catalog/ products are LinkedProducts, not strings.

    dimensionGrid, templateLayout and the image sets on that response also
    differ from Product2. The source spec is left unchanged.
    """
    schemas = document["components"]["schemas"]
    schemas["CatalogImage"] = {
        "type": "object",
        "properties": {
            "src": {"type": "string"},
            "srcX2": {"type": "string"},
            "srcX4": {"type": "string"},
            "webp": {"type": "string"},
            "webpX2": {"type": "string"},
            "webpX4": {"type": "string"},
        },
    }
    image_ref = {"$ref": "#/components/schemas/CatalogImage"}
    schemas["CatalogImageSet"] = {
        "type": "object",
        "properties": {
            size: {"type": "array", "items": image_ref}
            for size in ("medium", "small", "large", "desktop")
        },
    }
    schemas["CatalogDimensionGrid"] = {
        "type": "object",
        "nullable": True,
        "properties": {
            "id": {"type": "integer"},
            "note": {"type": "string"},
            "grid": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "sizeName": {"type": "string"},
                        "measures": {
                            "type": "array",
                            "items": {
                                "type": "object",
                                "properties": {
                                    "name": {"type": "string"},
                                    "value": {"type": "string"},
                                },
                            },
                        },
                    },
                },
            },
            "measureRules": {"type": "array", "items": {"type": "string"}},
        },
    }
    image_set = {"$ref": "#/components/schemas/CatalogImageSet"}
    product = schemas["Product2"]["properties"]
    product["images"] = image_set
    product["etchingsImages"] = {"allOf": [image_set], "nullable": True}
    product["dimensionGrid"] = {"$ref": "#/components/schemas/CatalogDimensionGrid"}
    # This page sends either {vert_image: image set, ...} or [].
    product["templateLayout"] = {
        "nullable": True,
        "oneOf": [
            {"type": "object", "additionalProperties": image_set},
            {"type": "array", "items": {}},
        ],
    }
    schemas["ProductSize"]["properties"]["intSizeName"]["nullable"] = True
    linked = {"$ref": "#/components/schemas/LinkedProducts"}
    for name in ("CatalogBodyPage", "CatalogBodyPage2"):
        schemas[name]["properties"]["products"]["items"] = linked
    # Both body variants accept the same object once products are objects.
    # The live page has menu and templates, so it is CatalogBodyPage.
    schemas["CatalogPageResponse"]["properties"]["catalogBody"] = {
        "$ref": "#/components/schemas/CatalogBodyPage"
    }
    notes.append("catalog product override")


def apply_main_blocks(document):
    """Live blocks carry type. The spec oneOf matches several schemas at once.

    Mapping values are the type examples in the spec, plus bigMedia from the
    live page. FourPhotosBlock has no example; fourPhotos follows that pattern
    and was not in this response.
    """
    schemas = document["components"]["schemas"]
    schemas["BigMediaBlock"].setdefault("properties", {})["type"] = {
        "type": "string",
        "enum": ["bigMedia"],
    }
    blocks = schemas["MainPageSlide"]["properties"]["blocks"]
    blocks["items"]["discriminator"] = {
        "propertyName": "type",
        "mapping": {
            "bigMedia": "#/components/schemas/BigMediaBlock",
            "twoPhotos": "#/components/schemas/TwoPhotosBlockView",
            "fourPhotos": "#/components/schemas/FourPhotosBlock",
            "mediaWithPadding": "#/components/schemas/MediaWithPaddingBlockView",
            "twoPhotosWithPadding": "#/components/schemas/TwoPhotosWithPaddingBlockView",
            "productCollection": "#/components/schemas/ProductCollectionBlockView",
            "lookCollection": "#/components/schemas/LookCollectionBlockView",
            "categories": "#/components/schemas/CategoriesBlockView",
        },
    }
    notes.append("main page block discriminator")


apply_catalog_product(doc)
apply_main_blocks(doc)
target.parent.mkdir(exist_ok=True)
target.write_text(json.dumps(doc), encoding="utf-8")
print(f"wrote {target}")
print(f"schemaless parameters {schemaless}")
print(f"empty request bodies removed {empty_bodies}")
print(f"headers without schema {empty_headers}")
print(f"duplicate parameters removed {duplicates}")
for kind in sorted(set(notes)):
    print(f"{notes.count(kind)} {kind}")

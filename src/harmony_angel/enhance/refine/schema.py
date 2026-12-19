"""Generate the wrapped CookML schema."""

from importlib.resources import as_file

from lxml import etree

from harmony_angel.config import (
    INGREDIENT_TYPES,
    PROCESSED_DATA_DIR,
    REFINE_ASSETS_DIR,
    XSD_NAMESPACE,
)


def update_schema(ingredients: list[dict[str, str]]) -> None:
    """Write a CookML schema containing the database ingredient types."""
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    with as_file(
        REFINE_ASSETS_DIR.joinpath("CookMLNoIngredients.xsd")
    ) as asset_path:
        schema = etree.parse(str(asset_path), parser)
    namespaces = {"xsd": XSD_NAMESPACE}

    for ingredient_type in INGREDIENT_TYPES:
        matches = schema.xpath(
            "//xsd:simpleType[@name=$name]",
            namespaces=namespaces,
            name=ingredient_type,
        )
        if not matches:
            raise ValueError(
                f"Schema is missing simpleType {ingredient_type!r}"
            )

        simple_type = matches[0]
        simple_type.attrib.clear()
        simple_type.set("name", ingredient_type)
        for child in list(simple_type):
            simple_type.remove(child)

        annotation = etree.SubElement(
            simple_type, f"{{{XSD_NAMESPACE}}}annotation"
        )
        documentation = etree.SubElement(
            annotation, f"{{{XSD_NAMESPACE}}}documentation"
        )
        documentation.text = f"{ingredient_type} types in the database"

        restriction = etree.SubElement(
            simple_type, f"{{{XSD_NAMESPACE}}}restriction"
        )
        restriction.set("base", "xsd:string")
        for ingredient in ingredients:
            if ingredient["IngredientType"] == ingredient_type:
                enumeration = etree.SubElement(
                    restriction, f"{{{XSD_NAMESPACE}}}enumeration"
                )
                enumeration.set("value", ingredient["IngredientName"])

    output = PROCESSED_DATA_DIR / "CookML.xsd"
    output.parent.mkdir(parents=True, exist_ok=True)
    schema.write(
        str(output),
        encoding="UTF-8",
        xml_declaration=True,
        pretty_print=True,
    )

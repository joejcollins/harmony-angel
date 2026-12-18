"""Tests for generating the CookML schema."""

import pytest
from lxml import etree

from harmony_angel.config import XSD_NAMESPACE
from harmony_angel.refine import schema


def test_update_schema_writes_ingredient_enumerations(tmp_path, monkeypatch):
    """Write ingredient names as enumerations under their ingredient type."""
    monkeypatch.setattr(schema, "PROCESSED_DATA_DIR", tmp_path)
    ingredients = [
        {"IngredientType": "Grocery", "IngredientName": "flour"},
        {"IngredientType": "Dairy", "IngredientName": "milk"},
        {"IngredientType": "Grocery", "IngredientName": "rice"},
    ]

    schema.update_schema(ingredients)

    output = etree.parse(str(tmp_path / "CookML.xsd"))
    grocery = output.xpath(
        "//xsd:simpleType[@name='Grocery']/xsd:restriction/xsd:enumeration/"
        "@value",
        namespaces={"xsd": XSD_NAMESPACE},
    )
    dairy = output.xpath(
        "//xsd:simpleType[@name='Dairy']/xsd:restriction/xsd:enumeration/"
        "@value",
        namespaces={"xsd": XSD_NAMESPACE},
    )
    assert grocery == ["flour", "rice"]
    assert dairy == ["milk"]


def test_update_schema_fails_if_asset_type_is_missing(monkeypatch):
    """Report a mismatch between configured and source schema types."""
    monkeypatch.setattr(schema, "INGREDIENT_TYPES", ("Missing",))

    with pytest.raises(ValueError, match="Schema is missing simpleType"):
        schema.update_schema([])

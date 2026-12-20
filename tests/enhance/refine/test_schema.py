"""Tests for generating the CookML schema."""

import pytest
from lxml import etree

from harmony_angel.config import XSD_NAMESPACE
from harmony_angel.enhance.refine import schema


def test_update_schema_writes_ingredient_enumerations(tmp_path, monkeypatch):
    """Write ingredient names as enumerations under their ingredient type."""
    # ARRANGE
    monkeypatch.setattr(schema, "PROCESSED_DATA_DIR", tmp_path)
    ingredients = [
        {"IngredientType": "Grocery", "IngredientName": "flour"},
        {"IngredientType": "Dairy", "IngredientName": "milk"},
        {"IngredientType": "Grocery", "IngredientName": "rice"},
    ]

    # ACT
    schema.update_schema(ingredients)

    # ASSERT
    output = etree.parse(str(tmp_path / "CookML.xsd"))
    assert output.xpath(
        "//xsd:element[@name='book']",
        namespaces={"xsd": XSD_NAMESPACE},
    )
    assert output.xpath(
        "//xsd:attribute[@name='title']",
        namespaces={"xsd": XSD_NAMESPACE},
    )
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
    # ARRANGE
    monkeypatch.setattr(schema, "INGREDIENT_TYPES", ("Missing",))

    # ACT
    with pytest.raises(ValueError) as exc_info:
        schema.update_schema([])
    # ASSERT
    assert "Schema is missing simpleType" in str(exc_info.value)

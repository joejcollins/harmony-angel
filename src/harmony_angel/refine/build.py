"""Generate the wrapped CookML schema and LaTeX content."""

import csv
import math
from importlib.resources import as_file

from lxml import etree

from harmony_angel.config import (
    ASSETS_DIR,
    INGREDIENT_TYPES,
    PROCESSED_DATA_DIR,
    RAW_DATA_DIR,
    XSD_NAMESPACE,
    XSLT_FILES,
)


def _load_ingredients():
    with (RAW_DATA_DIR / "Ingredients.csv").open(
        newline="", encoding="utf-8-sig"
    ) as source:
        return list(csv.DictReader(source))


def _parse_asset(filename, parser):
    with as_file(ASSETS_DIR.joinpath(filename)) as asset_path:
        return etree.parse(str(asset_path), parser)


def _update_schema(ingredients):
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    schema = _parse_asset("CookMLNoIngredients.xsd", parser)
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


def _xpath_value(value):
    if isinstance(value, list):
        return str(value[0]) if value else ""
    return str(value)


def _xpath_number(value):
    try:
        return float(_xpath_value(value))
    except ValueError:
        return math.nan


def _format_number(value):
    if math.isnan(value):
        return "NaN"
    if math.isinf(value):
        return "-Infinity" if value < 0 else "Infinity"
    result = str(value)
    return result[:-2] if result.endswith(".0") else result


class _IngredientFunctions:
    def __init__(self, ingredients):
        self.ingredients = ingredients

    def _portion_calories(self, _context, quantity, unit, name):
        quantity = _xpath_number(quantity)
        unit = _xpath_value(unit)
        name = _xpath_value(name)
        ingredient = next(
            (
                item
                for item in self.ingredients
                if item["IngredientName"] == name
            ),
            None,
        )
        if ingredient is None:
            print(f"{name} not found in ingredients list.")
            return "0"

        calories = 0.0
        if unit == "tbsp":
            quantity *= 15
            unit = "ml"
        elif unit == "tsp":
            quantity *= 5
            unit = "ml"

        if unit == "ml":
            calories = (
                quantity
                / 100
                * float(ingredient["CaloriesIn100g"])
                * float(ingredient["SpecificGravity"])
            )
            calories = round(calories, 2)
        elif unit == "g":
            calories = quantity / 100 * float(ingredient["CaloriesIn100g"])
        elif unit == "" and math.isnan(quantity):
            calories = 0

        return _format_number(calories)

    @staticmethod
    def _portion_fat(_context, _quantity, _unit, _name):
        return "1.5"


class _MealCounter:
    def __init__(self):
        self.counter = 0

    def _reset(self, _context, value):
        self.counter = int(_xpath_number(value))
        return ""

    def _increment(self, _context, value):
        self.counter += int(_xpath_number(value))
        return self.counter


def _apply_stylesheets(ingredients):
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "FoodFile.xml"), parser)
    ingredient_functions = _IngredientFunctions(ingredients)

    for stylesheet_name in XSLT_FILES:
        counter = _MealCounter()
        etree.FunctionNamespace("urn:Ingredient")["PortionCalories"] = (
            ingredient_functions._portion_calories
        )
        etree.FunctionNamespace("urn:Ingredient")["PortionFat"] = (
            ingredient_functions._portion_fat
        )
        etree.FunctionNamespace("urn:Increment")["Reset"] = counter._reset
        etree.FunctionNamespace("urn:Increment")["Counter"] = counter._increment

        stylesheet = _parse_asset(stylesheet_name, parser)
        transform = etree.XSLT(stylesheet)
        result = transform(tree)
        print(f"Transformed using {stylesheet_name}")
        if stylesheet_name != XSLT_FILES[-1]:
            tree = etree.ElementTree(result.getroot())
        else:
            output = PROCESSED_DATA_DIR / "FoodFileContent.tex"
            output.parent.mkdir(parents=True, exist_ok=True)
            with output.open("wb") as destination:
                destination.write(str(result).encode("utf-8"))


def _render_recipe_book(tree):
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    stylesheet = _parse_asset("007RecipeBookLaTeX.xslt", parser)
    transform = etree.XSLT(stylesheet)
    return str(transform(tree))


def _build_recipe_book():
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "JoesRecipeBook.xml"), parser)
    content = _render_recipe_book(tree)
    output = PROCESSED_DATA_DIR / "JoesRecipeBookContent.tex"
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", encoding="utf-8") as destination:
        destination.write(content)


def main():
    """Build both wrapped output files."""
    ingredients = _load_ingredients()
    _update_schema(ingredients)
    _apply_stylesheets(ingredients)
    _build_recipe_book()


if __name__ == "__main__":
    main()

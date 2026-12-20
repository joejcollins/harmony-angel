"""Ingredient data and XPath extension functions for refinement."""

import csv
import math

from harmony_angel.config import RAW_DATA_DIR


def load_ingredients() -> list[dict[str, str]]:
    """Load ingredient data from the raw CSV."""
    with (RAW_DATA_DIR / "Ingredients.csv").open(
        newline="", encoding="utf-8-sig"
    ) as source:
        return list(csv.DictReader(source))


def _xpath_value(value: object) -> str:
    if isinstance(value, list):
        return str(value[0]) if value else ""
    return str(value)


def xpath_number(value: object) -> float:
    """Convert an XPath value to a float, using NaN for non-numeric values."""
    try:
        return float(_xpath_value(value))
    except ValueError:
        return math.nan


def _format_number(value: float) -> str:
    if math.isnan(value):
        return "NaN"
    if math.isinf(value):
        return "-Infinity" if value < 0 else "Infinity"
    result = str(value)
    return result[:-2] if result.endswith(".0") else result


def portion_calories(
    ingredients: list[dict[str, str]],
    _context: object,
    quantity: object,
    unit: object,
    name: object,
) -> str:
    """Calculate calories in a portion for an XSLT extension call."""
    quantity = xpath_number(quantity)
    unit = _xpath_value(unit)
    name = _xpath_value(name)
    ingredient = next(
        (
            item
            for item in ingredients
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


def portion_fat(
    _context: object, _quantity: object, _unit: object, _name: object
) -> str:
    """Return the current fixed fat value for an XSLT extension call."""
    return "1.5"

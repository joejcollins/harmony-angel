"""Generate the wrapped CookML schema and LaTeX content."""

import csv
import math
from importlib.resources import as_file

from lxml import etree

from harmony_angel.config import (
    ASSETS_DIR,
    INTERIM_DATA_DIR,
    PROCESSED_DATA_DIR,
    RAW_DATA_DIR,
    XSLT_FILES,
)
from harmony_angel.refine.schema import update_schema


def _load_ingredients() -> list[dict[str, str]]:
    with (RAW_DATA_DIR / "Ingredients.csv").open(
        newline="", encoding="utf-8-sig"
    ) as source:
        return list(csv.DictReader(source))


def _parse_asset(
    filename: str, parser: etree.XMLParser
) -> etree._ElementTree:
    with as_file(ASSETS_DIR.joinpath(filename)) as asset_path:
        return etree.parse(str(asset_path), parser)


def _xpath_value(value: object) -> str:
    if isinstance(value, list):
        return str(value[0]) if value else ""
    return str(value)


def _xpath_number(value: object) -> float:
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


class _IngredientFunctions:
    def __init__(self, ingredients: list[dict[str, str]]) -> None:
        self.ingredients: list[dict[str, str]] = ingredients

    def _portion_calories(
        self, _context: object, quantity: object, unit: object, name: object
    ) -> str:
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
    def _portion_fat(
        _context: object, _quantity: object, _unit: object, _name: object
    ) -> str:
        return "1.5"


class _MealCounter:
    def __init__(self) -> None:
        self.counter = 0

    def _reset(self, _context: object, value: object) -> str:
        self.counter = int(_xpath_number(value))
        return ""

    def _increment(self, _context: object, value: object) -> int:
        meals = _xpath_number(value)
        if not math.isnan(meals):
            self.counter += int(meals)
        return self.counter


def _apply_stylesheets(
    tree: etree._ElementTree,
    ingredients: list[dict[str, str]],
    intermediate_prefix: str,
    final_stylesheet: str,
    output_filename: str,
) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    ingredient_functions = _IngredientFunctions(ingredients)
    stylesheet_names = (*XSLT_FILES[:-1], final_stylesheet)
    INTERIM_DATA_DIR.mkdir(parents=True, exist_ok=True)

    for step, stylesheet_name in enumerate(stylesheet_names):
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
        is_final_step = step == len(stylesheet_names) - 1
        intermediate_suffix = ".tex" if is_final_step else ".xml"
        intermediate_output = (
            INTERIM_DATA_DIR
            / f"{intermediate_prefix}_"
            f"{stylesheet_name.removesuffix('.xslt')}"
            f"{intermediate_suffix}"
        )
        intermediate_output.write_bytes(str(result).encode("utf-8"))
        if not is_final_step:
            tree = etree.ElementTree(result.getroot())
        else:
            output = PROCESSED_DATA_DIR / output_filename
            output.parent.mkdir(parents=True, exist_ok=True)
            with output.open("wb") as destination:
                destination.write(str(result).encode("utf-8"))


def _build_food_file(ingredients: list[dict[str, str]]) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "FoodFile.xml"), parser)
    _apply_stylesheets(
        tree,
        ingredients,
        "FoodFile",
        XSLT_FILES[-1],
        "FoodFileContent.tex",
    )


def _build_recipe_book(ingredients: list[dict[str, str]]) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "JoesRecipeBook.xml"), parser)
    _apply_stylesheets(
        tree,
        ingredients,
        "JoesRecipeBook",
        "RecipeBook2LaTeX.xslt",
        "JoesRecipeBookContent.tex",
    )


def main() -> None:
    """Build both wrapped output files."""
    ingredients = _load_ingredients()
    update_schema(ingredients)
    _build_food_file(ingredients)
    _build_recipe_book(ingredients)


if __name__ == "__main__":
    main()

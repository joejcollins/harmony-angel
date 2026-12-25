"""Refine the CookML source books for wrapping."""

import math
from functools import partial
from importlib.resources import as_file

from lxml import etree

from harmony_angel.config import (
    INTERIM_DATA_DIR,
    RAW_DATA_DIR,
    REFINE_ASSETS_DIR,
    REFINE_XSLT_FILES,
)
from harmony_angel.enhance.refine.ingredients import (
    load_ingredients,
    portion_calories,
    portion_fat,
    xpath_number,
)
from harmony_angel.enhance.refine.schema import update_schema


def _parse_asset(
    filename: str, parser: etree.XMLParser
) -> etree._ElementTree:
    with as_file(REFINE_ASSETS_DIR.joinpath(filename)) as asset_path:
        return etree.parse(str(asset_path), parser)


class MealCounter:
    """A simple meal counter that can be reset and incremented."""

    def __init__(self) -> None:
        """Initialize the meal counter."""
        self.counter = 0

    def _reset(self, _context: object, value: object) -> str:
        """Reset the meal counter to a specific value."""
        self.counter = int(xpath_number(value))
        return ""

    def _increment(self, _context: object, value: object) -> int:
        """Increment the meal counter by a specific value."""
        meals = xpath_number(value)
        if not math.isnan(meals):
            self.counter += int(meals)
        return self.counter


def _apply_refinement_stylesheets(
    tree: etree._ElementTree,
    ingredients: list[dict[str, str]],
    intermediate_prefix: str,
) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    INTERIM_DATA_DIR.mkdir(parents=True, exist_ok=True)

    for stylesheet_name in REFINE_XSLT_FILES:
        counter = MealCounter()
        etree.FunctionNamespace("urn:Ingredient")["portionCalories"] = (
            partial(portion_calories, ingredients)
        )
        etree.FunctionNamespace("urn:Ingredient")["portionFat"] = (
            portion_fat
        )
        etree.FunctionNamespace("urn:Increment")["Reset"] = counter._reset
        etree.FunctionNamespace("urn:Increment")["Counter"] = counter._increment

        stylesheet = _parse_asset(stylesheet_name, parser)
        transform = etree.XSLT(stylesheet)
        result = transform(tree)
        print(f"Transformed using {stylesheet_name}")
        intermediate_output = (
            INTERIM_DATA_DIR
            / f"{intermediate_prefix}_"
            f"{stylesheet_name.removesuffix('.xslt')}"
            ".xml"
        )
        intermediate_output.write_bytes(str(result).encode("utf-8"))
        tree = etree.ElementTree(result.getroot())


def _refine_food_file(ingredients: list[dict[str, str]]) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "food_file.xml"), parser)
    _apply_refinement_stylesheets(tree, ingredients, "FoodFile")


def _refine_recipe_book(ingredients: list[dict[str, str]]) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    tree = etree.parse(str(RAW_DATA_DIR / "joes_recipe_book.xml"), parser)
    _apply_refinement_stylesheets(tree, ingredients, "JoesRecipeBook")


def main() -> None:
    """Refine both source books."""
    ingredients = load_ingredients()
    update_schema(ingredients)
    _refine_food_file(ingredients)
    _refine_recipe_book(ingredients)


if __name__ == "__main__":
    main()

"""Tests for refining Joe's Recipe Book."""

from pathlib import Path

import pytest
from lxml import etree

from harmony_angel.config import REFINE_XSLT_FILES
from harmony_angel.enhance.refine import refinement


def test_recipe_book_runs_shared_steps_and_keeps_intermediate_structure(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Keep shared intermediate steps and recipe-list XML."""
    # ARRANGE
    raw_data_dir = tmp_path / "raw"
    raw_data_dir.mkdir()
    (raw_data_dir / "joes_recipe_book.xml").write_text(
        """<book xmlns="https://joejcollins.github.io/CookML.xsd">
          <menu title="First menu">
            <recipe title="Recipe without serving count">
              <index>Category<sub>Recipe subcategory</sub></index>
              <stage>Mix <grocery name="flour" quantity="100" unit="g"/>.
              </stage>
            </recipe>
          </menu>
          <menu title="Second menu">
            <recipe title="Recipe with serving count" meals="2">
              <index>OtherCategory</index>
              <stage>Serve.</stage>
            </recipe>
          </menu>
        </book>""",
        encoding="utf-8",
    )
    interim_data_dir = tmp_path / "refined"
    processed_data_dir = tmp_path / "wrapped"
    monkeypatch.setattr(refinement, "RAW_DATA_DIR", raw_data_dir)
    monkeypatch.setattr(refinement, "INTERIM_DATA_DIR", interim_data_dir)
    expected_recipes = 2
    expected_menus = 2
    expected_shared_steps = len(REFINE_XSLT_FILES)

    # ACT
    refinement._refine_recipe_book(
        [
            {
                "IngredientName": "flour",
                "IngredientType": "Grocery",
                "CaloriesIn100g": "364",
                "SpecificGravity": "0.5",
            }
        ]
    )

    # ASSERT
    food_data = etree.parse(
        str(interim_data_dir / "JoesRecipeBook_002_add_food_data.xml")
    )
    grocery = food_data.xpath("//*[local-name()='grocery']")[0]
    assert grocery.get("calories") == "364"
    assert grocery.get("fat") == "1.5"
    for stylesheet_name in REFINE_XSLT_FILES:
        intermediate_name = (
            f"JoesRecipeBook_{stylesheet_name.removesuffix('.xslt')}.xml"
        )
        assert (interim_data_dir / intermediate_name).is_file()
    assert (
        len(list(interim_data_dir.glob("JoesRecipeBook_*.xml")))
        == expected_shared_steps
    )
    first_step = etree.parse(
        str(interim_data_dir / "JoesRecipeBook_001_expand_staples.xml")
    )
    recipe_count = len(first_step.xpath("//*[local-name()='recipe']"))
    assert recipe_count == expected_recipes
    last_step = etree.parse(
        str(
            interim_data_dir
            / "JoesRecipeBook_005_concatenate_shopping_lists.xml"
        )
    )
    menu_count = len(last_step.xpath("//*[local-name()='menu']"))
    assert menu_count == expected_menus
    recipe_list_count = len(
        last_step.xpath("//*[local-name()='recipeList']")
    )
    shopping_lists_count = len(
        last_step.xpath("//*[local-name()='shoppingLists']")
    )
    assert recipe_list_count == expected_menus
    assert shopping_lists_count == expected_menus
    assert not (processed_data_dir / "joes_recipe_book_content.tex").exists()

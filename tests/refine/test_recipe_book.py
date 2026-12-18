"""Tests for rendering the Joe's Recipe Book."""

from pathlib import Path

import pytest
from lxml import etree

from harmony_angel.config import XSLT_FILES
from harmony_angel.refine import build


def test_recipe_book_runs_shared_steps_and_keeps_menu_summaries(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Keep shared intermediate steps and recipe lists in the final book."""
    # ARRANGE
    raw_data_dir = tmp_path / "raw"
    raw_data_dir.mkdir()
    (raw_data_dir / "JoesRecipeBook.xml").write_text(
        """<Book xmlns="https://joejcollins.github.io/CookML.xsd">
          <Menu Title="First menu">
            <Recipe Title="Recipe without serving count">
              <Index>Category<Sub>Recipe subcategory</Sub></Index>
              <Stage>Mix <Grocery Name="flour" Quantity="100" Unit="g"/>.
              </Stage>
            </Recipe>
          </Menu>
          <Menu Title="Second menu">
            <Recipe Title="Recipe with serving count" Meals="2">
              <Index>OtherCategory</Index>
              <Stage>Serve.</Stage>
            </Recipe>
          </Menu>
        </Book>""",
        encoding="utf-8",
    )
    interim_data_dir = tmp_path / "refined"
    processed_data_dir = tmp_path / "wrapped"
    monkeypatch.setattr(build, "RAW_DATA_DIR", raw_data_dir)
    monkeypatch.setattr(build, "INTERIM_DATA_DIR", interim_data_dir)
    monkeypatch.setattr(build, "PROCESSED_DATA_DIR", processed_data_dir)
    expected_recipes = 2
    expected_menus = 2
    expected_shared_steps = len(XSLT_FILES) - 1

    # ACT
    build._build_recipe_book(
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
    content = (
        processed_data_dir / "JoesRecipeBookContent.tex"
    ).read_text(encoding="utf-8")
    for stylesheet_name in XSLT_FILES[:-1]:
        intermediate_name = (
            f"JoesRecipeBook_{stylesheet_name.removesuffix('.xslt')}.xml"
        )
        assert (interim_data_dir / intermediate_name).is_file()
    assert (
        interim_data_dir / "JoesRecipeBook_RecipeBook2LaTeX.tex"
    ).is_file()
    assert content.count(r"\begin{recipe}") == expected_recipes
    assert content.count(r"\begin{menu}") == expected_menus
    assert content.count(r"\begin{recipelist}") == expected_menus * 2
    assert r"\begin{menu}{First menu}" in content
    assert r"\begin{menu}{Second menu}" in content
    assert r"\clearpage" not in content
    assert (
        r"{\scriptsize[0]} Recipe without serving count\\"
        in content
    )
    assert "Shopping Lists" not in content
    assert r"\begin{shoppinglist}" not in content
    assert r"\begin{recipe}{0}{Recipe without serving count}" in content
    assert r"\begin{recipe}{2}{Recipe with serving count}" in content
    assert r"\index{Recipe without serving count}" in content
    assert r"\index{Category!Recipe subcategory}" in content
    assert (
        r"\index{OtherCategory!Recipe with serving count}" in content
    )
    assert (
        len(list(interim_data_dir.glob("JoesRecipeBook_*.xml")))
        == expected_shared_steps
    )
    first_step = etree.parse(
        str(interim_data_dir / "JoesRecipeBook_001ExpandStaples.xml")
    )
    recipe_count = len(first_step.xpath("//*[local-name()='Recipe']"))
    assert recipe_count == expected_recipes

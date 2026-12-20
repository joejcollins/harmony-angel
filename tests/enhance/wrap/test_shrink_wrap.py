"""Tests for wrapping refined books as LaTeX."""

from pathlib import Path

import pytest

from harmony_angel.enhance.wrap import shrink_wrap


def test_shrink_wrap_applies_stylesheets_to_refined_books(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Write separate LaTeX outputs from the last refined XML step."""
    # ARRANGE
    interim_data_dir = tmp_path / "refined"
    interim_data_dir.mkdir()
    processed_data_dir = tmp_path / "wrapped"
    source = """<book>
      <menu title="First menu">
        <recipeList>
          <title mealsLabel="1">Recipe one</title>
          <title mealsLabel="0">Recipe without servings</title>
        </recipeList>
        <shoppingLists>
          <shopping title="Groceries">
            <item name="flour" unit="g" meal="Recipe one"
                  mealsCounter="1" mealsLabel="1">
              <quantity>100</quantity>
              <mealsLabel>1</mealsLabel>
            </item>
          </shopping>
        </shoppingLists>
        <recipe title="Recipe one" meals="1">
          <ingredients>
            <item quantity="100" unit="g" name="flour"/>
          </ingredients>
          <index>Category<sub>Recipe one</sub></index>
          <stage>Mix ingredients.</stage>
        </recipe>
        <recipe title="Recipe without servings" meals="">
          <ingredients/>
          <stage>Serve.</stage>
        </recipe>
      </menu>
    </book>"""
    for prefix in ("FoodFile", "JoesRecipeBook"):
        source_filename = (
            f"{prefix}_005_concatenate_shopping_lists.xml"
        )
        (interim_data_dir / source_filename).write_text(
            source, encoding="utf-8"
        )
    monkeypatch.setattr(shrink_wrap, "INTERIM_DATA_DIR", interim_data_dir)
    monkeypatch.setattr(shrink_wrap, "PROCESSED_DATA_DIR", processed_data_dir)

    # ACT
    shrink_wrap.main()

    # ASSERT
    food_file_content = (
        processed_data_dir / "food_file_content.tex"
    ).read_text(encoding="utf-8")
    recipe_book_content = (
        processed_data_dir / "joes_recipe_book_content.tex"
    ).read_text(encoding="utf-8")
    assert r"\begin{shoppinglist}{Groceries}" in food_file_content
    assert r"\index{Category!Recipe one}" in food_file_content
    assert r"\begin{recipelist}" in recipe_book_content
    assert r"{\scriptsize[1]} Recipe one\\" in recipe_book_content
    assert r"\begin{recipe}{1}{Recipe one}" in recipe_book_content
    assert (
        r"\begin{recipe}{0}{Recipe without servings}"
        in recipe_book_content
    )
    assert r"\index{Category!Recipe one}" in recipe_book_content
    assert r"\begin{shoppinglist}" not in recipe_book_content
    assert (
        interim_data_dir / "FoodFile_food_file_to_latex.tex"
    ).is_file()
    assert (
        interim_data_dir / "JoesRecipeBook_recipe_book_to_latex.tex"
    ).is_file()

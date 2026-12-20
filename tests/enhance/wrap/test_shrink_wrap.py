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
    source = """<Book>
      <Menu Title="First menu">
        <RecipeList>
          <Title MealsLabel="1">Recipe one</Title>
          <Title MealsLabel="0">Recipe without servings</Title>
        </RecipeList>
        <ShoppingLists>
          <Shopping Title="Groceries">
            <Item Name="flour" Unit="g" Meal="Recipe one"
                  MealsCounter="1" MealsLabel="1">
              <Quantity>100</Quantity>
              <MealsLabel>1</MealsLabel>
            </Item>
          </Shopping>
        </ShoppingLists>
        <Recipe Title="Recipe one" Meals="1">
          <Ingredients>
            <Item Quantity="100" Unit="g" Name="flour"/>
          </Ingredients>
          <Index>Category<Sub>Recipe one</Sub></Index>
          <Stage>Mix ingredients.</Stage>
        </Recipe>
        <Recipe Title="Recipe without servings" Meals="">
          <Ingredients/>
          <Stage>Serve.</Stage>
        </Recipe>
      </Menu>
    </Book>"""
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
        processed_data_dir / "FoodFileContent.tex"
    ).read_text(encoding="utf-8")
    recipe_book_content = (
        processed_data_dir / "JoesRecipeBookContent.tex"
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

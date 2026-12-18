"""Tests for rendering the Joe's Recipe Book."""

from lxml import etree

from harmony_angel.refine.build import _render_recipe_book


def test_recipe_book_renders_menu_chapters_and_index_entries():
    """Keep menu chapters and index entries in the rendered book."""
    source = etree.fromstring(
        b"""<Book xmlns="https://joejcollins.github.io/CookML.xsd">
          <Menu Title="First menu">
            <Recipe Title="Recipe without serving count">
              <Index>Category<Sub>Recipe subcategory</Sub></Index>
              <Stage>Mix <Grocery Name="flour" Quantity="100" Unit="g"/>.
              </Stage>
            </Recipe>
          </Menu>
          <Menu Title="Second menu">
            <Recipe Title="Recipe with serving count" Meals="2">
              <Stage>Serve.</Stage>
            </Recipe>
          </Menu>
        </Book>"""
    )

    content = _render_recipe_book(etree.ElementTree(source))

    expected_recipes = 2
    expected_menus = 2
    assert content.count(r"\begin{recipe}") == expected_recipes
    assert content.count(r"\begin{menu}") == expected_menus
    assert r"\begin{menu}{First menu}" in content
    assert r"\begin{menu}{Second menu}" in content
    assert r"\clearpage" not in content
    assert r"\begin{recipe}{0}{Recipe without serving count}" in content
    assert r"\begin{recipe}{2}{Recipe with serving count}" in content
    assert r"\index{Recipe without serving count}" in content
    assert r"\index{Category!Recipe subcategory}" in content

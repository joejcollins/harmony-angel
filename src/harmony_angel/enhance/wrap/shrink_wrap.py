"""Shrink-wrap refined books into publication-ready LaTeX content."""

from importlib.resources import as_file

from lxml import etree

from harmony_angel.config import (
    INTERIM_DATA_DIR,
    PROCESSED_DATA_DIR,
    REFINE_XSLT_FILES,
    WRAP_ASSETS_DIR,
)


def _parse_asset(filename: str, parser: etree.XMLParser) -> etree._ElementTree:
    with as_file(WRAP_ASSETS_DIR.joinpath(filename)) as asset_path:
        return etree.parse(str(asset_path), parser)


def _apply_book_stylesheet(
    source_filename: str,
    stylesheet_filename: str,
    intermediate_prefix: str,
    output_filename: str,
) -> None:
    parser = etree.XMLParser(remove_blank_text=False, resolve_entities=False)
    source = etree.parse(str(INTERIM_DATA_DIR / source_filename), parser)
    stylesheet = _parse_asset(stylesheet_filename, parser)
    result = etree.XSLT(stylesheet)(source)
    content = str(result).encode("utf-8")

    intermediate_output = (
        INTERIM_DATA_DIR
        / f"{intermediate_prefix}_"
        f"{stylesheet_filename.removesuffix('.xslt')}.tex"
    )
    intermediate_output.parent.mkdir(parents=True, exist_ok=True)
    intermediate_output.write_bytes(content)

    output = PROCESSED_DATA_DIR / output_filename
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(content)


def _refined_filename(intermediate_prefix: str) -> str:
    final_step = REFINE_XSLT_FILES[-1].removesuffix(".xslt")
    return f"{intermediate_prefix}_{final_step}.xml"


def main() -> None:
    """Apply the LaTeX stylesheet for each refined book."""
    _apply_book_stylesheet(
        _refined_filename("FoodFile"),
        "food_file_to_latex.xslt",
        "FoodFile",
        "food_file_content.tex",
    )
    _apply_book_stylesheet(
        _refined_filename("JoesRecipeBook"),
        "recipe_book_to_latex.xslt",
        "JoesRecipeBook",
        "joes_recipe_book_content.tex",
    )


if __name__ == "__main__":
    main()

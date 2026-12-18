"""Tests for the refinement build pipeline."""

from pathlib import Path

import pytest
from lxml import etree

from harmony_angel.refine import build


def test_apply_stylesheets_writes_each_intermediate_result(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Persist each stylesheet result while preserving the wrapped output."""
    # ARRANGE
    raw_data_dir = tmp_path / "raw"
    raw_data_dir.mkdir()
    (raw_data_dir / "FoodFile.xml").write_text("<Root/>", encoding="utf-8")
    interim_data_dir = tmp_path / "refined"
    processed_data_dir = tmp_path / "wrapped"

    stylesheets = {
        "001First.xslt": b"""<xsl:stylesheet version="1.0"
          xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
          <xsl:output method="xml" indent="yes"/>
          <xsl:template match="/">
            <Root><Stage>expanded</Stage></Root>
          </xsl:template>
        </xsl:stylesheet>""",
        "002Last.xslt": b"""<xsl:stylesheet version="1.0"
          xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
          <xsl:output method="text"/>
          <xsl:template match="/">
            <xsl:value-of select="/Root/Stage"/>
          </xsl:template>
        </xsl:stylesheet>""",
    }

    def parse_test_stylesheet(
        filename: str, parser: etree.XMLParser
    ) -> etree._ElementTree:
        root = etree.fromstring(stylesheets[filename], parser)
        return etree.ElementTree(root)

    monkeypatch.setattr(build, "RAW_DATA_DIR", raw_data_dir)
    monkeypatch.setattr(build, "INTERIM_DATA_DIR", interim_data_dir)
    monkeypatch.setattr(build, "PROCESSED_DATA_DIR", processed_data_dir)
    monkeypatch.setattr(
        build, "XSLT_FILES", ("001First.xslt", "unusedFoodFinal.xslt")
    )
    monkeypatch.setattr(build, "_parse_asset", parse_test_stylesheet)
    source_tree = etree.parse(str(raw_data_dir / "FoodFile.xml"))

    # ACT
    build._apply_stylesheets(
        source_tree, [], "FoodFile", "002Last.xslt", "FoodFileContent.tex"
    )

    # ASSERT
    first_step = etree.parse(
        str(interim_data_dir / "FoodFile_001First.xml")
    )
    assert first_step.xpath("string(/Root/Stage)") == "expanded"
    assert (interim_data_dir / "FoodFile_002Last.tex").read_text(
        encoding="utf-8"
    ) == "expanded"
    assert (processed_data_dir / "FoodFileContent.tex").read_text(
        encoding="utf-8"
    ) == "expanded"

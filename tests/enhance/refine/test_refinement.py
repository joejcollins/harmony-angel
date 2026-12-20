"""Tests for the refinement build pipeline."""

from pathlib import Path

import pytest
from lxml import etree

from harmony_angel.enhance.refine import refinement


def test_refine_writes_each_intermediate_result(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    """Persist each refinement result without producing wrapped output."""
    # ARRANGE
    raw_data_dir = tmp_path / "raw"
    raw_data_dir.mkdir()
    (raw_data_dir / "food_file.xml").write_text("<Root/>", encoding="utf-8")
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
          <xsl:output method="xml" indent="yes"/>
          <xsl:template match="/">
            <Root>
              <Stage><xsl:value-of select="/Root/Stage"/></Stage>
              <Status>complete</Status>
            </Root>
          </xsl:template>
        </xsl:stylesheet>""",
    }

    def parse_test_stylesheet(
        filename: str, parser: etree.XMLParser
    ) -> etree._ElementTree:
        root = etree.fromstring(stylesheets[filename], parser)
        return etree.ElementTree(root)

    monkeypatch.setattr(refinement, "RAW_DATA_DIR", raw_data_dir)
    monkeypatch.setattr(refinement, "INTERIM_DATA_DIR", interim_data_dir)
    monkeypatch.setattr(
        refinement, "REFINE_XSLT_FILES", tuple(stylesheets)
    )
    monkeypatch.setattr(refinement, "_parse_asset", parse_test_stylesheet)
    source_tree = etree.parse(str(raw_data_dir / "food_file.xml"))

    # ACT
    refinement._apply_refinement_stylesheets(source_tree, [], "FoodFile")

    # ASSERT
    first_step = etree.parse(
        str(interim_data_dir / "FoodFile_001First.xml")
    )
    assert first_step.xpath("string(/Root/Stage)") == "expanded"
    second_step = etree.parse(
        str(interim_data_dir / "FoodFile_002Last.xml")
    )
    assert second_step.xpath("string(/Root/Stage)") == "expanded"
    assert second_step.xpath("string(/Root/Status)") == "complete"
    assert not processed_data_dir.exists()

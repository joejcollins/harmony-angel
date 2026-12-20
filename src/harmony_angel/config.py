"""Configuration file for the harmony-angel project.

This file defines various paths and settings used throughout the project.
It also initializes logging and handles optional integration with tqdm.
"""

import contextlib
from importlib.resources import files
from pathlib import Path

from dotenv import load_dotenv
from loguru import logger

from harmony_angel.utilities import file_finder_service

# Load environment variables from .env file if it exists
load_dotenv()

# Paths
PROJ_ROOT = Path(file_finder_service.FileFinderService().find_root())
logger.info(f"PROJ_ROOT path is: {PROJ_ROOT}")

DATA_DIR = PROJ_ROOT / "data"
RAW_DATA_DIR = DATA_DIR / "raw"
INTERIM_DATA_DIR = DATA_DIR / "refined"
PROCESSED_DATA_DIR = DATA_DIR / "wrapped"
REFINE_ASSETS_DIR = files("harmony_angel.enhance.refine").joinpath("assets")
WRAP_ASSETS_DIR = files("harmony_angel.enhance.wrap").joinpath("assets")

REPORTS_DIR = PROJ_ROOT / "reports"

# CookML transformation settings
REFINE_XSLT_FILES = (
    "001_expand_staples.xslt",
    "002_add_food_data.xslt",
    "003_lists_and_structure.xslt",
    "004_filter_vegetable_lists.xslt",
    "005_concatenate_shopping_lists.xslt",
)
INGREDIENT_TYPES = ("Check", "Dairy", "Grocery", "Meat", "Vegetable", "Water")
XSD_NAMESPACE = "http://www.w3.org/2001/XMLSchema"

# If tqdm is installed, configure loguru with tqdm.write
# https://github.com/Delgan/loguru/issues/135
with contextlib.suppress(ModuleNotFoundError):
    from tqdm import tqdm

    logger.remove(0)
    logger.add(lambda msg: tqdm.write(msg, end=""), colorize=True)

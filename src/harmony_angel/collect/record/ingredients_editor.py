"""Streamlit interface for viewing and editing the ingredient collection."""

import pandas as pd
import streamlit as st

from harmony_angel.config import RAW_DATA_DIR

st.title("Ingredient Collection & Manager")

csv_path = RAW_DATA_DIR / "ingredients.csv"


@st.cache_data
def load_data() -> pd.DataFrame:
    """Load ingredient data from CSV."""
    return pd.read_csv(csv_path, encoding="utf-8-sig")


df = load_data()

st.subheader("Existing Ingredients")
edited_df = st.data_editor(df, num_rows="dynamic", use_container_width=True)

if st.button("Save Changes"):
    edited_df.to_csv(csv_path, index=False, encoding="utf-8-sig")
    st.success("ingredients.csv successfully updated!")
    st.cache_data.clear()

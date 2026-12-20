# Food File

The Food File is a collection of menus and recipes maintained as XML. Its
structured format keeps ingredient names, quantities, units, and preparation
steps consistent, while allowing the project to generate a readable report and
shopping-list content.

## How it is organized

The main recipe collection is `data/raw/food_file.xml`. A `<menu>` groups
recipes, and each `<recipe>` can specify a title, number of meals, and one or
more `<index>` categories. Recipe instructions are split into `<stage>`
elements. Ingredient elements such as `<vegetable>`, `<meat>`, `<dairy>`,
`<staple>`, and `<check>` identify what is needed; quantities, units, and
preparation details can be recorded as attributes.

Ingredient data in `data/raw/ingredients.csv` supplies the ingredient list
used to build the CookML XML schema and to calculate nutrition information
where available. XSLT transformations turn the recipe XML into LaTeX report
content and the generated schema.

## Building the report

Run `make books` to refine both source books, generate their LaTeX content, and
build the printable PDFs. The full report is written to
`reports/FoodFile/FoodFile.pdf`;
`reports/FoodFile/FoodFile2up.pdf` lays out the report two pages per sheet for
printing.

## Joe's Recipe Book

`data/raw/joes_recipe_book.xml` uses the same XML recipe format, grouped into
menus. The generated book keeps those menus as chapters, includes a title page,
table of contents, and recipe index, and lays out up to two recipes per page.
Its PDF is `reports/JoesRecipeBook/JoesRecipeBook.pdf`.

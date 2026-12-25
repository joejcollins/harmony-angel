"""Meal counter for tracking meal increments."""
import math

from harmony_angel.enhance.refine import ingredients


class MealCounter:
    """A simple meal counter that can be reset and incremented."""

    def __init__(self) -> None:
        """Initialize the meal counter."""
        self.counter = 0

    def reset(self, value: object) -> str:
        """Reset the meal counter to a specific value."""
        self.counter = int(ingredients.xpath_number(value))
        return ""

    def increment(self, value: object) -> int:
        """Increment the meal counter by a specific value."""
        meals = ingredients.xpath_number(value)
        if not math.isnan(meals):
            self.counter += int(meals)
        return self.counter

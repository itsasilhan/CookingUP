# Recipe publication review

All ten recipes are drafts. No human review has been recorded. Sample pages remain available for inspection; they are excluded from personalized recommendations and measured choices.

Two different people must review each recipe before its publication. Review the complete recipe record in `assets/sample-recipes.json`, including structured `cooking_steps`, alongside the sample page. Check every ingredient and optional topping against the allergen tags, quantities, servings, dietary tags, preparation method and total time. Check raw-food cooking instructions where relevant. Check that the photo is clearly illustrative and does not imply extra ingredients are included. Product labels and cross-contact still require a final check by the cook.

Record corrections, both reviewers' names and the review date below. A blank allergen list is draft data, not a verified claim that the dish is allergen-free. Reviewers should record unresolved concerns and leave the recipe unpublished.

| Recipe | Sample page | Reviewer 1 | Reviewer 2 | Date | Corrections / decision |
| --- | --- | --- | --- | --- | --- |
| Tomato basil pasta | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-basil-pasta?sample=1) | Pending | Pending | Pending | Unpublished |
| Lemon chickpea salad | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/chickpea-salad?sample=1) | Pending | Pending | Pending | Unpublished |
| Spinach scrambled eggs | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/spinach-eggs?sample=1) | Pending | Pending | Pending | Unpublished |
| Warm garlic chickpeas | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/garlic-chickpeas?sample=1) | Pending | Pending | Pending | Unpublished |
| Tomato and basil soup | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-soup?sample=1) | Pending | Pending | Pending | Unpublished |
| Lemon spinach rice | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/lemon-rice?sample=1) | Pending | Pending | Pending | Unpublished |
| Chicken and rice bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/chicken-rice?sample=1) | Pending | Pending | Pending | Unpublished |
| Warm potato and spinach bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/potato-spinach?sample=1) | Pending | Pending | Pending | Unpublished |
| Tomato basil toast | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-toast?sample=1) | Pending | Pending | Pending | Unpublished |
| Cucumber chickpea bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/cucumber-chickpea?sample=1) | Pending | Pending | Pending | Unpublished |

After both reviewers approve a specific corrected record, an administrator can update that record through the Supabase SQL editor, setting `allergens_complete`, `reviewed_by`, `second_reviewer`, `reviewed_at` and `verified`. Do not bulk-publish the drafts to populate results. Keep the source data and the deployed database consistent when applying corrections. The database requires different reviewer names for verified records, but the constraint cannot establish that a real review occurred.

To test the recommendation engine without publishing draft content, use `tests/backend.sql`. Its fixtures are temporary and the transaction ends in `ROLLBACK`.

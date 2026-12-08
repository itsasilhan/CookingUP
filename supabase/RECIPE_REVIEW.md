# Recipe publication review

On 8 December 2026, the project owner confirmed that Alikhan and Arys had checked and approved all ten recipes below. Migration `003_publish_reviewed_recipes.sql` records those reviewers and publishes the approved collection in production. The confirmation was supplied by the project owner; it is not an automated or dietitian certification.

Two different people must review each recipe before its publication. Review the complete recipe record in `assets/sample-recipes.json`, including structured `cooking_steps`, alongside the sample page. Check every ingredient and optional topping against the allergen tags, quantities, servings, dietary tags, preparation method and total time. Check raw-food cooking instructions where relevant. Check that the photo is clearly illustrative and does not imply extra ingredients are included. Product labels and cross-contact still require a final check by the cook.

Record corrections, both reviewers' names and the review date below. A blank allergen list is draft data, not a verified claim that the dish is allergen-free. Reviewers should record unresolved concerns and leave the recipe unpublished.

| Recipe | Sample page | Reviewer 1 | Reviewer 2 | Date | Corrections / decision |
| --- | --- | --- | --- | --- | --- |
| Tomato basil pasta | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-basil-pasta?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Lemon chickpea salad | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/chickpea-salad?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Spinach scrambled eggs | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/spinach-eggs?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Warm garlic chickpeas | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/garlic-chickpeas?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Tomato and basil soup | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-soup?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Lemon spinach rice | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/lemon-rice?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Chicken and rice bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/chicken-rice?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Warm potato and spinach bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/potato-spinach?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Tomato basil toast | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/tomato-toast?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |
| Cucumber chickpea bowl | [Inspect](https://itsasilhan.github.io/CookingUP/#/recipe/cucumber-chickpea?sample=1) | Alikhan | Arys | 2026-12-08 | Approved and published |

Future recipes still require approval by both reviewers before publication. An administrator records `allergens_complete`, `reviewed_by`, `second_reviewer`, `reviewed_at` and `verified` through the Supabase SQL editor. Keep the source data and the deployed database consistent when applying corrections. The database requires different reviewer names for verified records, but the constraint cannot establish that a real review occurred.

Use `tests/published-catalog.sql` to check ingredient ranking and filtering against the published collection. Use `tests/backend.sql` to check isolated fixtures and access rules. Both scripts roll back their QA users, preferences, events and temporary recipe-status changes.

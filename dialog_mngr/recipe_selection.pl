%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Basic rules for retrieving information about recipes from the recipe database	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
:- dynamic recipeCounter/1.

/**
 * currentRecipe(-RecipeID:atom)
 *
 * Retrieves the chosen recipe from memory (assumes that the last time a recipe is mentioned 
 * also is the user's choice).
 *
 * @RecipeID	An identifier for a recipe in the database of the form '1', '2', etc.
**/
% Project Assignment: Capability 2: Request a Recommendation
%
% Instruction: Add a definition for currentRecipe/1 here.
currentRecipe(RecipeID) :- memoryKeyValue('recipe', RecipeName), recipeName(RecipeID, RecipeName).

/**
 * ingredients(+RecipeID:atom, -IngredientList:list)
 *
 * Retrieves all ingredients for a recipe with identifier RecipeID from the recipe database
 * and returns these in a list in the output argument.
 *
 *
 * @RecipeID	An identifier for a recipe in the database.
 * @IngredientList
 *		A list containing all of the ingredients and their quantity.
**/
% Project Assignment: Capability 6: Filter by Number of Ingredients & Recipe Steps
%
% Instruction: Add a definition for ingredients/2 here.
ingredients(RecipeID, IngredientList) :-
    findall(Ingredient, ingredient(RecipeID, Ingredient), IngredientList).
    

ingredientsAndQuantity(RecipeID, IngredientList) :-
    findall(Ingredient, ingredientAndQuantity(RecipeID, Ingredient), IngredientList).


% Project Assignment: Capability 6: Filter by Number of Ingredients & Recipe Steps
%
% Instruction: Add a definition for nrOfIngredients(RecipeID, N) here.

nrOfIngredients(RecipeID, N) :-
    ingredients(RecipeID, IngredientList),
    length(IngredientList, N). 

/**
 * steps(+RecipeID:atom, -StepList:list)
 *
 * Retrieves the instruction steps for a recipe from the recipe database.
 *
 * @StepList	A list containing all of the instruction steps of the recipe in memory.
**/
% Project Assignment: Capability 6: Filter by Number of Ingredients & Recipe Steps
%
% Instruction: Add a definition for steps/2 here.
steps(RecipeID, StepList) :-
    findall(StepDescription, step(RecipeID, _, StepDescription), StepList).


% Project Assignment: Capability 6: Filter by Number of Ingredients & Recipe Steps
%
% Instruction: Add a definition for nrOfSteps(RecipeID, N) here.
nrOfSteps(RecipeID, N) :-
    steps(RecipeID, StepList),
    length(StepList, N).
    
diet(RecipeID, Restriction) :-
    findall(Ingredient, ingredient(RecipeID, Ingredient), IngredientList),
    ingredientsMeetDiet(IngredientList, Restriction).

% Base case: An empty ingredient list satisfies any restriction.
%ingredientsMeetDiet([], _).

% Recursive case: Check that the current ingredient satisfies the restriction.
%ingredientsMeetDiet([Ingredient | Rest], Restriction) :-
%    typeIngredient(Ingredient, Restriction),
%    ingredientsMeetDiet(Rest, Restriction).



/**
 * recipeIDs(-RecipeIDs:list)
 *
 * Retrieves all recipe IDs from the recipe database.
 *
 * @RecipesIDs	A list of recipe identifiers.
**/
% Project Assignment: Capability 2: Request a Recommendation
%
% Instruction: Add a definition for recipeIDs/1 here.
recipeIDs(RecipeIDs) :-
    findall(RecipeID, recipeID(RecipeID), RecipeIDs).



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Rules for retrieving only those recipes from the database that satisfy all requests	%%%
%%%											%%%
%%% The idea is that the recipesFiltered(RecipeIDs) retrieves all recipes that satisfy 	%%%
%%% the requests a user has made. That is, only those recipes are retrieved that have 	%%%
%%% all the features asked for.								%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

/**
 * recipesFiltered(-RecipesIDs:list)
 *
 * Retrieves all identifiers of recipes that meet the requests a user has made (the user's 
 * preferences, constraints, etc. such as cuisine='southern-american'). Retrieves all these 
 * requests from the agent's conversational memory and applies these requests as filters to 
 * the recipes in the database. If there are no filters to apply, identifiers for all 
 * recipes in the database are returned.
 *
 * @RecipeIDs	A list of identifiers of recipes that meet all user requests stored in the
 * 		agent's conversational memory.
**/
% Project Assignment: Capability 2: Request a Recommendation
recipeIDs(RecipeIDs) :- setof(RecipeID, recipeID(RecipeID), RecipeIDs).

%
% recipesFilteredNew(-RecipeIDs):
% retrieves all recipes that are filtered with the currently active feature selections 
% this is done by retrieving all recipes and the memory, filtering the memory by feature selection parameters
% and then recursively filter all recipes on the filters.
recipesFiltered(RecipeIDs) :-
	recipeIDs(RecipeIDsAll),
	filters_from_memory(Filters),
	recipesFiltered(RecipeIDsAll, Filters, RecipeIDsFiltered),
	list_to_set(RecipeIDsFiltered, RecipeIDs).


/**
 * recipesFiltered(+RecipeIDs:list, +Filters:list, -RecipeIDsFiltered:list)
 *
 * Given a list of recipe identifiers RecipeIDs, returns the identifiers in that list that
 * meet the constraints in the list of Filters provided in the output argument 
 * RecipeIDsFiltered.
 *
 * @RecipeIDs	A list of recipe identifiers.
 * @Filters	A list of filters or constraints of the form 'Feature=Value'.
 * @RecipeIDsFiltered
 *		A list of identifiers of recipes that match with all the filters.
**/
% Project Assignment: Capability 2: Request a Recommendation
%
% Recursively go through all user provided features to find those recipes that satisfy all
% of these features.  
recipesFiltered(RecipeIDs, [], RecipeIDs).


% Project Assignment: Capability 5: Filter Recipes by Ingredients
recipesFiltered(RecipeIDsIn, [ ParamName = Value | Filters], RemainingRecipeIDs) :-
	applyFilterCheck(ParamName, Value, RecipeIDsIn, RecipeIDsOut),
	recipesFiltered(RecipeIDsOut, Filters, RemainingRecipeIDs).


/**
 * recipesFiltered(+RecipeIDsIn:list, +Filters:list, -RecipeIDsOut:list)
 *
 * Recursively filters a list of recipe identifiers based on user-provided constraints.
 * It applies all filters specified in the `Filters` list to the input `RecipeIDsIn`
 * and returns a new list `RecipeIDsOut` containing only the recipes that meet all criteria.
 *
 * @param RecipeIDsIn   The initial list of recipe identifiers before applying filters.
 * @param Filters       A list of filtering conditions, formatted as `Feature=Value`.
 *                      Example: ['nrOfSteps'=10, 'cuisine'='Italian']
 * @param RecipeIDsOut  The final list of filtered recipe identifiers that satisfy all constraints.
 *
 * Example usage:
 * ?- recipesFiltered(['1', '2', '3', '4'], ['nrOfSteps'=10], FilteredRecipes).
 *    FilteredRecipes = ['1', '3'].   % Only recipes with ≤10 steps remain
 **/

% Apply the first filter, then proceed with the remaining filters
recipesFiltered(RecipeIDsIn, [ParamName=Value | Filters], RecipeIDsOut) :-
    applyFilterCheck(ParamName, Value, RecipeIDsIn, RecipeIDsFiltered),
    recipesFiltered(RecipeIDsFiltered, Filters, RecipeIDsOut).

/**
 * applyFilter(+ParamName, +Value, +RecipeIDs, -FilteredRecipes)
 *
 * Filters the recipes provided as input using the (Key) feature with associated value and
 * returns the recipes that satisfy the feature as output.
 *
 * @ParamName	A parameter name referring to a feature that the recipes should have.
 * @Value	The associated value of the feature (parameter name).
 * @RecipeIDs	The recipes that need to be filtered.
 * @FilteredRecipes The recipes that have the required feature.
**/
applyFilterCheck(ParamName, Value, RecipeIDsIn, RecipeIDsOut) :-
	is_list(Value), [H | T] = Value,
	applyFilter(ParamName, H, RecipeIDsIn, RecipeIDsOut),
	applyFilterCheck(ParamName, T, RecipeIDsIn, RecipeIDsOut).
applyFilterCheck(_, [], RecipeIDsIn, RecipeIDsIn).
	
applyFilterCheck(ParamName, Value, RecipeIDsIn, RecipeIDsOut) :-
	not(is_list(Value)),
	applyFilter(ParamName, Value, RecipeIDsIn, RecipeIDsOut).

%%%
% Apply filter checking that a recipe is from a particular cuisine.
%
% Project Assignment: Capability 5: Filter Recipes by Ingredients
%
applyFilter('cuisine', Cuisine, RecipeIDsIn, RecipeIDsOut) :-
	findall(RecipeID, (member(RecipeID, RecipeIDsIn), cuisine(RecipeID, Cuisine)), RecipeIDsOut).


%%% 
% Apply filter that excludes recipes that are of a particular cuisine.
% Example: the user wants recipes that are NOT Japanese.
%
% Project Assignment: Capability 8: Filter Recipes by Excluding Features
%
% Instruction: Add a clause for 
%		applyFilter('excludecuisine', Ingredient, RecipeIDsIn, RecipeIDsOut)
applyFilter('excludecuisine', ExcludedCuisine, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, (member(RecipeID, RecipeIDsIn), not(cuisine(RecipeID, ExcludedCuisine))), RecipeIDsOut).



%%%
%
% Project Assignment: Capability 7: Filter on Dietary Restrictions
%
% Instruction: Add a clause for 
%		applyFilter('dietaryrestriction', Restriction, RecipeIDsIn, RecipeIDsOut)
% Apply filter to check dietary restrictions on recipes.
applyFilter('dietaryRestriction', Restriction, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, (member(RecipeID, RecipeIDsIn), diet(RecipeID, Restriction)), RecipeIDsOut).



%%% 
% Apply filter that excludes recipes that have a dietary restriction.
% Example: the user wants recipes that are NOT vegan.
%
% Project Assignment: Capability 8: Filter Recipes by Excluding Features
%
% Instruction: Add a clause for 
%		applyFilter('excludedietaryrestriction', Ingredient, RecipeIDsIn, RecipeIDsOut)
applyFilter('excludedietaryrestriction', Restriction, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, (member(RecipeID, RecipeIDsIn), not(diet(RecipeID, Restriction))), RecipeIDsOut).



% Project Assignment: Capability 7: Filter on Dietary Restrictions
%
% Instruction: Add a clause for the helper predicate diet(RecipeID, DietaryRestriction).
% Checks if a recipe meets a given dietary restriction.
diet(RecipeID, DietaryRestriction) :-
    findall(Ingredient, ingredient(RecipeID, Ingredient), IngredientList),
    ingredientsMeetDiet(IngredientList, DietaryRestriction).


% Project Assignment: Capability 7: Filter on Dietary Restrictions
%
% Instruction: Define a base and recursive clause for the helper predicate
% 		ingredientsMeetDiet(IngredientList, DietaryRestriction).

%An empty list trivially satisfies any dietary restriction, so this clause should succeed:
ingredientsMeetDiet([], _).

ingredientsMeetDiet([Ingredient | Rest], DietaryRestriction) :-
    typeIngredient(Ingredient, DietaryRestriction),
    ingredientsMeetDiet(Rest, DietaryRestriction).

%%%
% Apply filter to filter for easy recipes.
% A recipe is easy when:
% - they can be made within 45 minutes,
% - have less than 18 steps, and
% - less than 15 ingredients.

applyFilter('easyKeyWord', "easy", RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn),
             time(RecipeID, Duration), Duration =< 45,
             nrOfSteps(RecipeID, Steps), Steps < 18,
             nrOfIngredients(RecipeID, Ingredients), Ingredients < 15),
            RecipeIDsOut).
            
applyFilter('easyKeyWord', "easy.", RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn),
             time(RecipeID, Duration), Duration =< 45,
             nrOfSteps(RecipeID, Steps), Steps < 18,
             nrOfIngredients(RecipeID, Ingredients), Ingredients < 15),
            RecipeIDsOut).



%%%
% Apply filter checking that a recipe uses a specific ingredient (included in the ingredient list)
%
% Project Assignment: Capability 5: Filter Recipes by Ingredients
%
% Instruction: Add a clause for 
%		applyFilter('ingredient', Ingredient, RecipeIDsIn, RecipeIDsOut)
applyFilter('ingredient', Ingredient, RecipeIDsIn, RecipeIDsOut) :-
	findall(RecipeID, (member(RecipeID, RecipeIDsIn), ingredient(RecipeID, Ingredient)), RecipeIDsOut).



applyFilter('excludeingredient', Ingredient, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, 
            (member(RecipeID, RecipeIDsIn), 
             \+ ingredient(RecipeID, Ingredient)),  % Exclude recipes that have the ingredient
            RecipeIDsOut).



%%%
% Apply filter checking that a recipe uses an ingredient type.
%
% Project Assignment: Capability 5: Filter Recipes by Ingredients
%
% Instruction: Add a clause for 
%		applyFilter('ingredienttype', IngredientType, RecipeIDsIn, RecipeIDsOut)
applyFilter('ingredienttype', IngredientType, RecipeIDsIn, RecipeIDsOut) :-
	findall(RecipeID, (member(RecipeID, RecipeIDsIn), hasIngredient(RecipeID, IngredientType)), RecipeIDsOut).


%%% 
% Apply filter that excludes recipes that use a specific ingredient type.
% Example: the user wants recipes that do NOT include the ingredient pasta.
%
% Project Assignment: Capability 8: Filter Recipes by Excluding Features
%
% Instruction: Add a clause for 
%		applyFilter('excludeingredienttype', Ingredient, RecipeIDsIn, RecipeIDsOut)
applyFilter('excludeingredienttype', Ingredient, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, (member(RecipeID, RecipeIDsIn), not(ingredient(RecipeID, Ingredient))), RecipeIDsOut).



%%%
% Apply a filter on meal type (e.g., breakfast).
applyFilter('mealType', MealType, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, 
            (member(RecipeID, RecipeIDsIn), mealType(RecipeID, MealType)), 
            RecipeIDsOut).
		
%%% 
%
% Project Assignment: Capability 6: Filter Recipes on Number of Ingredients
%
% Instruction: Add a clause for 
%		applyFilter('nrOfIngredients', Value, RecipeIDsIn, RecipeIDsOut)

applyFilter('nrOfIngredients', MaxIngredients, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn), 
             nrOfIngredients(RecipeID, N), 
             N =< MaxIngredients),
            RecipeIDsOut).


%%% 
% Apply filter to filter recipes on maximum number of recipe instruction steps.
%
% Project Assignment: Capability 6: Filter Recipes on Number of Recipe Steps
%
% Instruction: Add a clause for 
%		applyFilter('nrOfSteps', Value, RecipeIDsIn, RecipeIDsOut)
%%%
applyFilter('nrOfSteps', MaxSteps, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn), 
             nrOfSteps(RecipeID, N), 
             N =< MaxSteps),
            RecipeIDsOut).

applyFilter('nrOfSteps', Value, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID, 
            (member(RecipeID, RecipeIDsIn), 
             nrOfSteps(RecipeID, Steps), 
             Steps =< MaxSteps), 
            RecipeIDsOut).

%%% 
% Apply filter to filter recipes on maximum duration.
%
% Project Assignment: Capability 6: Filter Recipes on Duration
%
% Instruction: Add a clause for 
%		applyFilter('duration', MaxMinutes, RecipeIDsIn, RecipeIDsOut)
%%%

applyFilter('duration', MaxMinutes, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn), 
             time(RecipeID, Duration), 
             Duration =< MaxMinutes),
            RecipeIDsOut).


%%%
% Apply filter to select recipes that can be made fast (meaning e.g. under 30 minutes).
%%%
% Apply filter to select recipes that can be made fast (meaning e.g., under 30 minutes).
%
applyFilter('duration', "fast", RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn),
             time(RecipeID, Duration),
             Duration =< 45),
            RecipeIDsOut).


%%%
% Apply filter to filter on number of servings.
%
% Project Assignment: Capability 6: Filter Recipes on Number of Servings
%
% Instruction: Add a clause for 
%		applyFilter('servings', Value, RecipeIDsIn, RecipeIDsOut)

applyFilter('servings', MinServings, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn),
             servings(RecipeID, Servings),
             Servings >= MinServings),
            RecipeIDsOut).


%%%
% Apply filter to filter recipes on their tags.
% Example: the user wants to filter on "pizza" dishes (recipes that have the "pizza" tag).
% Check out the tart/2 predicate in the recipe database file.

%%%
% Apply filter to filter recipes on their tags.
%
applyFilter('tag', Tag, RecipeIDsIn, RecipeIDsOut) :-
    findall(RecipeID,
            (member(RecipeID, RecipeIDsIn),
             tag(RecipeID, Tag)),
            RecipeIDsOut).
%%%%%%%
% Helper functions for passing recipesFiltered info to webserver
get_recipe_names(RecipeIds, RecipeNames) :-
    findall(RecipeName, (member(RecipeId, RecipeIds), recipeName(RecipeId, RecipeName)), RecipeNames).

get_recipe_pictures(RecipeIds, Pictures) :-
    findall(Picture, (member(RecipeId, RecipeIds), picture(RecipeId, Picture)), Pictures).

get_recipe_times(RecipeIds, Times) :-
    findall(Time, (member(RecipeId, RecipeIds), time(RecipeId, Time)), Times).

get_recipe_servings(RecipeIds, Servings) :-
    findall(ServingsCount, (member(RecipeId, RecipeIds), servings(RecipeId, ServingsCount)), Servings).

create_recipes_list([], [], [], [], [], []).
create_recipes_list([Id | RestIds], [Name | RestNames], [Picture | RestPictures], [Time | RestTimes], [Servings | RestServings],
                    [recipe(Id, Name, Picture, Time, Servings) | RestRecipes]) :-
    create_recipes_list(RestIds, RestNames, RestPictures, RestTimes, RestServings, RestRecipes).

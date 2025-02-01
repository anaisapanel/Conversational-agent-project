%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Responses when a flag has been set for a button.					%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% responses for NEW dialog agent 		   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

flagResponse('mic', 'Please press Start first') :- flag('mic'), waitingForEvent('start').
flagResponse('mic', 'I am already listening') :-
	flag('mic'), listening.
% We might have just stopped listening but still waiting for results from intention
% detection; so case above does not apply but we still need user to be patient. Order of
% these rules therefore is also important.
%flagResponse('mic', 'Wait a second') :-
%	flag('mic'), waitingForEvent('IntentDetectionDone'). % WAIT A SECOND BUG
flagResponse('mic', "Please, I'm talking") :-
	flag('mic'), talking.
flagResponse('mic', 'Not available right now') :- flag('mic'), not(waitingForEvent(_)).
% In all other cases, flags generate an 'empty' response.
flagResponse(_, '').



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Text generator that generates something to say from scripted text and phrases for 	%%%
%%% intents that the agent will generate (use).						%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

/**
 * text(+Intent:atom, -Txt:string)
 *
 * Generates a string expression for an agent intent label.
 *
 * @Intent	Intent label.
 * @Txt		Textual response for agent to perform intent.
**/

/**
 * text(+PatternID:atom, +Intent:atom, -Txt:string)
 *
 * Generates a string expression for an agent intent in the context of an active pattern.
 *
 * @PatternID	A pattern identifier, must be at top level (see generator below).
 * @Intent	Intent label.
 * @Txt		Textual response for agent to perform intent.
**/
:- dynamic text/2, text/3.

% Text generator that takes dialog context into account.
% We use top level dialog context, e.g.:
% - greeting (c10)
% - recipe selection (a50recipeSelect)
% - recipe choice confirmation (a50recipeConfirm)
% - closing (c40)
text_generator(Intent, SelectedText) :-
	currentTopLevel(PatternId),
	findall(Text, text(PatternId, Intent, Text), Texts),
	random_select(SelectedText, Texts, _).

% Text generator that does not take dialog context into account.
text_generator(Intent, SelectedText) :-
	findall(Text, text(Intent, Text), Texts), random_select(SelectedText, Texts, _).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Scripted text and phrases for ** GENERIC ** intents (sorted on intent name)		%%%
%%% Text is only provided for those intents that the agent will generate (use). 	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intent: appreciationReceipt
text(appreciationReceipt, "You're welcome!").
text(appreciationReceipt, "No problem!").
text(appreciationReceipt, "Glad to help!").
text(appreciationReceipt, "Happy to assist!").


% Intent: contextMismatch(Intent)

text(a50recipeSelect, contextMismatch(Intent), Txt) :-
    recipesFiltered(Recipes), length(Recipes, L), L > 0,
    convertIntent(Intent, IntentString),
    string_concat("I'm not sure I got what you said. ", IntentString, Txt1),
    string_concat(Txt1, ", but I was expecting you to add or remove recipe preferences.", Txt).

text(a50recipeConfirm, contextMismatch(Intent), Txt) :-
    convertIntent(Intent, IntentString),
    string_concat("I'm not sure I understood you. ", IntentString, Txt1),
    string_concat(Txt1, ", but I was expecting you to confirm or decline the recipe.", Txt).


text(contextMismatch(greeting), "I wasn't expecting a greeting right now. Could you let me know which recipe you are looking for?").

text(contextMismatch(requestDuration), "I wasn't expecting a question about cooking time here. Are you looking for a recipe with a specific duration?").

text(c10, greetingFallback(Intent), Txt) :-
    convertIntent(Intent, IntentString),
    string_concat("I'm not sure I understood that. ", IntentString, Txt1),
    string_concat(Txt1, ", but I was expecting a greeting or introduction.", Txt).


% Intent: describeCapability

text(c30, describeCapability, "I can assist with recipe selection, filtering by ingredients or dietary needs, and provide step-by-step guidance.").
text(c30, describeCapability, "I help you find recipes, set preferences, and guide you through cooking. What do you need help with?").



% Intent: farewell
text(c43, farewell, "Goodbye! Have a nice day.").
text(c43, farewell, "See you later!").
text(c43, farewell, "Take care! Bye for now.").
text(c43, farewell, "Enjoy your cooking adventure! Goodbye!").
% Restart acknowledgment
text(restart, "Okay, let's start from the beginning!").

% Intent: greeting
text(greeting, "Hi there!").

% Intent: paraphraseRequest
text(paraphraseRequest, "Sorry, I didn't catch that. Could you clarify your request?").


% Intent: selfIdentification (for self-identification of the agent)
% Response for the 'greeting' intent
text(selfIdentification, Txt) :-
    agentName(Name),
    string_concat("My name is ", Name, Txt).



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Scripted text and phrases for ** DOMAIN SPECIFIC ** intents (sorted on intent name)	%%%
%%% Text is only provided for those intents that the agent will generate (use). 	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intent: ackFilter (acknowledge filters added; there are recipes that satisfy all filters)
text(ackFilter, Txt) :-
	not(recipesFiltered([])),
	getParamsPatternInitiatingIntent(user, addFilter, Params),
	filters_to_text(Params, TxtPart2),
	string_concat("Here are recipes that ", TxtPart2, Txt1),
	string_concat(Txt1, ". Anything else I should add?", Txt).

% Intent: featureInquiry
text(featureInquiry, "What kind of recipe would you like?") :-
    recipesFiltered(Recipes),
    length(Recipes, Count),
    Count > 800.

text(featureInquiry, "What other preference would you like to add?") :-
    recipesFiltered(Recipes),
    length(Recipes, Count),
    Count > 15, Count =< 800,
    \+ memoryKeyValue('show', 'true'). 

text(featureInquiry, "There are no recipes, please remove more requirements.") :-
    recipesFiltered([]).

text(featureInquiry, "Here are some recipes that fit your requirements.") :-
    recipesFiltered(Recipes),
    length(Recipes, Count),
    (Count =< 15, Count > 0) ; memoryKeyValue('show', 'true').

% Intent: featureRemovalRequest
text(featureRemovalRequest, "Can you have a look again and remove one of your recipe requirements?").

% Intent: noRecipesLeft
text(noRecipesLeft, "I added your request but I could not find a recipe that matches all of your preferences. Please remove a filter.") :-
    recipesFiltered([]).
    
% Intent: pictureGranted
text(pictureGranted, "Here is a list of recipes that you can choose from.").

% Intent: pictureNotGranted
text(pictureNotGranted, "Sorry, there are still too many recipes left to show them all. Please add more preferences.").

% Intent: recipeChoiceReceipt (acknowledge user's choice of recipe)
text(recipeChoiceReceipt, Txt) :-
    currentRecipe(RecipeID),                
    recipeName(RecipeID, RecipeName),
    string_concat(RecipeName, " is a great choice", Txt).

% Intent: recommend (a recipe)
text(recommend, Txt) :-
    currentRecipe(RecipeID),                
    recipeName(RecipeID, RecipeName),
    string_concat("What about ", RecipeName, Txt).


% Intent: recipeCheck
text(a50recipeConfirm, recipeCheck, Txt) :-
    currentRecipe(RecipeID),
    recipeName(RecipeID, RecipeName),
    string_concat("Can you confirm that ", RecipeName, Txt1),
    string_concat(Txt1, " is the recipe you would like to cook?", Txt).

text(a50recipeConfirm, confirmReceipt, "Great! Let's proceed.").

text(a50recipeConfirm, disconfirmReceipt, "That is unfortunate. Let's choose a different recipe.").


% Intent: specifyGoal (asking a user about recipe features they are looking for)
text(specifyGoal, "What recipe would you like to make?").

text(describeCapability, "I am your recipe assistant! I can help you browse, select, and confirm recipes, provide cooking instructions, list ingredients, and answer questions related to your chosen recipe. What would you like me to do for you?").


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%% Exclusion Filtering %%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% Intent: excludeCuisine
text(excludeCuisine, Txt) :-
    format(string(Txt), "I have removed recipes from the ~w cuisine.", [Cuisine]).

% Intent: excludeDietaryRestriction
text(excludeDietaryRestriction, Txt) :-
    format(string(Txt), "I have removed all ~w recipes.", [Restriction]).

% Intent: excludeIngredient
text(excludeIngredient, Txt) :-
    format(string(Txt), "I have removed recipes that contain ~w.", [Ingredient]).

% Intent: excludeIngredientType
text(excludeIngredientType, Txt) :-
    format(string(Txt), "I have removed recipes that contain any ~w.", [IngredientType]).



%Convert intent
% Intent strings for out-of-context responses and capability descriptions
convertIntent(appreciation, "You were expressing appreciation").
convertIntent(checkCapability, "You asked what I can do for you").
convertIntent(greeting, "You were saying Hi").
convertIntent(requestRecommendation, "You were asking me to pick a recipe for you").
convertIntent(recipeRequest, "You were asking for a specific recipe").
convertIntent(confirmation, "You were trying to confirm a recipe").
convertIntent(disconfirmation, "You expressed that you did not like the current recipe").
convertIntent(deleteFilterValue, "You were asking to remove a recipe requirement").
convertIntent(addFilter, "You wanted to add recipe filters").



text(clearMemory, ".").

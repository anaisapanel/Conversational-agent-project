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

text(appreciationReceipt, "You are welcome!").
% Intent: contextMismatch(Intent)
text(contextMismatch,"I am sorry, I am not sure what that means. Would you like to please clarify it?").

% Intent: describeCapability

text(describeCapability,"I can help you with finding recipies, adjusting to your preferences of diet and guiding you through the cooking process.").
% Intent: farewell

text(farewell, "I'm glad you liked the recipe. Have a wonderful time cooking!").

% Intent: greeting
text(greeting, "Hello there!").


% Intent: paraphraseRequest
text(paraphraseRequest, "Would you please rephrase this?").

% Intent: selfIdentification (for self-identification of the agent)
text(selfIdentification, Txt) :-
    agentName(Name),  % Query the agent's name from the database
    string_concat("My name is ", Name, Txt).  % Concatenate the response with the agent's name

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Scripted text and phrases for ** DOMAIN SPECIFIC ** intents (sorted on intent name)	%%%
%%% Text is only provided for those intents that the agent will generate (use). 	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intent: ackFilter (acknowledge filters added; there are recipes that satisfy all filters)

% Acknowledges the filters and confirms recipes are available.
text(ackFilter, Txt) :-
    not(recipesFiltered([])),                                   % Ensure recipes remain after filtering.
    getParamsPatternInitiatingIntent(user, addFilter, Params), % Get the filters requested by the user.
    filters_to_text(Params, TxtPart2),                         % Convert filters to text.
    string_concat("Here are recipes that ", TxtPart2, Txt1),   % Construct the first part of the response.
    string_concat(Txt1, ". Anything else I should add?", Txt). % Final response text.

% Intent: featureInquiry
% Rule 1: Large number of recipes (>800)
text(featureInquiry, "What kind of recipe would you like?") :-
    recipesFiltered(Recipes),
    length(Recipes, N),
    N > 800.

% Rule 2: Moderate number of recipes (16–800)
text(featureInquiry, "What other preference would you like to add?") :-
    recipesFiltered(Recipes),
    length(Recipes, N),
    N > 15, N =< 800,
    \+ memory([show=true]).

% Rule 3: No recipes left (0)
text(featureInquiry, "There are no recipes, please remove more requirements.") :-
    recipesFiltered(Recipes),
    length(Recipes, 0).

% Rule 4: Small number of recipes (<16) or show=true
text(featureInquiry, "Here are some recipes that fit your requirements.") :-
    recipesFiltered(Recipes),
    length(Recipes, N),
    (N > 0, N < 16 ; memory([show=true])). 


% Intent: featureRemovalRequest

text(featureRemovalRequest, "Can you have a look again and remove one of your recipe requirements?").

% Intent: noRecipesLeft

text(noRecipesLeft, "I added your request but I could not find a recipe that matches all of your preferences. Please remove a filter.") :-
    recipesFiltered([]).

% Intent: pictureGranted

text(pictureGranted, "OK. Here is a list of recipes that you can choose from.").

% Intent: pictureNotGranted

text(pictureNotGranted, "Sorry, there are still too many recipes left to show them all. Please add more preferences.").

% Intent: recipeChoiceReceipt (acknowledge user's choice of recipe)

text(recipeChoiceReceipt, Txt):- currentRecipe(Recipe), string_concat(Recipe, "is a great choice",Txt).

% Intent: recommend (a recipe)

text(recommend, Txt) :-
    currentRecipe(RecipeID),                
    recipeName(RecipeID, RecipeName),
    string_concat("What about ", RecipeName, Txt).

% Intent: recipeCheck

text(recipeCheck, Txt) :-
    currentRecipe(RecipeID),
    recipe(RecipeID, RecipeName, _,_),
    string_concat("Would you like to cook ", RecipeName, Txt1),
    string_concat(Txt1, "? Let me know!", Txt).

% Intent: specifyGoal (asking a user about recipe features they are looking for)

text(specifyGoal, "What recipe would you like to make?").


text(clearMemory, ".").

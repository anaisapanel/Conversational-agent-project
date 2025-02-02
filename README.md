# Tony Macaroni Conversational Agent
## NOTEs:
- **use of NLU and whisper, instead of dialogflow. Also changes made in Whisper to make it understand better.** 
- **Everything in one branch(mainbranch is for submission), intead of 3**
## Overview
Tony Macaroni is an advanced conversational agent designed to assist users in discovering and selecting recipes tailored to their preferences. It utilizes Natural Language Understanding (NLU) to process user input dynamically and provides recipe recommendations based on user-defined criteria such as ingredients, cuisine, dietary restrictions, and more. 

## Features

### Recipe Filtering and Recommendations
- **Ingredient Filtering**: Users can specify desired or undesired ingredients (e.g., "Find me a recipe with chicken" or "Without onions").
- **Cuisine-Based Selection**: Users can request recipes from specific cuisines (e.g., "Show me Italian dishes").
- **Dietary Preferences**: Supports filtering by dietary needs (e.g., "Find me a vegan meal").
- **Exclusion Filtering**: While the agent supports inclusion filtering seamlessly, exclusion filtering does not function correctly.
- **Ingredient Type Filtering**: Enables filtering by broader categories (e.g., "No dairy products").
- **Adaptive Filtering**: If there are more than 100 results, the agent prompts the user to apply more filters. If 100 or fewer recipes remain, it switches pages and presents all available options.
- **Specific Recipe Search**: Users can request a specific recipe by name, though the name must match exactly as stored in the database.

### Interaction and User Experience
- **Context-Aware Conversations**: Dynamically adjusts responses based on user input and prevents irrelevant greetings when not expected.
- **Self-Identification**: The agent can describe its capabilities when asked.
- **Dynamic Fallbacks**: Provides meaningful responses when faced with unexpected inputs (e.g., if greeted when not expecting a greeting).
- **Step-by-Step Cooking Assistance**: Offers structured, interactive cooking guidance.
- **Restart Option**: Users can restart the conversation at the final selection stage by saying "Restart," which resets the session.
- **Pleasant Toast Messages**: The agent provides helpful notifications, including reminders to greet the agent at the beginning.
- **Speaking Indicator**: Displays waiting messages when the agent is processing a request.
- **Loading Animations**: Animations appear when retrieving recipe results to enhance the user experience.

### Technical Features
- **Intent & Slot Classification**: Utilizes a transformer-based model (BERT) to classify user intents and extract relevant information.
- **Ontology-Driven Filtering**: Implements structured ontology rules for recipe selection.
- **Negation Handling**: Recognizes negation words like "not" or "without" to refine filtering requests.
- **Proactive Query Refinement**: If an initial request lacks specificity, the agent prompts users to refine search criteria.
- **Real-Time Filtering Adjustments**: Users can modify filters dynamically during conversation without restarting the session.
- **Efficient Query Handling**: If no matching recipes are found, the agent suggests modifications instead of returning empty results.
- **Multimodal Interaction**: Supports both text-based and voice-based input for accessibility.

## Recipes with YouTube Videos
The following recipes have an associated YouTube video for additional guidance:
- Crispy Pork Spring Rolls
- Mapu Tofu
- Crispy Sausage Peanut Noodles
- Ben's Flatbreads
- Peanut Chicken Salad
- Lazy Butter Chicken
- Crispy Mushroom Pancakes
- Sardine Spaghetti
- Crispy Tofu Bites
- Crepes
- Crispy Pizza Baguettes
- Vegan Caesar Salad
- Crispy Chilli Tofu
- The Ultimate Falafel Burger
- Jerk Lentils and Roti
- Sambal Sprouts
- Espresso Martini Brownies
- Pepperoni Pizza Pasta

## How It Works
1. **Greeting**: The user must greet the agent to begin the conversation.
2. **Recipe Selection**: The agent prompts the user to define their preferences.
3. **Filtering Process**: The agent refines results based on the specified criteria.
4. **Displaying Recipes**: If fewer than 100 recipes remain, the agent shows all available options. If more than 100 remain, the agent asks for further filtering.
5. **Cooking Assistance**: Once a recipe is selected, the agent provides structured, step-by-step cooking guidance.
6. **Restart Option**: At the end of a selection, users can restart the conversation by saying "Restart."

## Limitations & Future Improvements
- **Exclusion Filtering Issues**: Exclusion-based filtering does not work correctly.
- **Exact Recipe Name Matching**: The agent requires exact recipe names to retrieve specific dishes.
- **Response Time Optimization**: Future updates will focus on reducing processing time.
- **Enhanced NLP Capabilities**: Future iterations will incorporate more advanced NLP techniques for improved intent classification and filtering accuracy.

Tony Macaroni is designed to enhance the recipe selection experience through dynamic filtering and interactive guidance. By continuously improving its natural language processing capabilities and expanding its features, it aims to become a more personalized and efficient tool for culinary exploration.

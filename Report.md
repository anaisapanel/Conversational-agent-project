# Title 

### Group M5

### Members:

Snigdha Sharma ssh378 s.sharma7@student.vu.nl  
Hanna Miranovich hmi103 h.s.miranovich@student.vu.nl  
Mohamed Marghich mma759 m.marghich@student.vu.nl  
Hamza el Otmani hot201 h.el.otmani2@student.vu.nl  
Yahya Addahmani yad202 y.addahmani@student.vu.nl  
Hamza el Bouazzati hbo226 h.el.bouazzati@studen.vu.nl


## How the Conversational Agent Works

The conversational agent is designed to assist users in discovering and selecting recipes tailored to their preferences. It supports various filtering options, such as dietary restrictions, ingredient exclusions, and cuisine preferences, while also providing structured cooking instructions to enhance user experience. The agent interacts dynamically with users, ensuring an intuitive and adaptable flow.

### Key Features

- Recipe Recommendations: The agent retrieves and suggests recipes that align with user preferences, such as vegetarian, gluten-free, or specific cuisines like Italian or Indian.
- Customizable Filters: Users can refine their search dynamically by applying or removing filters, either through voice commands (e.g., “Find me a vegan recipe without mushrooms”) or via a graphical interface.
- Step-by-Step Cooking Assistance: Once a recipe is selected, the agent provides detailed, structured cooking instructions. Users can navigate through the steps using voice commands or manual input, ensuring accessibility for different interaction styles.
- Context-Aware Adaptability: The agent dynamically adjusts its interaction flow based on whether the user interacts via text or voice, ensuring seamless engagement and usability.

### Conversational Flow

The agent follows a structured interaction model that breaks down the conversation into key stages, including intent recognition, slot filling, and database queries. Each interaction is designed to guide users efficiently toward selecting and preparing a recipe.

When a user makes a request, such as specifying dietary preferences or excluding certain ingredients, the agent processes the intent behind the request and extracts necessary details. The system then queries the recipe database and returns a list of recipes that match the user’s criteria.

If additional refinement is needed, the agent engages in a follow-up conversation, prompting users to specify further constraints, such as selecting a meal type or confirming ingredient exclusions. Once a user finalizes their choice, the agent transitions into instructional mode, where it provides clear, step-by-step cooking guidance. Users can move through the instructions via voice commands such as “Next Step” or by manually navigating through the interface.

Throughout the conversation, the agent remains adaptive, responding to user inquiries, providing clarifications, and adjusting its recommendations dynamically. This ensures a personalized and effective user experience.

#### Example Use Cases

A user seeking a gluten-free dessert can request recommendations from the agent. The system processes the request, applies the necessary filters, and presents relevant dessert options. Users can further refine their selection by excluding additional ingredients or specifying a preferred cooking method.

If a user wishes to avoid a specific ingredient, such as garlic, they can specify their preference. The agent then filters out recipes containing garlic and provides suitable alternatives. Users can continue refining their choices before transitioning to guided cooking assistance.

During the cooking process, the agent provides structured, easy-to-follow instructions. Users can navigate these instructions either through voice commands or by manually advancing through the steps, ensuring convenience and accessibility for different interaction styles.

### Technical Flow

The agent’s backend architecture is designed to recognize user intents and dynamically filter recipe selections. Upon receiving a user request, the system first determines the user’s intent (e.g., finding a recipe, setting dietary preferences, or excluding ingredients). It then extracts essential slot values, such as cuisine type, dietary restrictions, or ingredient exclusions, before querying the database for relevant recipes.

Once the system retrieves a set of matching recipes, it applies additional filtering logic to refine the results further. If a request lacks specificity, the agent proactively prompts the user for more details to generate a more accurate recommendation. If no recipes fit the initial criteria, the system suggests adjusting certain filters to broaden the available options, enhancing flexibility in the recommendation process.

This structured and adaptive approach allows the agent to process real-time user input efficiently, refine search results dynamically, and maintain a seamless conversational experience throughout the interaction.

## Intent and Slot Classifier

### Intent and Slot Classifier Mechanism

The intent and slot classifier utilizes a transformer-based architecture, specifically BERT, to process user input. Intent classification determines the overarching purpose of a query, such as "find_recipe," while slot filling extracts specific details like "cuisine: Japanese" or "mealType: lunch." 

During training, the model learns two parallel tasks: predicting the intent at the sentence level and identifying token-level slot tags using the BIO (Beginning, Inside, Outside) labeling format. The model processes tokenized text and encoded labels through a forward pass, updating embeddings using backpropagation. Separate classifier heads generate predictions for intents and slots, and these outputs are decoded into human-readable responses. The dataset structure, tokenization process, and ontology-driven label encoders ensure consistent input-output mappings during both training and inference.

### Training Process and Model Impact

The model is trained to optimize both intent classification and slot filling simultaneously. By leveraging a dataset containing diverse intent-slot combinations, the model improves its ability to differentiate subtle variations in user input. For instance, training on examples such as "Find a spicy dish" and "Show me a dessert recipe" enhances the classifier’s capacity to generalize across multiple intents and slot types.

Evaluation results demonstrate improvements in accuracy and precision, particularly for frequent intent-slot pairs. However, data imbalance remains a challenge; rare intents and slots are often underrepresented in predictions. To mitigate this, techniques such as data augmentation and weighted loss functions are employed, improving the model's ability to handle infrequent cases. This robust training pipeline ensures reliable real-time predictions, essential for conversational AI systems integrating automatic speech recognition (ASR) and other interactive components.

### Performance Analysis

To assess the effectiveness of the intent and slot classifier, standard performance metrics such as accuracy, precision, recall, and F1 score were used.

#### Intent Classification Report

| Intent | Precision | Recall | F1 Score | Support |
|--------|-----------|--------|----------|---------|
| addFilter | 0.96 | 0.99 | 0.98 | 917 |
| appreciation | 1.00 | 0.95 | 0.98 | 100 |
| checkCapability | 0.97 | 0.98 | 0.98 | 101 |
| confirmation | 0.94 | 0.83 | 0.88 | 119 |
| deleteFilterValue | 0.92 | 0.88 | 0.90 | 110 |
| deleteParameter | 0.91 | 0.89 | 0.90 | 101 |
| isconfirmation | 0.94 | 0.88 | 0.91 | 109 |
| fallback | 0.82 | 0.80 | 0.81 | 100 |
| farewell | 0.91 | 0.97 | 0.94 | 100 |
| greeting | 0.99 | 0.98 | 0.98 | 100 |
| noMoreFilters | 0.87 | 0.75 | 0.81 | 100 |
| recipeRequest | 0.93 | 0.98 | 0.96 | 113 |
| requestRecommendation | 0.91 | 0.92 | 0.93 | 100 |
| restart | 0.86 | 0.95 | 0.90 | 100 |
| **Accuracy** | - | - | **0.94** | **2331** |
| **Macro Avg** | 0.92 | 0.91 | 0.91 | 2331 |
| **Weighted Avg** | 0.94 | 0.94 | 0.93 | 2331 |

#### BIO Slot Classification Report

| Slot Type               | Precision | Recall | F1 Score | Support |
|-------------------------|-----------|--------|----------|---------|
| B-cuisine              | 0.90      | 0.97   | 0.93     | 174     |
| B-dietaryRestriction   | 0.78      | 0.94   | 0.85     | 171     |
| B-duration             | 0.87      | 0.67   | 0.76     | 204     |
| B-easyKeyWord          | 0.61      | 0.75   | 0.67     | 108     |
| B-filterType           | 0.70      | 0.68   | 0.69     | 97      |
| B-ingredient           | 0.88      | 0.94   | 0.91     | 266     |
| B-mealType             | 0.79      | 0.77   | 0.78     | 140     |
| B-recipe               | 0.90      | 0.87   | 0.88     | 111     |
| I-cuisine              | 0.00      | 0.00   | 0.00     | 15      |
| I-dietaryRestriction   | 0.86      | 0.92   | 0.89     | 251     |
| **Accuracy**           | -  | -      | **0.99**        | **37296** |
| **Macro Avg**          | 0.75      | 0.75   | 0.75     | 37296   |
| **Weighted Avg**       | 0.98      | 0.99   | 0.98     | 37296   |

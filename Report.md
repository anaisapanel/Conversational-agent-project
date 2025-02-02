# Optimizing Recipe Delivery: Recipe Filtering in Conversational Agents

### Group M5

### Members:

Snigdha Sharma ssh378 s.sharma7@student.vu.nl  
Hanna Miranovich hmi103 h.s.miranovich@student.vu.nl  
Mohamed Marghich mma759 m.marghich@student.vu.nl  
Hamza el Otmani hot201 h.el.otmani2@student.vu.nl  
Yahya Addahmani yad202 y.addahmani@student.vu.nl  
Hamza el Bouazzati hbo226 h.el.bouazzati@studen.vu.nl


## Introduction 

### Introduction to the Project 

Conversational agent is one of the most ambitious technologies for communication, as it implements the conversation, an essential aspect of communication, to build a relationship with humans \[2\]. To understand the user’s input and to be able to process it, conversational agents use Natural Language Understanding(NLU). The functions that NLU performs are intensifying the user’s intent and identifying key entities \[4\]. Agents can be general or topic specific. A general conversational agent can use visual and verbal tools for a conversation across various topics, whereas a topic specific agent focuses on the conversations about a particular topic. For example, a conversational recipe recommendation agent focuses on tailoring the user preferences regarding the recipe preference \[1\]. The purpose of the recipe recommending agent is to create personalised dish recommendations. Ultimately, conversational agents, like recipe recommendation ones, aim to enhance the personalized interactions through NLU and some by concentrating on certain subjects.   

Task-Oriented Spoken Dialogue Systems(TOSDS) are used for task specific requests to achieve a specific goal. They are not used to converse on a wide range of topics, but rather task specific preferences with the agenda of reaching a defined goal. The difference between topic specific conversational agents and TOSDS is that conversational agents are non-task based while TOSDS are task-based \[5\]. TOSDS usually guide the conversation by providing information to efficiently complete the dialog. In the case of handling recipe recommendations, TOSDS focus on aiding the user with meal selection based on a variety of filters. To manage the structured tasks TOSDS use NLU and dialog management, in recipe selection TOSDS guide the conversation by ensuring that the user provides relevant information to finish the task \[3\].   

### Goals of the Research

The objective of this report is to create an agent that effectively and efficiently fulfils user requirements for recipe filtering. The agent will be capable of accommodating user preferences  by filtering recipes based on various criteria: cuisine, ingredients, dietary restrictions, duration, type of the meal, etc. It will be able to offer both inclusion, which lets users choose their favourite ingredients or cuisines, and exclusion filtering, which allows undesirable items to be removed from search results.  

It will be able to filter out the recipes by inclusion, including the ingredients or cuisines that the user prefers, or by exclusion, avoiding the undesirable elements.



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



## Exclusion 
### Implementation
The exclusions implemented to the agent include filtering by ingredient, cuisines, diet restrictions and ingredient type. The exclusion for the ingredient filtering requires the user to request the agent to filter out the recipes that do not include that specific ingredient. Similarly, the filtering by cuisines aids the user to exclude dishes from a particular cuisine. The exclusion of dietary restriction allows the user to remove the recipes that belong to a specific diet. For example, if the user does not like vegan food, then the agent will filter out all the vegan recipes. Additionally, the filtering of the ingredient type enables the user to filter out the recipes containing a category of ingredients. For example, the user does not prefer to consume chicken, so the agent would filter out all the recipes that include chicken breast, wings, etc.   
The approaches used to implement the exclusions in the model are negation-slot approach and rule-based approach. These approaches include modifications of Prolog rules and ontology updates. New rules were added to the recipe filtering file to allow exclusion rules as the inverse of filtering by inclusion. In the result, four more rules were added for the recipe selection. Additionally, to ensure proper filtering by exclusion, the ontology was updated. The updated ontology now includes the slot for negation, enabling the agent to identify when the user specifies exclusions using words like ‘not’, ‘without’ and similar. If the ontology was not updated, then the agent would have not been able to correctly recognize the input from the user and it would lead to  errors.   

### Advantages and Disadvantages

The strength of the exclusion mechanism that was chosen are improved user experience, structured rules and dynamic filtering. The exclusions allow the user to exclude ingredients, cuisines without having to manually check the recipes themselves, which improves the experience. The structured rules have an explicit definition of the rules, allowing effective filtering. The agent is also able to adapt to the modifications dynamically, enchanting a personalized experience.  

### Limitations of Exclusions and Performance Analysis

The limitations of the exclusion mechanism include dependence on the ontology and limit in interpreting complex sentences. Since a new slot for negation had to be introduced, requiring a creation of a new example dataset for training and additional training, which results in more computational power. Additionally, the agent struggles with complex sentences and is not able to process the request properly. For example, if the user asks for a recipe that avoids all dairy except the aged cheeses, which are virtually lactose free, the agent would just remove all recipes with dairy in them rather than correctly applying the exception.   

The agent works accurately without the exclusions and it is able to perform any filtering by inclusion. When the exclusion was added, the agent had to be trained on the new examples, which included negation.    

The users were satisfied with the agent’s efficient filtering capabilities. The exclusion extended the agent's adaptability and allowed the users to personalize their searches. With this additional feature, the agent was able to exclude undesirable ingredients, cuisines, dietary restrictions and ingredient types while meeting the variety of user preferences. The filtering improved the effectiveness and matching the user desires more precisely.    
The inclusion-only model is more limited in the capabilities than a model that consists of both inclusion and exclusion. When filtering by inclusion, there is always a possibility of getting a recipe that contains an ingredient or cuisine outside the user's preference. In comparison, exclusion models automatically prevent these situations by enabling users to tailor their preferences on what they want to avoid. Exclusion models are highly beneficial for people with allergies or food intolerances, as they offer a more accurate filtering mechanism. However, implementing exclusion models is harder, as they require the definition of negation slots and extra training. This additional difficulty leads exclusion models to require more computational power.

## Extensions To The Pipeline 

The extensions to the pipeline enhanced the recipe filtering capabilities and user interaction. These features add on to the baseline requirements, making the agent more dynamic, user-friendly and flexible. 

The new features that were added include adding a YouTube link, as detailed in the appendix, for some recipes and embedding it into the page to make it more interactive. This allows the users to have an option of watching the recipe video, so the dish preparation is easier to make. Another feature is also interactive, it lets the user click on the recipe and considers it as confirmation, so the user does not have to confirm it verbally. The recipe filtering has been expanded as well, allowing for more personalisation and adaptability to the users requests. There are some new modifications to the visual aspect, now when the recipe is chosen, the user can guide through the steps using additional buttons. Moreover, when the user reaches the end of the conversation, it is now possible to restart the agent and return to the starting page, allowing for a smoother interaction. 

The motivation behind these extensions was to make the users experience more customised and engaging. The added criterias make the agent more accessible, due to the video integration that makes cooking easier as users can follow video tutorials. Moreover, the agent is now more efficient, as the users have an option to filter by more features that fulfil more of their preferences. The user experience is enhanced as the agent is faster and it also can be used as a learning technique, so the agent has the potential to improve based on that feedback. 

The extensions make the agent stand out by offering a highly interactive and intelligent recipe filtering that goes beyond the basic requirements. The improvements offer a wider customisation and interactivity capabilities. The improved recipe filtering, the incorporation of additional visual features make the agent more engaging and personalised. The updates make the platform not just more user friendly and approachable, but also give a more dynamic and effective system, improving the users cooking abilities and experience. 

## Pilot User Study

### Setup of the Research

The users for the pilot study consisted of university students. The users were asked to perform tasks focused on recipe filtering by inclusion by ingredients, cuisine and dietary restriction.   
Methodology:   
General steps: 

1. The user greets the agent, for that the user needs to press the mic button for the agent to listen to the user’s request  
2. The agent greets the use

A scenario for filtering based on the ingredient

1. The user request the agent to filter the recipes based on the what ingredient they would like to be present in a dish  
2. The agent filters recipes based on the request  
3. Repeat steps 3 and 4 until there is only one recipe left   
4. The agent provides the recipe card 

A scenario for filtering based on the cuisine

1. The user request the agent to filter the recipes based on the what cuisine they would like the dish to be from   
2. The agent filters recipes based on the request  
3. The user can filter the remaining recipes by cuisine or ingredient   
4. Repeat steps 3-5 until there is only one recipe left  
5. The agent provides the recipe card

A scenario for filtering based on the dietary restriction 

1. The user request the agent to filter the recipes based on the what dietary restriction they would like the dish to fulfill   
2. The agent filters recipes based on the request  
3. The user can filter the remaining recipes by specific ingredients  
4. Repeat steps 3-5 until there is only one recipe left  
5. The agent provides the recipe card

Extra case: Filtering by specific name

1. The user says a specific name of a recipe from the database  
2. The agent filters recipes to find that specific one   
3. The agent provides the recipe card

### Results and Analysis

For quantitative data the logs files from the conversations were analysed. The evaluation was focused on success rate, error rate and average response time analysis. From the total of 30 conversational logs recorded, the agent successfully responded and processed intents in only 9 cases. However, only 3 conversations resulted in successfully providing a recipe for the user’s preference. The response time for the cuisine filtering (conversation 2\) took the longest due to a conflict between two cuisines.As the result, the agent had to revert the initial filter and add the new one, increasing the processing time. Additionally, the quickest response occurred when the agent searched for a recipe based on a name. However, there is a limitation to this method, as other trials were unsuccessful because the agent required an exact name match to retrieve the correct recipe.    
For qualitative data collection surveys and observations were used. The surveys aid in collecting user feedback and observations outline the errors and how robust and effective the user agent interaction is.   
The methodology for data collection:

1. While user is completing the tasks, the observations are recorded   
2. After the completion of the pilot, the user is asked to fill in the survey. 

Questions in the survey are likert scale questions, to measure the participants opinions on a range. All the questions are on a scale from 1 to 5\.   
The results show that users were most dissatisfied about the response time of the agent, as it took too long to respond. Additionally, the agent did not meet user expectations for the dietary filtering, because it was unable to fulfill any diet filter that was provided by the user.   
It has been observed that, during the experiments, the agent was able to filter recipes by ingredients flawlessly, successfully reaching the goal. The agent also performed filtering by cuisine quite well until it encountered a conflict. However, instead of informing the user, it stopped working.  
Filtering by diet preference was the most challenging task. The agent was unable to filter recipes by "vegetarian," though it seemed to work with other diets. An additional test involved filtering recipes by name, which the agent could only complete if the user stated the recipe exactly as it was recorded in the database, word for word. The areas that can be improved include proper filtering by diet, better communication by the agent in case of unexpected cases or conflicts, and an extension of the filtering factors. Overall, the agent's response time was very slow, and it was highly sensitive to background noise in the room, which sometimes affected its performance.



## Conclusion

### Conclusion 
In conclusion, the agent created extends beyond the basic requirements by enhancing the user experience and making the interaction smoother. There were new features added such as having a youtube link to the tutorial, improved personalisation and interaction improvements. The exclusion mechanisms allowed a more customizable approach, as the user is able to filter out the unwanted ingredients, cuisines and dietary restrictions.  The agent is able to perform the filtering by inclusion, as the pilot study shows the agent can perform the majority of filtering seamlessly. However, the results have also shown that there is room for improvement, particularly with response time, dietary restrictions and managing user requests. The results show that despite certain limitations, the agent has a potential to be more flexible and valuable to the users. Further enhancements and modifications may improve the agent’s performance and adaptability. 

### Strengths and weaknesses 
Overall, the things that went well include innovative solutions. For example, the ideas for the extensions include some creative solutions like adding a link to the video tutorial or adding features for following the instructions of the recipe with the help of extra buttons. 
The challenges that were faced include insufficient communication and technical issues. In some parts of the development of the agent there was miscommunication that caused a lot of drawbacks. Additionally, there was a decision made on switching from Dialog Flow to NLU and Whisper that affected the response time of the agent, causing it to be slower. Additionally it affected the pilot study too, as the agent would pick up everything it would hear which led to a lot of spoiled trials. 

### Limitations and Future Works  
Tony Macaroni currently faces challenges with ambiguous user queries. If a request lacks specificity, the agent may require multiple clarification steps, potentially reducing efficiency. Additionally, when no matching recipes are found, the system prompts users to adjust their criteria, but future improvements could enhance how suggestions are generated.  
Another limitation is the lack of real-time feedback mechanisms that allow users to rate and refine their preferences dynamically. Enhancing user interaction with AI-driven feedback loops could further improve personalization and recommendation accuracy.  
Future iterations of Tony Macaroni will focus on enhancing natural language processing (NLP) capabilities, incorporating more advanced AI models for better intent classification and response generation. Improving voice interaction technology and integrating a robust user feedback system will further enhance the experience, making Tony Macaroni more adaptive and user-friendly.  
By addressing these limitations and continuously refining its capabilities, Tony Macaroni aims to become a more powerful and personalized conversational agent for recipe recommendations.

## Reference List: 

\[1\] Álvaro Mendes Samagaio, Henrique Lopes Cardoso, and David S.M. Ribeiro, “A Chatbot for Recipe Recommendation and Preference Modeling,” pp. 389–402, Jan. 2021, doi: [https://doi.org/10.1007/978-3-030-86230-5\_31](https://doi.org/10.1007/978-3-030-86230-5_31). 

\[2\] L. Clark *et al.*, “What Makes a Good Conversation?,” *Proceedings of the 2019 CHI Conference on Human Factors in Computing Systems \- CHI ’19*, 2019, doi: [https://doi.org/10.1145/3290605.3300705](https://doi.org/10.1145/3290605.3300705). 

\[3\] W. Wang, Z. Zhang, J. Guo, Y. Dai, B. Chen, and W. Luo, “Task-Oriented Dialogue System as Natural Language Generation,” *Proceedings of the 45th International ACM SIGIR Conference on Research and Development in Information Retrieval*, Jul. 2022, doi: [https://doi.org/10.1145/3477495.3531920](https://doi.org/10.1145/3477495.3531920). 

\[4\] X. Liu, Arash Eshghi, Pawel Swietojanski, and V. Rieser, “Benchmarking Natural Language Understanding Services for Building Conversational Agents,” *Lecture notes in electrical engineering*, pp. 165–183, Jan. 2021, doi: [https://doi.org/10.1007/978-981-15-9323-9\_15](https://doi.org/10.1007/978-981-15-9323-9_15). 

\[5\] Y. Jiang Zhao, Y. Ling Li, and M. Lin, “A Review of the Research on Dialogue Management of Task-Oriented Systems,” *Journal of Physics: Conference Series*, vol. 1267, p. 012025, Jul. 2019, doi: [https://doi.org/10.1088/1742-6596/1267/1/012025](https://doi.org/10.1088/1742-6596/1267/1/012025). 


## Appendix 

#### Analysis of the response time of the agent in the pilot study 
Conversation 1 (dialogmngr\_25-01-28\_17.41.27.cvs):

| Time | Text |  |  |  |  |  | Response time |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| 17:41:38 | agent says: 'Goodday\!' |  |  |  |  |  | 00:00:18 |
| 17:41:56 | intent: \[greeting,\[\],85,'Hello.',speech\] |  |  |  |  |  |  |
| 17:41:56 | agent says: 'What recipe would you like to make?' |  |  |  |  |  | 00:00:14 |
| 17:42:10 | intent: \[addFilter,\[ingredient=salt\],99,'Can I get something with salt?',speech\] |  |  |  |  |  |  |
| 17:42:10 | agent says: "Here are recipes that include salt. Anything else I should add?" |  |  |  |  |  | 00:00:18 |
| 17:42:28 | intent: \[addFilter,\[ingredient='vegetable oil'\],99,'Can I get something with vegetable oil?',speech\] |  |  |  |  |  |  |
| 17:42:28 | agent says: "Here are recipes that include vegetable oil. Anything else I should add?" |  |  |  |  |  | 00:00:15 |
| 17:42:43 | intent: \[addFilter,\[ingredient=pepper\],99,'Can you add pepper?',speech\] |  |  |  |  |  |  |
| 17:42:43 | agent says: "Here are recipes that include pepper. Anything else I should add?" |  |  |  |  |  | 00:00:15 |
| 17:42:59 | intent: \[addFilter,\[ingredient=cheese\],99,'Can you add cheese?',speech\] |  |  |  |  |  |  |
| 17:42:59 | agent says: "Here are recipes that include cheese. Anything else I should add?" |  |  |  |  |  |  |
| Average |  |  |  |  |  |  | 00:00:16 |

Conversation 2 (dialogmngr\_25-01-28\_17.46.10.cvs):

| Time | Text |  |  |  |  |  | Response Time |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| 17:46:21 | agent says: 'Goodday\!' |  |  |  |  |  | 00:00:11 |
| 17:46:32 | intent: \[greeting,\[\],95,'Hello there.',speech\] |  |  |  |  |  |  |
| 17:46:32 | agent says: 'What recipe would you like to make?' |  |  |  |  |  | 00:00:13 |
| 17:46:45 | intent: \[addFilter,\[cuisine=british\],100,'I want a British recipe.',speech\] |  |  |  |  |  |  |
| 17:46:45 | agent says: "Here are recipes that are of british cuisine. Anything else I should add?" |  |  |  |  |  | 00:00:46 |
| 17:47:32 | intent: \[addFilter,\[cuisine=american\],99,'And an American one.',speech\] |  |  |  |  |  |  |
| 17:47:32 | agent says: "Here are recipes that are of american cuisine. Anything else I should add?" |  |  |  |  |  |  |
| Average |  |  |  |  |  |  | 00:00:24 |

Conversation 3 (dialogmngr\_25-01-28\_18.04.39):

| Time | Text |  |  |  |  |  | Response time |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| 18:04:47 | agent says: 'Goodday\!' |  |  |  |  |  | 00:00:11 |
| 18:04:58 | intent: \[greeting,\[\],94,'Hello there. Hi there.',speech\] |  |  |  |  |  |  |
| 18:04:58 | agent says: 'What recipe would you like to make?' |  |  |  |  |  | 00:00:12 |
| 18:05:11 | intent: \[recipeRequest,\[recipe='pepperoni pizza pasta'\],97,'I want the pepperoni pizza pasta.',speech\] |  |  |  |  |  |  |
| 18:05:11 | agent says: "pepperoni pizza pasta is a great choice" |  |  |  |  |  |  |
| Average |  |  |  |  |  |  | 00:00:12 |

#### Survey that was used for the pilot study: 
<img width="690" alt="Screenshot 2025-02-02 at 22 22 29" src="https://github.com/user-attachments/assets/001e3ec1-f7e2-4e8a-8492-e4877c7cabd7" />

<img width="690" alt="Screenshot 2025-02-02 at 22 23 08" src="https://github.com/user-attachments/assets/8d5c9568-4d97-4e59-af4e-3b5ef5a17776" />

<img width="690" alt="Screenshot 2025-02-02 at 22 23 13" src="https://github.com/user-attachments/assets/017703ea-8894-4f8c-b201-80e05dd4165b" />

#### Recipes for which the YouTube link is available:
- crispy pork spring rolls
- mapu tofu
- crispy sausage peanut noodles
- bens flatbreads
- peanut chicken salad
- lazy butter chicken
- crispy mushroom pancakes
- sardine spaghetti
- crispy tofu bites
- crepes
- crispy pizza baguettes
- vegan ceasar salad
- crispy chilli tofu
- the ultimate falafel burger
- jerk lentils and roti
- sambal sprouts
- espresso martini brownies
- pepperoni pizza pasta

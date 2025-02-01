/** 
 * Javascript code for the Project Conversational Agents course.
 * 
 * This code makes some basic assumptions about the interaction protocol:
 * - User always is the first to say something (by turning on the microphone)
 * - The microphone automatically is closed again when a transcript has been received (the user has said something)
 * - After receiving a transcript, the turn is given to the agent and the user cannot turn on the microphone.
 * - When the agent has said something, the turn is handed back to the user.
 * 
 * This code also makes assumptions about the names of two buttons: the 'start' and 'mic'(rophone) button.
 * Button clicks are passed on to the webserver, which passes them on to the MARBEL agent using an EIS connector.
 * 
 * Finally, on pages where there is a microphone, a footer should be present with a <p> element with id="transcript".
 * This element will be used to display the transcript received from the ASR component.
 * 
 * SocketIO is used to communicate with the server.
*/

"use strict";

// Establish a WebSocket connection with the Flask server
var socket = io();

// Flag to keep track of whose turn it is (true --> user, false --> agent)
// Initially, it is the agent's turn; DO NOT CHANGE here, this flag is set by EISComponent in SIC framework
var user_turn = false;

// Variable to keep track of number of recipes that fullfill criteria
var recipecounter = -1;

// Code for handling button elements on page
var elements = document.getElementsByClassName("btn");

// Send button clicks to server
var sendButtonClick = function() {
    var name = this.getAttribute("id");
    socket.emit('buttonClick', name); // send button name to web server
};

for (var i = 0; i < elements.length; i++) {
    elements[i].addEventListener('click', sendButtonClick, false);
}


// Check if the page is either closing.html or recipe_overview.html
const isTargetPage = window.location.pathname.endsWith('closing.html') ||
                     window.location.pathname.endsWith('recipe_overview2.html');

// set to false to turn off this intercept otherwise set if statement to isTargetPage to check all incoming sockets
if (isTargetPage) {
    // Intercept all incoming WebSocket events
    socket.onevent = (packet) => {
        const eventName = packet.data[0];  // Event name
        const eventData = packet.data.slice(1); // Event payload

        console.log(`📡 Incoming WebSocket Event: ${eventName}`, eventData);
    };

    console.log("✅ WebSocket listener activated for this page.");
} else {
    console.log("❌ WebSocket listener not active on this page.");
}

// Dedicated event listeners for two SPECIAL BUTTONS: the 'mic' button.
// Event listener for the mic button to toggle from off to on
// - We need to check if button is available on the webpage, as this may not be the case, e.g. not on start webpage.
// - The socket handler for 'transcript' event turns it off again, see below.
var micButton = document.getElementById('mic');

if (micButton) {
    micButton.addEventListener('click', function() {
       const isRecipeOverview = window.location.pathname.endsWith('recipe_overview.html');

        if (!user_turn && isRecipeOverview) {
           $.toast({
                heading: 'Information',
                text: 'It is not your turn please wait until Cookpanion is done talking.',
                showHideTransition: 'slide',
                hideAfter : 2000,
                icon: 'info',
                position: 'top-right'
            });
        } else {
            document.getElementById('micimg').src  = 'static/images/mic_on.png';
        }

    });
}

// Event handler for successful connection
socket.on('connect', function() {
    console.log('Connected to the server.');
});

// Event handler for connection errors
socket.on('connect_error', function(error) {
    console.log('Connection error:', error);
});

// Event handler for disconnection
socket.on('disconnect', function() {
    console.log('Disconnected from the server.');
});

// Event handler for transcript event
socket.on("transcript", (text) => {
    document.getElementById("transcript").innerHTML = text;
});

socket.on("pattern", (pattern) => {
    switch(pattern) {
        case "start":
            window.location.href = "start.html";
            break;
        case "c10":
            window.location.href = "welcome.html";
            break;
        case "a50recipeSelect":
            window.location.href = "recipe_overview.html";
            break;
        case "a50recipeConfirm":
            window.location.href = "recipe_confirmation.html";
            break;
        default:
          window.location.href = "closing.html";
      }
})

// Event handler for switching turns
socket.on("set_turn", (whoseturn) => {
    user_turn = whoseturn === "true";
    // If it's not the user's turn (any more), then make sure the microphone icon is mic_out
    if (!user_turn) {
        document.getElementById('micimg').src  = 'static/images/mic_out.png';
    }
})

socket.on("recipecounter", (number) => {
    recipecounter = number;
    document.getElementById("recipecounter").innerHTML = recipecounter;
})

// Example socket code to dynamically add filters to the page
socket.on("filters", (filterString) => {
    const container = document.getElementById("addFiltersHere");
    const containerNoFilters = document.getElementById("noFilters");
    const recipeCounter = document.getElementById("recipecounter");

    console.log("Received filterString:", filterString); // Debugging

    // Check if filterString is empty or just contains brackets []
    if (!filterString || filterString.trim() === "[]" || filterString.trim().length <= 2) {
        container.innerHTML = ""; // Clear any existing filters
        containerNoFilters.textContent = "No filters added"; // Show no filters message
        recipeCounter.textContent = "0"; // Reset recipe counter
        return;
    }

    // Clear previous filters
    container.innerHTML = "";
    containerNoFilters.textContent = ""; // Hide "No filters added" message

    // Remove surrounding brackets if they exist and split into array
    let cleanedFilterString = filterString.replace(/^\[|\]$/g, ''); // Remove leading and trailing []
    const filtersArray = cleanedFilterString.split(",").map(filter => filter.trim());

    // Add filters dynamically
    filtersArray.forEach(filter => {
        const template = document.querySelector("#filterCardTemplate");
        const card = template.content.cloneNode(true);
        card.querySelector("#filterText").textContent = filter;
        container.appendChild(card);
    });
});

// Example socket code to dynamically add recipe details to the page
socket.on("recipeDetails", (recipeString) => {
    console.log(recipeString)
    const recipeData = JSON.parse(recipeString);  // Assume recipe details are sent as JSON

    // Update recipe title and image
    document.getElementById("recipeTitle").textContent = recipeData.name;
    document.getElementById("recipeImage").src = recipeData.image;

    // Update recipe details
    document.getElementById("recipeDuration").textContent = `Duration: ${recipeData.duration} minutes`;
    document.getElementById("recipeServings").textContent = `Servings: ${recipeData.servings}`;

    // Update ingredients list
    const ingredientsList = document.getElementById("ingredientsList");
    ingredientsList.innerHTML = "";  // Clear previous ingredients
    recipeData.ingredients.forEach(ingredient => {
        const listItem = document.createElement("li");
        listItem.classList.add("list-group-item");
        listItem.textContent = `${ingredient.quantity} ${ingredient.unit} ${ingredient.name}`;
        ingredientsList.appendChild(listItem);
    });

    // Update instructions list
    const instructionsList = document.getElementById("instructionsList");
    instructionsList.innerHTML = "";  // Clear previous instructions
    recipeData.instructions.forEach((step, index) => {
        const listItem = document.createElement("li");
        listItem.classList.add("list-group-item");
        listItem.textContent = step;
        instructionsList.appendChild(listItem);
    });
});

// Handle incoming recipe data and dynamically create recipe cards
socket.on("recipes", (recipesString) => {
    console.log(recipesString)
    const recipesArray = JSON.parse(recipesString);  // Assume recipes are sent as JSON
    const container = document.getElementById("recipesContainer");
    container.innerHTML = "";  // Clear previous recipes

    recipesArray.forEach(recipe => {
        const template = document.querySelector("#recipeCardTemplate");
        const card = template.content.cloneNode(true);

        // Populate card with recipe data
        card.querySelector("#recipeTitle").textContent = recipe.name;
        card.querySelector("#recipeImage").src = recipe.image;
        card.querySelector("#recipeDescription").textContent = `Time: ${recipe.time} min, Servings: ${recipe.servings}`;

        container.appendChild(card);
    });
});

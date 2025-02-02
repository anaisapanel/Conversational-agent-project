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

// Dedicated event listeners for two SPECIAL BUTTONS: the 'mic' button.
// Event listener for the mic button to toggle from off to on
// - We need to check if button is available on the webpage, as this may not be the case, e.g. not on start webpage.
// - The socket handler for 'transcript' event turns it off again, see below.
var micButton = document.getElementById('mic');

if (micButton) {
    micButton.addEventListener('click', function() {
        if (user_turn) {
            document.getElementById('micimg').src  = 'static/images/mic_on.png';
        } else {
            alert("It is not your turn.")
        }
    });
}
let steps = [];
let currentStepIndex = 0;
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
    if (whoseturn=="true") {
        user_turn = true;
    } else {
        user_turn = false;
    }
    // If it's not the user's turn (any more), then make sure the microphone icon is mic_out
    if (!user_turn) {
        document.getElementById('micimg').src  = 'static/images/mic_out.png';
    }
})

socket.on("recipecounter", (number) => {
    recipecounter = number;
    document.getElementById("recipecounter").innerHTML = recipecounter;
    if (recipecounter <= 15) {
        window.location.href = "recipe_overview2.html";
    }
})
socket.on("picture", (granted) => {
    if(granted==="granted"){
        window.location.href = "recipe_overview2.html";
    }
});
// Example showing how to work with templates
// Adding filters to a card deck on an HTML page
socket.on("filters", (filterString) => {
    const filtersString = filterString.substring(1, filterString.length-1);
    if (filterString.length != 0) {
        const filters = filtersString.split(',');
        document.getElementById("addFiltersHere").innerHTML = "";
        filters.forEach((element) => {
            filterCard(element);
        });
    }
})
socket.on("recipesFiltered", (recipesString) => {
    console.log("Received data:", recipesString);
    // Parse the Prolog-style string into JavaScript objects
    const recipesData = parsePrologRecipes(recipesString);

    const container = document.getElementById("addRecipesHere");
    container.innerHTML = "";

    recipesData.forEach(addRecipeCard);
});
socket.on("recipename", (recipeName) => {
    recipeName = capitalizeWords(recipeName);
    document.getElementById("recipe-name").innerText = recipeName;
});

socket.on("recipePicture", (imageUrl) => {
    document.getElementById("recipe-image").src = imageUrl;
});
socket.on("recipeTime", (duration) => {
    document.getElementById("recipeDuration").innerHTML = `Duration: ${duration} minutes.`;
});
socket.on("recipeServings", (servings) => {
    document.getElementById("recipeServings").innerHTML = `Servings: ${servings}.`;
});
socket.on("recipeSteps", (recipeSteps) => {
    recipeSteps = recipeSteps.slice(1, -1);  // Remove brackets
    steps = recipeSteps
        .split(/(?<=[.!])\s*,\s*/) // Split by either ., or !, while keeping the punctuation
        .map(step => capitalizeFirstLetter(step.trim()));

    currentStepIndex = 0;
    document.getElementById("current-step-number").innerText = `Step 1 of ${steps.length}`;
    document.getElementById("current-step").innerText = steps[currentStepIndex];
    updateNavigationButtons();
});
// Listener for "youtubeLink" event
socket.on("youtubeLink", (youtubeUrl) => {
    const videoContainer = document.getElementById("video-container");
    const recipeCard = document.getElementById("recipe-card");

    // Check if the video is already embedded
    if (videoContainer.querySelector("iframe")) {
        console.log("Video already embedded. No changes made.");
        return;
    }

    // Validate and extract video ID from the 'youtu.be' link
    const match = youtubeUrl.match(/^https:\/\/youtu\.be\/([a-zA-Z0-9_-]+)$/);

    if (match) {
        const videoId = match[1];

        // Create an iframe element for the YouTube embed
        const iframe = document.createElement("iframe");
        iframe.width = "100%";
        iframe.height = "300px";
        iframe.src = `https://www.youtube.com/embed/${videoId}`;
        iframe.frameBorder = "0";
        iframe.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture";
        iframe.allowFullscreen = true;

        // Add the iframe and make the video container visible
        videoContainer.style.display = "block";
        videoContainer.appendChild(iframe);

        // Adjust the layout to display both the image and video side by side
        recipeCard.classList.add("video-added");
    } else {
        console.log("Invalid YouTube link provided.");
    }
});



socket.on("recipeIngredients", (ingredientsData) => {
    ingredientsData = ingredientsData.slice(1, -1);
    const ingredients = ingredientsData.split(',').map(ingredient => ingredient.trim());
    const ingredientsList = document.getElementById("recipe-ingredients");
    ingredientsList.innerHTML = "";
    ingredients.forEach(ingredient => {
        const listItem = document.createElement("li");
        listItem.innerText = capitalizeFirstLetter( ingredient);
        ingredientsList.appendChild(listItem);
    });
});
// Create and add a single card for a filter based on the template in the HTML file
// See also https://www.w3schools.com/tags/tag_template.asp

function filterCard(filter) {
    let filterTemplate = document.querySelector('#filterCardTemplate');
    const card = filterTemplate.content.cloneNode(true);
    card.querySelector('#filterText').innerHTML = filter;
    document.getElementById("addFiltersHere").appendChild(card);
}
function addRecipeCard(recipe) {
    const template = document.getElementById("recipeCardTemplate").content.cloneNode(true);
    template.querySelector("img").src = recipe.image || "static/images/placeholder.png";
    template.querySelector("#recipeTitle").textContent = recipe.name || "Recipe Name";
    template.querySelector("#recipeDetails").textContent = `Time: ${recipe.time || "N/A"} min, Servings: ${recipe.servings || "N/A"}`;
    document.getElementById("addRecipesHere").appendChild(template);
}
function parsePrologRecipes(data) {
    // Regular expression to match each recipe term and extract the fields
    const recipeRegex = /recipe\((\d+),([^,]+),([^,]+),(\d+),(\d+)\)/g;
    const recipes = [];

    let match;
    while ((match = recipeRegex.exec(data)) !== null) {
        recipes.push({
            id: parseInt(match[1], 10),
            name: match[2].trim(),
            image: match[3].trim(),
            time: parseInt(match[4], 10),
            servings: parseInt(match[5], 10),
        });
    }

    return recipes;
}
function capitalizeFirstLetter(str) {
    if (!str) return "";
    return str.charAt(0).toUpperCase() + str.slice(1);
}

function capitalizeWords(str) {
    return str.split(' ').map(word => capitalizeFirstLetter(word)).join(' ');
}
function updateNavigationButtons() {
    document.querySelector('[data-role="prev-step"]').disabled = currentStepIndex === 0;
    document.querySelector('[data-role="next-step"]').disabled = currentStepIndex === steps.length - 1;
}

document.querySelector('[data-role="next-step"]').addEventListener("click", () => {
    if (currentStepIndex < steps.length - 1) {
        currentStepIndex++;
        document.getElementById("current-step").innerText = steps[currentStepIndex];
        document.getElementById("current-step-number").innerText = `Step ${currentStepIndex + 1} of ${steps.length}`;
        updateNavigationButtons();
    }
});

document.querySelector('[data-role="prev-step"]').addEventListener("click", () => {
    if (currentStepIndex > 0) {
        currentStepIndex--;
        document.getElementById("current-step").innerText = steps[currentStepIndex];
        document.getElementById("current-step-number").innerText = `Step ${currentStepIndex + 1} of ${steps.length}`;
        updateNavigationButtons();
    }
});

#AURATUNE OFICIAL README FILE
##Description of the app’s architecture. (particular modules and their correlations)
    The application uses three main modules: Routes, Services and Models. The  routes define endpoints and handle incoming HTTP requests. The services contain the logic for interacting with external APIs. The models define and validate the structure of incoming and outgoing data. (swift structs).
        ‘Backend’ folder - Backend – FastAPI (Python):
            Intermediary between the iOS application and external APIs.
            Receives and validates requests.
            Processes information and coordinates external API calls.
            Returns structured JSON responses to the frontend.
        ‘iOS’ folder - Frontend – iOS (Swift):
            Handles user interface and interactions.
            Collects pictures and voice recordings.
            Retrieves geographical location through Core Location.
            Sends HTTP requests to the backend.
            Receives JSON responses and displays recommendations.
            Uses Models to communicate between server and iOS application (swift structs)
	    ‘AuraTune.xcodeproj’ folder - Xcode project configuration:
            Contains information Xcode needs to understand how to organize, configure, build, and run your iOS application. 
            Defines the project's source files, resources, build settings and execution schemes.

##Guidelines for system’s configuration and installation, operating instructions, List of files included, troubleshooting:
    guidelines for system’s configuration and installation:
        Refer to part 3 (requirements files)
    operating instructions: 
        When running the iOS app in xcode, it’s important to have the backend running, that is to say  “Main.py” running. Open your terminal, and go to the backend folder (“cd ..” to move up a folder if you’re in a file/folder inside Backend folder, or “cd Backend” if you’re in an upper folder that holds the Backend folder). Once there, run the following command to start the server (FastAPI application) > “uvicorn main:app --host 0.0.0.0 --port 8000”. 
    List of files included: 
        For Windows: To see the list of files included in the project, you can go into vscode, view> terminal> and run the following command “tree /F”. This will show all the application files and their respective folders. It’s a way to see all the application’s structure.
        For macOs: Install tree by running the following command in your terminal “brew install tree”.Once installed, just run tree without any flags (“tree”) to list both folders and files. 
    Troubleshooting: 
        When running the server and application, it’s important to check that the connection between them works. After running the server, check if you can access the servers health endpoint on your external apple phone “http://<host-local-ip>:8000/health ”. If not, your router, firewall settings, or network settings may be blocking the request as it's an unofficial request. The <host-local-ip>, is simply the ip address your computer has in your network. (make sure both devices are connected to the same network). Simply go to the wifi icon in your desktop, click it, and press the “i” icon, this should now show you all the networks info, including its ip address. 
        Because it’s an iOS application, the only way to run the application is through Xcode on a Mac device. Windows will only be able to run the server in a code editor that has python installed.

##Lists of packages to install when setting up the environment:
        Packages to install (through terminal): The packages or SDKs needed are only those to get the necessary API SDKs, python libraries, environment variables, and for FastAPI/uvicorn to run in your machine.
        Open your terminal (instructions in ReadMe file > list of files included) and run the following commands separately
            FastAPI: python -m pip install fastapi
            Uvicorn: python -m pip install uvicorn 
            Environment variables: python -m pip install python-dotenv 
            Requests library: python -m pip install requests 
            Face++: Runs/communicates in python using python’s requests library
            Deezer: Runs/communicates in python using python’s requests library
            Open Meteo: Runs/communicates in python using python’s requests library
            Spotify: Runs/communicates in iOS using Apple's URLSession (Apple's built-in networking API (in the Foundation framework) used to send and receive data over HTTP/HTTPS, download or upload files, and run background transfers).
            AssemblyAI: python -m pip install assemblyai python-dotenv 
            Gemini: python -m pip install google-genai 
            File uploads (for breaking up voice recording and image data to be read): python -m pip install python-multipart 
        If you prefer, you can run the following single command to install all of them at once:
        “python -m pip install fastapi uvicorn requests python-dotenv python-multipart assemblyai google-genai”
        (UrlSession is the equivalent to python’s request library, it allows HTTP requests and responses which are needed for API calls)
        You need to have python installed in your code editor! Please look up how to do it for your specific Xcode version.

##Description of key algorithms
        The main algorithms of the application would be those that allow the playlist generation itself, which is the main end goal. That is to say, the API and playlist generation algorithms.
            -> Weather Retrieval Algorithm (Open-Meteo):
                Purpose: Retrieve the current weather conditions based on the user's geographical location.
                1. The application requests permission to access the user's location.
                2. Core Location retrieves the user's geographical coordinates (latitude longitude).
                3. The iOS application sends these coordinates to the  FastAPI backend.
                4. The backend sends a request to the Open-Meteo API.
                5. Open-Meteo retrieves the corresponding weather information.
                6. The backend returns the weather data to the iOS application in JSON format.
                7. The iOS application translates the response to a swift struct.
                Result: The application obtains weather information that is used as an input when generating the personalized playlist
            -> Facial Expression Recognition Algorithm (Face++):
                Purpose: Identify the dominant facial expression of the first face detected in the user's picture.
                1. The iOS application captures an image of the user using the device's camera.
                2. The iOS application sends the image file to the FastAPI backend.
                3. The backend sends the image to the Face++ Detect API.
                4. Face++ detects the faces in the image and returns facial expression confidence scores for each detected face.
                5. The backend selects the first detected face.
                6. It examines the expression confidence  scores and uses the max() function to identify the expression with the highest score.
                7. The dominant expression is returned to the iOS application in Json format
                8. The iOS application translates the response to a swift struct.
                Result: The application receives a dominant facial expression that is used as an input when generating the personalized playlist
            -> Speech-to-Text Algorithm (AssemblyAI):
                Purpose: Convert the user's spoken music preferences into usable  text.
                1. The user records their music preferences through the devices microphone.
                2. The iOS application records the audio in .m4a format.
                3. The audio file is sent to the FastAPI backend.
                4. The backend sends the audio file to AssemblyAI for transcription.
                5. AssemblyAI processes the recording and converts the spoken words into text andreturns it in a JSON format
                6. The transcription is returned to the iOS application.
                7. The iOS application translates the response to a swift struct.
                Result: The application obtains text containing the user's music preferences, such as preferred genres, artists and musical decades, and  its used as an input when generating the personalized playlist
	        -> Personalized Music Recommendation Algorithm (Google Gemini):
                Purpose: Generate a personalized playlist by combining the user's spoken preferences, weather conditions and detected facial expression.
                1. The iOS application gathers the three inputs: Transcribed music preferences, Current weather conditions and the dominant detected facial expression.
                2. These values are sent together to the FastAPI backend.
                3. The backend passes the prompt to the Google Gemini service.
                4. The service combines the information into a structured prompt.
                5. Gemini analyzes the information together and generates up to 10 song recommendations.
                6. The response follows a predefined JSON structure containing each song's artist and title.
                7. The backend returns the recommendations to the iOS application
                8. The iOS application translates the response to a swift struct.
                Result: The application receives a list of personalized song recommendations based on the user’s contextual inputs.
	        -> Song Search Algorithm (Deezer): 
                Purpose: Find the recommended songs in Deezer's music catalog and retrieve their track information.
                1. The iOS application receives the song recommendations generated by Google Gemini.
                2. The recommendations are used as input and sent to the FastAPI backend.
                3. The backend sends the artist and song information to the Deezer API.
                4. Deezer searches its music catalog for matching tracks.
                5. The backend processes the search results and returns the available track information.
                6. The application uses the returned information to display the songs, including available 30 seconds previews.
                Result: The user can browse the recommended songs and listen to available audio previews in the iOS application.
            -> Spotify Authentication and Playlist Creation Algorithm:
                Purpose: Allow users to connect their Spotify accounts and save their recommended songs as a playlist. (optional feature)
                1. The user chooses to connect their Spotify account.
                2. The application initiates the Spotify authentication process.
                3. Spotify asks the user to authorize the application.
                4. After authorization, Spotify provides an access token.
                5. The application uses this token to make authenticated requests to the Spotify Web API.
                6. The application creates a playlist in the user's Spotify account.
                7. The recommended tracks are added to the playlist using their corresponding 8.Spotify track identifiers.
                Result: The user can save their music recommendations in a Spotify playlist and access it through their Spotify account.
	        -> Overall playlist recommendation workflow 
                This final algorithm describes how all the previous processes work together to produce the application's main functionality.
                Purpose: Coordinate the different services and combine their results to generate a personalized playlist.
                1. The application collects the user's information through the camera, microphone and device location.
                2. The application obtains the dominant facial expression, spoken preferences and current weather conditions through the corresponding services.
                3. The MusicRecommendationViewModel coordinates the information and sends it to the Gemini service.
                4. Gemini generates a list of song recommendations.
                5. The application searches for those songs through Deezer.
                6. The application displays the matching tracks and their available previews.
                7. If the user chooses to connect to Spotify, the application can create and populate a playlist in their account.
                Result: A personalized playlist recommendation that combines user preferences with environmental and visual context.

##Description of key classes and application’s layers:
    The application uses MvvM (Model–View–ViewModel) architecture, which means classes and user interfaces interact with each other through an extra ViewModel class. 
    Because it’s an iOS application, classes are only used for the ViewModel, while the models themselves are swift structs representing requests and responses from the external APIs. 
    Models - Swift structs:
        DeezerSearchResponse.swift (Deezer API)
        FaceExpressionResponse.swift (Face++ API)
        GeminiRequest.swift (Google Gemini API)
        GeminiSongResponse.swift (Google Gemini API)
        TranscriptionResponse.swift (AssemblyAI API)
        WeatherResponse.swift (Open-Meteo API)
    Views - User interfaces (swift classes):
        MoodDetectionViewController.swift (UI for user to take a picture)
        PlaylistViewController.swift (UI that displays playlist)
        PreferencesViewController.swift (UI  for user to record audio)
        SpotifySuccessViewController.swift (UI that indicates success of playlist insertion in spotify and button to go to the spotify application)
        VibeViewController.swift (UI for location services and weather retrieval)
    ViewModels (swift classes):
        MusicRecommendationViewModel.swift (connects input API responses for playlist generation with Gemini, Deezer and Spotify APIs)

##Application layers: (6 in total)
	Front-end (iOS folder - swift):
        - UI layer: Swift UI classes (user interfaces) pass file (audio/image) or swift struct (gemini request holding user input) to swift services layer by deploying their respective functions.
        - Service layer (Swift): Decode/encode API requests/responses from JSON to swift structs. They communicate with the backend FastAPI server. To do the decoding, they deploy the swift Model layer.
        - Model Layer:  Holds swift structs representing API JSON responses/requests.
	Backend (Backend folder - python):
        - FastAPI server layer: “Main.py” receives the request from the swift services. It then directs the request to its respective endpoint by deploying the Routes layer (holding all routes/endpoints to each API). The server recompiles all routes in the same FastAPI application.
        - Routes layer:  API endpoints are all in separate files deploying the Service layer functions that connect to the external APIs. 
        Service/API layer (python): Holds actual functions that ping on the external APIs, deploying API keys and necessary libraries to perform HTTP requests.



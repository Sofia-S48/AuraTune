Hello, The backend goes here
The structure is very similar to MVC as we are performing API calls, so external HTTP requests using python and swift
It kind of goes like this:
MODEL (Swift structs) <--> Function call to SERVICE of the API <--> Service function hits flask API endpoint <--> Api document holding endpoints for external APIs (flask) <--> Calls python Function that performs call 
Very similar to lab 7 but with external API calls and higher complexity as we need a connection to a swift using

For example, look at the structure of the audio transcription:
1. The Swift ViewModel calls SpeechToTextService.transcribeAudio().
2. The Swift service sends the .m4a file to /transcribe-audio. (API flask endpoint)
3. Flask receives the file and calls transcribe_audio().
4. transcribe_audio() sends the audio to AssemblyAI.
5. AssemblyAI returns the transcription.
6. Python sends the result back through Flask as JSON.
7. Swift decodes that JSON into TranscriptionResponse struct.
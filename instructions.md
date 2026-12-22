Software Developer Take-Home Exercise: 7-Day Weather Forecast
Build a small mobile app that uses the device's location to display a 7-day weather forecast.
Requirements
• Request and use the user's current location
• Fetch and display a 7-day weather forecast
• Show, at minimum, for each day:
• Date
• Weather condition
• High temperature
• Low temperature
• Display the current location
• Persist the most recently fetched forecast locally 
API
Use the Open-Meteo Forecast API:
GET https://api.open-meteo.com/v1/forecast
Useful query parameters include:
• latitude
• longitude
• daily=weather_code,temperature_2m_max,temperature_2m_min
• timezone=auto
• forecast_days=7

 
What We're Looking For
We are not expecting a fully production-complete app; we are more interested in how you approach structure, correctness, and usability.
Please do not spend more than a couple hours on the exercise.

 
Submission
Please provide:
• Source code
• A short README covering:
• How to build and run the app
• Libraries or frameworks used
• Architectural decisions
• Tradeoffs, assumptions, or shortcuts made
• Anything you would improve with additional time
 

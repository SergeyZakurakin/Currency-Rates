CurrencyRates

iOS application that displays currency exchange rates relative to USD.

Stack
	•	Swift
	•	SwiftUI
	•	MVVM
	•	URLSession
	•	Async/Await

Features
	•	Fetch exchange rates from API
	•	Display currencies relative to USD
	•	Handle loading and error states

Architecture

The project uses MVVM architecture to separate UI from business logic and keep the code simple and maintainable.

API

Exchange rates are fetched from:

GET
https://api.dolarapp.dev/v1/tickers?currencies=MXN,ARS

Run
	1.	Open project in Xcode
	2.	Select simulator
	3.	Run the app